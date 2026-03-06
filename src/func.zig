const std = @import("std");
const posix = std.posix;

pub const Fd = posix.fd_t;

pub fn open(path: []const u8) !Fd {
    return posix.open(path, .{ .ACCMODE = .RDWR, .NONBLOCK = false }, 0o664);
}

pub fn close(fd: Fd) void {
    posix.close(fd);
}

pub fn ioctlRaw(fd: Fd, request: anytype, arg: usize) c_int {
    return posix.system.ioctl(fd, @bitCast(@intFromEnum(request)), arg);
}

pub fn ioctl(fd: Fd, request: anytype, arg: *anyopaque) !void {
    const ret = ioctlRaw(fd, request, @intFromPtr(arg));
    return switch (posix.errno(ret)) {
        .SUCCESS => return,
        .INVAL => error.InvalidArgument,
        .BADF => error.InvalidFileDescriptor,
        .NOTTY => error.NotADevice,
        .NOENT => error.NoEntry,
        else => error.IoctlFailed,
    };
}

pub fn Device(IOC: type) type {
    const ioctl_ = ioctl;
    return struct {
        fd: Fd,
        path: []const u8,

        pub fn init(path: []const u8) !Device {
            return .{
                .fd = try open(path),
                .path = path,
            };
        }

        pub fn deinit(self: Device) void {
            close(self.fd);
        }

        pub fn ioctl(self: Device, request: IOC, arg: *anyopaque) !void {
            return ioctl_(self.fd, request, arg);
        }
    };
}

pub fn format_bits(value: anytype, writer: anytype) !void {
    try writer.print("[", .{});
    var first = true;
    inline for (std.meta.fields(@TypeOf(value))) |field| {
        if ((field.type == bool) and @field(value, field.name)) {
            if (first) {
                try writer.print("{s}", .{field.name});
                first = false;
            } else {
                try writer.print(", {s}", .{field.name});
            }
        }
    }
    try writer.print("]", .{});
}

pub fn format_struct(struct_: anytype, writer: anytype) !void {
    var first: bool = true;
    inline for (std.meta.fields(@TypeOf(struct_))) |field| {
        if (!first) {
            try writer.writeAll(", ");
        }
        first = false;
        const value = @field(struct_, field.name);
        switch (@typeInfo(field.type)) {
            .@"enum" => try writer.print("{s}={s}", .{ field.name, @tagName(value) }),
            .pointer => try writer.print("{s}={s}", .{ field.name, value }),
            .int => try writer.print("{s}={}", .{ field.name, value }),
            .@"struct" => try writer.print("{s}={f}", .{ field.name, value }),
            .array => |arr_info| {
                if (arr_info.child == u8) {
                    try writer.print("{s}=\"{s}\"", .{ field.name, value });
                }
            },
            else => {},
        }
    }
}