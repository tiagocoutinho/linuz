const std = @import("std");
const v4l2 = @import("./root.zig");

const Device = v4l2.Device;
const Buffer = v4l2.Buffer;

const BufferManager = @This();

device: Device,
request: v4l2.Requestbuffers,
buffers: []Buffer,
memories: [][]u8,

pub fn init(device: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory, count: u32) !BufferManager {
    const request = try device.requestBuffers(buffer_type, memory, count);
    const allocator = device.allocator;
    const buffers = try allocator.alloc(Buffer, count);
    errdefer allocator.free(buffers);
    for (0..count) |index| {
        const buffer = try device.queryBuffer(buffer_type, @intCast(index));
        buffers[index] = buffer;
    }

    const nb_memories = if (memory == v4l2.Memory.mmap) count else 0;
    var memories = try allocator.alloc([]u8, nb_memories);
    errdefer allocator.free(memories);
    for (0..nb_memories) |index| {
        memories[index] = try device.mmapBuffer(&buffers[index]);
    }

    for (buffers) |buffer| {
        //_ = try device.enqueueBuffer(buffer.type, buffer.memory, buffer.index, buffer.bytesused);
        var copy = buffer;
        try device.enqueueBufferRaw(&copy);
    }

    return BufferManager{
        .device = device,
        .request = request,
        .buffers = buffers,
        .memories = memories,
    };
}

pub fn deinit(self: BufferManager) void {
    for (self.memories) |memory| {
        std.posix.munmap(@alignCast(memory));
    }
    _ = self.device.requestBuffers(self.request.type, self.request.memory, 0) catch {};
    self.device.allocator.free(self.buffers);
    self.device.allocator.free(self.memories);
}

pub fn enqueue(self: BufferManager, buffer: *Buffer) !void {
    _ = try self.device.enqueueBufferRaw(buffer);
}

pub fn dequeue(self: BufferManager) !Buffer {
    return try self.device.dequeueBuffer(self.request.type, self.request.memory);
}

pub fn read(self: BufferManager) !struct { []u8, Buffer } {
    const buffer = try self.dequeue();
    const memory = self.memories[buffer.index];
    const data = memory[0..buffer.bytesused];
    var copy = buffer;
    try self.enqueue(&copy);
    return .{ data, buffer };
}
