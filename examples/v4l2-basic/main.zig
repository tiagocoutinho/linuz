const std = @import("std");
const v4l2 = @import("v4l2");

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

    var buffer: [256]u8 = undefined;
    var fba: std.heap.FixedBufferAllocator = .init(&buffer);
    const allocator = fba.allocator();

    const stream = try capture.armDynamic(allocator, 2, .mmap);
    defer stream.deinit();

    try stream.start();
    while (true) {
        var frame = try stream.next();
        defer stream.free(&frame) catch {};
        std.debug.print("{f}\n", .{frame});
    }
}
