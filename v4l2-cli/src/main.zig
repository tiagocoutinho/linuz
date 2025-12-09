const std = @import("std");
const builtin = @import("builtin");

const v4l2 = @import("v4l2");

const print = std.debug.print;

pub const std_options: std.Options = .{
    .log_level = .debug,
};

pub fn main() !void {
    const dev = try v4l2.Device.fromId(10);
    defer dev.deinit();
    const capture = v4l2.VideoCapture.init(dev, v4l2.Memory.mmap, 2);

    var formats = capture.iterFormats();
    print("Formats:\n", .{});
    while (try formats.next()) |format| {
        print("  [{}] {s} {s}\n", .{ format.index, @tagName(format.pixelformat), format.description });

        var sizes = capture.iterFrameSizes(format.pixelformat);
        while (try sizes.next()) |size| {
            if (size.type == v4l2.Frmsizetypes.discrete) {
                const width = size.m.discrete.width;
                const height = size.m.discrete.height;
                print("    {}x{} - FPS: ", .{ width, height });

                var intervals = capture.iterFrameIntervals(size.pixel_format, width, height);
                while (try intervals.next()) |interval| {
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

    const fmt = try capture.getFormat();
    const fps = try capture.getFPS();
    print("Current format: {}x{} at {d} FPS\n", .{ fmt.fmt.pix.width, fmt.fmt.pix.height, fps });

    //var gpa = switch (builtin.mode) {
    //    .Debug => std.heap.DebugAllocator(.{}){},
    //    else => std.heap.GeneralPurposeAllocator(.{}){},
    //};
    //defer _ = gpa.deinit();
    //const allocator = gpa.allocator();
    //const stream = try capture.stream(allocator);
    //defer stream.deinit();
    //while (true) {
    //    const frame = try stream.read();
    //    print("Frame #{}\n", .{frame.frameNb()});
    //}
}
