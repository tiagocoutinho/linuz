const std = @import("std");
const v4l2 = @import("./root.zig");

const Fd = std.posix.fd_t;
const linux = std.os.linux;
const PREFIX = "/dev/video";
const IOC = v4l2.IOC;

pub fn getIndex(path: []const u8) !u8 {
    return try std.fmt.parseInt(u8, path[PREFIX.len..], 10);
}

pub fn ioctl(fd: Fd, request: v4l2.IOC, arg: *anyopaque) !usize {
    const ret = linux.ioctl(fd, @intFromEnum(request), @intFromPtr(arg));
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

pub fn queryCapability(fd: Fd) !v4l2.Capability {
    var cap: v4l2.Capability = undefined;
    _ = try ioctl(fd, IOC.querycap, &cap);
    return cap;
}

pub fn getFormat(fd: Fd, buffer_type: v4l2.BufType) !v4l2.Format {
    var fmt: v4l2.Format = .{ .type = @as(u32, buffer_type) };
    _ = try ioctl(fd, IOC.g_fmt, &fmt);
    return fmt;
}

pub const PathIterator = struct {
    dir: std.fs.Dir,
    iterator: std.fs.Dir.Iterator,

    pub fn init() !PathIterator {
        const dir = try std.fs.openDirAbsolute("/dev", .{ .iterate = true });
        return PathIterator{
            .dir = dir,
            .iterator = dir.iterate(),
        };
    }

    pub fn deinit(self: *PathIterator) void {
        self.dir.close();
    }

    /// Returns the next V4L2 device path or null if no more devices are found.
    /// The caller is responsible for freeing the returned path.
    pub fn next(self: *PathIterator, allocator: std.mem.Allocator) !?[]u8 {
        while (try self.iterator.next()) |entry| {
            // Check for entries starting with "video" followed by digits
            if (!std.mem.startsWith(u8, entry.name, "video")) {
                continue;
            }
            for (entry.name["video".len..]) |c| {
                if (!std.ascii.isDigit(c)) {
                    continue;
                }
            }
            return try std.fs.path.join(allocator, &[_][]const u8{ "/dev", entry.name });
        }
        return null;
    }
};
