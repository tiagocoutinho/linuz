const std = @import("std");
const linuz = @import("linuz");

const print = std.debug.print;
const VideoDevice = linuz.video.Device;
const VideoCapture = linuz.video.Capture;

pub fn main() !void {
    var args = std.process.args();
    _ = args.skip();
    const arg = args.next() orelse "0";
    const n = try std.fmt.parseInt(u8, arg, 10);
    const dev = try VideoDevice.fromId(n);
    defer dev.deinit();

    const capture = VideoCapture.init(dev);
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
