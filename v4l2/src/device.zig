const std = @import("std");
const v4l2 = @import("./root.zig");

const linux = std.os.linux;
const max_path_bytes = std.fs.max_path_bytes;
const prefix = "/dev/video";

const Device = @This();

fd: std.posix.fd_t,

pub fn init(path: []const u8) !Device {
    const fd = try std.posix.open(path, .{ .ACCMODE = .RDWR, .NONBLOCK = true }, 0o664);
    return .{ .fd = fd };
}

pub fn initFromNumber(number: u8) !Device {
    var path_buf: [32]u8 = undefined;
    const path = try std.fmt.bufPrint(&path_buf, "/dev/video{}", .{number});
    return init(path);
}

pub fn deinit(self: Device) void {
    std.posix.close(self.fd);
}

pub fn getPath(self: Device, out_buffer: *[max_path_bytes]u8) ![]u8 {
    return std.os.getFdPath(self.fd, out_buffer);
}

pub fn getIndex(self: Device) !u8 {
    var buff: [max_path_bytes]u8 = undefined;
    const path = try self.getPath(&buff);
    const index_str = path[prefix.len..];
    return try std.fmt.parseInt(u8, index_str, 10);
}

fn ioctl(self: Device, request: v4l2.IOC, arg: usize) !usize {
    const ret = linux.ioctl(self.fd, @intFromEnum(request), arg);
    if (ret < 0) {
        return switch (std.os.errno(ret)) {
            .INVAL => error.InvalidArgument,
            .BADF => error.InvalidFileDescriptor,
            .NOTTY => error.NotADevice,
            else => error.IoctlFailed,
        };
    }
    return ret;
}

pub fn capability(self: Device) !v4l2.Capability {
    var cap: v4l2.Capability = undefined;
    _ = try self.ioctl(v4l2.IOC.querycap, @intFromPtr(&cap));
    return cap;
}
