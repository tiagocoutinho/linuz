const std = @import("std");
const v4l2 = @import("./v4l2.zig");

const _ioctl = std.posix.system.ioctl;
const _errno = std.posix.errno;
const linux = std.os.linux;
const Fd = std.posix.fd_t;
const IOC = v4l2.IOC;

fn ioctlRaw(fd: Fd, request: IOC, arg: usize) c_int {
    return _ioctl(fd, @bitCast(@intFromEnum(request)), arg);
}

pub fn ioctl(fd: Fd, request: IOC, arg: *anyopaque) !void {
    const ret = ioctlRaw(fd, request, @intFromPtr(arg));
    return switch (_errno(ret)) {
        .SUCCESS => return,
        .INVAL => error.InvalidArgument,
        .BADF => error.InvalidFileDescriptor,
        .NOTTY => error.NotADevice,
        else => error.IoctlFailed,
    };
}

pub fn BaseIterator(comptime T: type) type {
    return struct {
        fd: Fd,
        request: IOC,
        obj: T,
        index: u32 = 0,

        const Self = @This();

        pub fn init(fd: Fd, request: IOC, base: T) Self {
            return .{
                .fd = fd,
                .request = request,
                .obj = base,
            };
        }

        fn ioctl(self: *Self) !?T {
            const result = ioctlRaw(self.fd, self.request, @intFromPtr(&self.obj));
            return switch (_errno(result)) {
                .SUCCESS => self.obj,
                .INVAL => null,
                else => error.ioctlFailed,
            };
        }

        pub fn next(self: *Self) !?T {
            const optional_result = try self.ioctl();
            if (optional_result) |result| {
                self.index += 1;
                return result;
            }
            return null;
        }
    };
}

pub fn Iterator(comptime T: type) type {
    return struct {
        it: BaseIterator(T),

        const Self = @This();

        pub fn init(fd: Fd, request: IOC, base: T) Self {
            return .{ .it = .init(fd, request, base) };
        }

        fn ioctl(self: *Self) !?T {
            return self.it.ioctl();
        }

        pub fn next(self: *Self) !?T {
            self.it.obj.index = self.it.index;
            return self.it.next();
        }
    };
}
