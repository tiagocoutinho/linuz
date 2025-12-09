const std = @import("std");
const v4l2 = @import("./root.zig");
const func = @import("./func.zig");

const Allocator = std.mem.Allocator;
const linux = std.os.linux;

const Device = @This();

allocator: Allocator,
fd: std.posix.fd_t,
filename: []const u8,
index: u8,

pub fn init(allocator: Allocator, path: []const u8) !Device {
    return Device{
        .allocator = allocator,
        .fd = try std.posix.open(path, .{ .ACCMODE = .RDWR, .NONBLOCK = false }, 0o664),
        .filename = try allocator.dupe(u8, path),
        .index = try func.getIndex(path),
    };
}

pub fn fromId(allocator: Allocator, number: u8) !Device {
    var path_buf: [32]u8 = undefined;
    const path = try std.fmt.bufPrint(&path_buf, "/dev/video{}", .{number});
    return init(allocator, path);
}

pub fn deinit(self: Device) void {
    std.posix.close(self.fd);
    self.allocator.free(self.filename);
}

fn ioctl(self: Device, request: v4l2.IOC, arg: *anyopaque) !usize {
    return func.ioctl(self.fd, request, arg);
}

pub fn getPath(self: Device) []const u8 {
    return self.filename;
}

pub fn getIndex(self: Device) u8 {
    return self.index;
}

pub fn queryCapability(self: Device) !v4l2.Capability {
    return func.queryCapability(self.fd);
}

pub fn getFormat(self: Device, buffer_type: v4l2.BufType) !v4l2.Format {
    return func.getFormat(self.fd, buffer_type);
}

pub fn setFormat(self: Device, buffer_type: v4l2.BufType, width: u32, height: u32, pixel_format: v4l2.PixelFmt) !v4l2.Format {
    return func.setFormat(self.fd, buffer_type, width, height, pixel_format);
}

pub fn getTimePerFame(self: Device, buffer_type: v4l2.BufType) !v4l2.Fract {
    return func.getTimePerFame(self.fd, buffer_type);
}

pub fn getFPS(self: Device, buffer_type: v4l2.BufType) !f64 {
    return func.getFPS(self.fd, buffer_type);
}

pub fn setTimePerFrame(self: Device, buffer_type: v4l2.BufType, fraction: v4l2.Fract) !void {
    return func.setTimePerFrame(self.fd, buffer_type, fraction);
}

pub fn getFormats(self: Device, buffer_type: v4l2.BufType, results: *std.ArrayList(v4l2.Fmtdesc)) !void {
    return func.getFormats(self.fd, buffer_type, results);
}

pub fn getFrameSizes(self: Device, pixel_format: v4l2.PixelFmt, results: *std.ArrayList(v4l2.Frmsizeenum)) !void {
    return func.getFrameSizes(self.fd, pixel_format, results);
}

pub fn getFrameIntervals(self: Device, pixel_format: v4l2.PixelFmt, width: u32, height: u32, results: *std.ArrayList(v4l2.Frmivalenum)) !void {
    return func.getFrameIntervals(self.fd, pixel_format, width, height, results);
}
//pub fn queryFormats(self: Device, buffer_type: v4l2.BufType) {
//    const iter = ioctl
//}

pub fn requestBuffers(self: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory, count: u32) !v4l2.Requestbuffers {
    return func.requestBuffers(self.fd, buffer_type, memory, count);
}

pub fn queryBuffer(self: Device, buffer_type: v4l2.BufType, index: u32) !v4l2.Buffer {
    return func.queryBuffer(self.fd, buffer_type, index);
}

pub fn enqueueBufferRaw(self: Device, buffer: *v4l2.Buffer) !void {
    return func.enqueueBufferRaw(self.fd, buffer);
}

pub fn enqueueBuffer(self: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory, index: u32, size: u32) !v4l2.Buffer {
    return func.enqueueBuffer(self.fd, buffer_type, memory, index, size);
}

pub fn dequeueBuffer(self: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory) !v4l2.Buffer {
    return try func.dequeueBuffer(self.fd, buffer_type, memory);
}

pub fn mmapBuffer(self: Device, buffer: *v4l2.Buffer) ![]u8 {
    return func.mmapBuffer(self.fd, buffer);
}

pub fn streamOn(self: Device, buffer_type: v4l2.BufType) !void {
    try func.streamOn(self.fd, buffer_type);
}

pub fn streamOff(self: Device, buffer_type: v4l2.BufType) !void {
    try func.streamOff(self.fd, buffer_type);
}
