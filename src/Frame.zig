const std = @import("std");
const v4l2 = @import("./v4l2.zig");

const Frame = @This();

/// Frame image data
data: []u8,

/// Frame buffer information
buffer: v4l2.Buffer,

/// Frame format
fmt: v4l2.Format,

/// Frame width in pixels
pub fn width(self: Frame) u32 {
    return self.fmt.fmt.pix.width;
}

/// Frame height in pixels
pub fn height(self: Frame) u32 {
    return self.fmt.fmt.pix.height;
}

/// Frame size in bytes
pub fn size(self: Frame) u32 {
    return self.buffer.bytesused;
}

/// Frame pixel format
pub fn pixelFormat(self: Frame) v4l2.PixelFmt {
    return self.fmt.fmt.pix.pixelformat;
}

/// Frame number in the current acquisition
pub fn frameNb(self: Frame) u32 {
    return self.buffer.sequence;
}

/// Format helper
pub fn format(self: Frame, writer: anytype) !void {
    try writer.print("#{} {}x{} {f} size={} bytes", .{ self.frameNb(), self.width(), self.height(), self.pixelFormat(), self.size() });
}
