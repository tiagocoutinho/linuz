const std = @import("std");
const v4l2 = @import("./root.zig");
const str = @import("./str.zig");

const print = std.debug.print;
const IOC = v4l2.IOC;
const linux = std.os.linux;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var iter = try v4l2.PathIterator.init();
    defer iter.deinit();

    print("Devices:\n", .{});
    while (try iter.next(allocator)) |path| {
        defer allocator.free(path);
        const dev = try v4l2.Device.init(allocator, path);
        defer dev.deinit();
        print("=== {s} ==========\n", .{path});
        const cap = try dev.queryCapability();
        print("Path: {s}\n", .{dev.getPath()});
        print("Index: {d}\n", .{dev.getIndex()});
        print("Driver: {s}\n", .{cap.driver});
        print("Card: {s}\n", .{cap.card});
        print("Bus Info: '{s}'\n", .{cap.bus_info});
        print("Version: {f} ({d})\n", .{cap.version, cap.version});
        print("Capabilities (0x{x}): {f}\n", .{ cap.capabilities.toInt(), cap.capabilities });
        print("Device capabilities (0x{x}): {f}\n\n", .{ cap.device_caps.toInt(), cap.device_caps });
        if (cap.device_caps.VIDEO_CAPTURE) {
            print("Format: {f}", .{dev.getFormat(v4l2.BufType.video_capture)});
        }
    }
}
