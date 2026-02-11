const std = @import("std");
const v4l2 = @import("v4l2");

pub fn main() !void {
    var args = std.process.args();
    _ = args.skip();
    const arg = args.next() orelse "0";
    const n = try std.fmt.parseInt(u8, arg, 10);
    const dev = try v4l2.Device.fromId(n);
    defer dev.deinit();
    const capture = v4l2.VideoCapture.init(dev);
    try capture.setFormat(640, 480, .grey);
    try capture.setFPS(10);
    
    const stream = try capture.stream(2);
    defer stream.deinit();
    
    try stream.start();
    while (true) {
        var frame = try stream.dequeFrame();
        defer stream.enqueueFrame(&frame) catch {};
        std.debug.print("{f}\n", .{frame});
    }
}
