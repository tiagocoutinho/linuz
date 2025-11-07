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

    const dev = try v4l2.Device.fromId(allocator, 190);
    defer dev.deinit();
    const cap = v4l2.VideoCapture.init(dev, v4l2.Memory.mmap, 2);
    const stream = try cap.stream();
    defer stream.deinit();

    var formats = std.ArrayList(v4l2.Fmtdesc).init(allocator);
    defer formats.deinit();
    try cap.getFormats(&formats);
    print("Formats:\n", .{});
    for (formats.items) |format| {
        print("  [{}] {s} {s}\n", .{ format.index, @tagName(format.pixelformat), format.description });

        var sizes = std.ArrayList(v4l2.Frmsizeenum).init(allocator);
        defer sizes.deinit();
        try cap.getFrameSizes(format.pixelformat, &sizes);
        for (sizes.items) |size| {
            if (size.type == v4l2.Frmsizetypes.discrete) {
                const width = size.m.discrete.width;
                const height = size.m.discrete.height;
                print("    {}x{} - FPS: ", .{ width, height });

                var intervals = std.ArrayList(v4l2.Frmivalenum).init(allocator);
                defer intervals.deinit();
                try cap.getFrameIntervals(size.pixel_format, width, height, &intervals);
                for (intervals.items) |interval| {
                    const fps = interval.m.discrete.denominator / interval.m.discrete.numerator;
                    print("{}, ", .{fps});
                }
                print("\n", .{});
            } else {
                const step = size.m.stepwise;
                print("    [{}:{}:{}]x[{}:{}:{}]\n", .{ step.min_width, step.max_width, step.step_width, step.min_height, step.max_height, step.step_height });
            }
        }
    }

    const fmt = try cap.getFormat();
    const fps = try cap.getFPS();
    print("Current format: {}x{} at {d} FPS\n", .{ fmt.fmt.pix.width, fmt.fmt.pix.height, fps });

    //while (true) {
    //    const frame = try stream.read();
    //    print("Frame {f}\n", .{frame});
    //}
}
