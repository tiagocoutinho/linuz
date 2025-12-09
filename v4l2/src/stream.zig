const std = @import("std");
const v4l2 = @import("./root.zig");

const Allocator = std.mem.Allocator;

const VideoCapture = v4l2.VideoCapture;
const BufferManager = v4l2.BufferManager;
const Buffer = v4l2.Buffer;
const Format = v4l2.Format;
const BufType = v4l2.BufType;
const Frame = v4l2.Frame;

const Stream = @This();

capture: VideoCapture,
buffer: BufferManager,
format: Format,

pub fn init(allocator: Allocator, capture: VideoCapture) !Stream {
    const buffer = try capture.buffer(allocator);
    errdefer buffer.deinit();
    const format = try capture.getFormat();
    try capture.streamOn();
    return Stream{
        .capture = capture,
        .buffer = buffer,
        .format = format,
    };
}

pub fn deinit(self: Stream) void {
    self.capture.streamOff() catch {
        std.log.warn("Failed to turn off stream", .{});
    };
    self.buffer.deinit();
}

pub fn read(self: Stream) !Frame {
    const frame = try self.buffer.read();
    return Frame{ .data = frame.@"0", .buffer = frame.@"1", .fmt = self.format };
}
