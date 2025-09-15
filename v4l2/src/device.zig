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
        .fd = try std.posix.open(path, .{ .ACCMODE = .RDWR, .NONBLOCK = true }, 0o664), 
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
