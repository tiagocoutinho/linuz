const std = @import("std");
const v4l2 = @import("./root.zig");
const str = @import("./str.zig");

const print = std.debug.print;
const IOC = v4l2.IOC;
const linux = std.os.linux;

pub const std_options: std.Options = .{
    .log_level = .debug,
};

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const dev = try v4l2.Device.fromId(allocator, 0);
    defer dev.deinit();
    const cap = v4l2.VideoCapture.init(dev, v4l2.Memory.mmap, 2);
    const stream = try cap.stream();
    defer stream.deinit();

    var formats = std.ArrayList(v4l2.Fmtdesc).init(allocator);
    try cap.getFormats(&formats);
    print("Formats:\n", .{});
    for (formats.items) |format| {
        print("  [{}] {s} {s}\n", .{format.index, @tagName(format.pixelformat), format.description});
    }
    while (true) {
        const frame = try stream.read();
        print("Frame {f}\n", .{frame});
    }
}
