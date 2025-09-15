const std = @import("std");
const v4l2 = @import("./root.zig");
const str = @import("./str.zig");

const print = std.debug.print;
const IOC = v4l2.IOC;
const linux = std.os.linux;

pub fn main() !void {
    const dev = try v4l2.Device.initFromNumber(0);
    defer dev.deinit();

    var path: [std.fs.max_path_bytes]u8 = undefined;
    const cap = try dev.capability();
    print("Path: {s}\n", .{try dev.getPath(&path)});
    print("Index: {d}\n", .{try dev.getIndex()});
    print("Driver: {s}\n", .{cap.driver});
    print("Card: {s}\n", .{cap.card});
    print("Bus Info: '{s}'\n", .{cap.bus_info});
    print("Version: {}\n", .{cap.version});
    print("Capabilities (0x{x}): {f}\n", .{ cap.capabilities.toInt(), cap.capabilities });
    print("Device capabilities (0x{x}): {f}\n", .{ cap.device_caps.toInt(), cap.device_caps });
}
