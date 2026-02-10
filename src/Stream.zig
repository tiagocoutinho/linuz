const std = @import("std");
const v4l2 = @import("./v4l2.zig");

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

pub fn init(capture: VideoCapture, buffer: BufferManager) !Stream {
    return Stream{
        .capture = capture,
        .buffer = buffer,
        .format = try capture.getFormat(),
    };
}

pub fn start(self: Stream) !void {
    try self.capture.streamOn();
}

pub fn deinit(self: Stream) void {
    self.capture.streamOff() catch {
        std.log.warn("Failed to turn off stream", .{});
    };
    self.buffer.deinit();
}

pub fn next(self: Stream) !Frame {
    const data, const buffer = try self.buffer.read();
    return Frame{ .data = data, .buffer = buffer, .fmt = self.format };
}

pub fn destroyFrame(self: Stream, frame: *Frame) void {
    var buf = frame.buffer;
    self.buffer.enqueue(&buf) catch {};
    frame.data = "";
}
