const std = @import("std");
const v4l2 = @import("./v4l2.zig");
const common = @import("../func.zig");

const Fd = common.Fd;
const IOC = v4l2.IOC;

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

        pub fn next(self: *Self) !?T {
            const result = common.ioctlRaw(self.fd, self.request, @intFromPtr(&self.obj));
            return switch (std.posix.errno(result)) {
                .SUCCESS => { self.index += 1; return self.obj;},
                .INVAL => null,
                else => error.ioctlFailed,
            };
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
