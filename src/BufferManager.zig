const std = @import("std");
const v4l2 = @import("./v4l2.zig");

const Allocator = std.mem.Allocator;
const Device = v4l2.Device;
const Buffer = v4l2.Buffer;

const BufferManager = @This();

allocator: Allocator,
device: Device,
buffer_type: v4l2.BufType,
memory: v4l2.Memory,
buffers: []Buffer,
memories: [][]u8,

pub fn init(allocator: Allocator, device: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory, count: u32) !BufferManager {
    _ = try device.requestBuffers(buffer_type, memory, count);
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
        .allocator = allocator,
        .buffer_type = buffer_type,
        .memory = memory,
        .buffers = buffers,
        .memories = memories,
    };
}

pub fn deinit(self: BufferManager) void {
    for (self.memories) |memory| {
        std.posix.munmap(@alignCast(memory));
    }
    _ = self.device.requestBuffers(self.buffer_type, self.memory, 0) catch {};
    self.allocator.free(self.buffers);
    self.allocator.free(self.memories);
}

pub fn enqueue(self: BufferManager, buffer: *Buffer) !void {
    _ = try self.device.enqueueBufferRaw(buffer);
}

pub fn dequeue(self: BufferManager) !Buffer {
    return try self.device.dequeueBuffer(self.buffer_type, self.memory);
}

pub fn dataAt(self: BufferManager, buffer: Buffer) []u8 {
    return self.memories[buffer.index][0..buffer.bytesused];
}

pub fn read(self: BufferManager) !struct { []u8, Buffer } {
    const buffer = try self.dequeue();
    const data = self.dataAt(buffer);
    return .{ data, buffer };
}
