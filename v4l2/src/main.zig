const std = @import("std");
const v4l2 = @import("./root.zig");
const str = @import("./str.zig");

const print = std.debug.print;
const IOC = v4l2.IOC;
const linux = std.os.linux;

fn getTrueFieldNames(allocator: std.mem.Allocator, comptime T: type, value: T) ![]const []const u8 {
    const all_fields = std.meta.fields(T);
    var true_count: usize = 0;
    inline for (all_fields) |field| {
        if (@field(value, field.name)) {
            true_count += 1;
        }
    }
    var result = try allocator.alloc([]const u8, true_count);
    var index: usize = 0;
    inline for (all_fields) |field| {
        if (@field(value, field.name)) {
            result[index] = field.name;
            index += 1;
        }
    }
    return result;
}

fn print_fmt(value: anytype) void {
    inline for (std.meta.fields(@TypeOf(value))) |field| {
        if (@field(value, field.name)) {
            print("{s}, ", .{field.name});
        }
    }
}

fn errno_to_string(errno: u32) []const u8 {
    return switch (errno) {
        linux.EINVAL => "Invalid argument",
        linux.EPERM => "Operation not permitted",
        linux.ENOENT => "No such file or directory",
        linux.EBADF => "Bad file descriptor",
        else => "Unknown error",
    };
}

const Cap = extern struct {
    driver: [16:0]u8,
    card: [32:0]u8,
    bus_info: [32:0]u8,
    version: u32,
    capabilities: v4l2.Capabilities,
    device_caps: v4l2.Capabilities,
    reserved: [3]u32,
};

pub fn main() !void {
    const device_path = "/dev/video0";
    const fd = try std.posix.open(device_path, .{ .ACCMODE = .RDWR }, 0o664);
    defer std.posix.close(fd);

    var cap: v4l2.Capability = undefined;
    const ret = linux.ioctl(fd, @intFromEnum(IOC.querycap), @intFromPtr(&cap));
    if (ret < 0) {
        print("Failed to query capabilities: {s}\\n", .{errno_to_string(std.os.linux.getErrno())});
        return;
    }

    const u32caps: u32 = @bitCast(cap.capabilities);
    const u32dev_caps: u32 = @bitCast(cap.device_caps);

    // Print the device capabilities
    print("Driver: {s}\n", .{cap.driver});
    print("Card: {s}\n", .{cap.card});
    print("Bus Info: '{s}'\n", .{cap.bus_info});
    print("Version: {d}\n", .{cap.version});
    print("Capabilities (0x{X}): ", .{u32caps});
    print_fmt(cap.capabilities);
    print("\nDevice capabilities (0x{X}): ", .{u32dev_caps});
    print_fmt(cap.device_caps);
    print("\nHas streaming: {}", .{cap.device_caps.STREAMING});
    print("\nHas tunner: {}", .{cap.device_caps.TUNER});
    print("\n", .{});

    const allocator = std.heap.page_allocator;
    const names = try getTrueFieldNames(allocator, v4l2.Capabilities, cap.capabilities);
    defer allocator.free(names);
    const join = try str.join(allocator, names, ", ");
    defer allocator.free(join);
    print("{s}\n", .{join});

    print("\n", .{});
}
