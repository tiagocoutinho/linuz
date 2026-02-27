const std = @import("std");
const v4l2 = @import("v4l2");

const print = std.debug.print;

pub fn main() !void {
    var args = std.process.args();
    _ = args.skip();
    const arg = args.next() orelse "0";
    const n = try std.fmt.parseInt(u8, arg, 10);
    const dev = try v4l2.Device.fromId(n);
    defer dev.deinit();

    const capture = v4l2.Capture.init(dev);
    try capture.setFormat(320, 240, .grey);
    try capture.setFPS(10);

    const stream = try capture.arm(2, .mmap);
    defer stream.deinit();

    try stream.start();
    while (true) {
        var frame = try stream.next();
        defer stream.free(&frame) catch {};
        print("{f}\n", .{frame});
    }
}
