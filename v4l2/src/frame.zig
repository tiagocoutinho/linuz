const std = @import("std");
const v4l2 = @import("./root.zig");
const Buffer = v4l2.Buffer;
const Format = v4l2.Format;

const Frame = @This();

data: []u8,
buffer: Buffer,
fmt: Format,

pub fn width(self: Frame) u32 {
    return self.fmt.fmt.pix.width;
}

pub fn height(self: Frame) u32 {
    return self.fmt.fmt.pix.height;
}

pub fn size(self: Frame) u32 {
    return self.buffer.bytesused;
}

pub fn pixelFormat(self: Frame) v4l2.PixelFmt {
    return self.fmt.fmt.pix.pixelformat;
}

pub fn frameNb(self: Frame) u32 {
    return self.buffer.sequence;
}

pub fn format(self: Frame, comptime _: []const u8, _: std.fmt.FormatOptions, writer: anytype) !void {
    try writer.print("#{} {}x{} {s} size={} bytes", .{ self.frameNb(), self.width(), self.height(), @tagName(self.pixelFormat()), self.size() });
}
