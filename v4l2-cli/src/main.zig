const std = @import("std");
const v4l2 = @import("v4l2");
const clap = @import("clap");

const print = std.debug.print;

pub const std_options: std.Options = .{
    .log_level = .debug,
};

pub fn run(n: u8) !void {
    const dev = try v4l2.Device.fromId(n);
    defer dev.deinit();

    const caps = try dev.queryCapability();
    print("Driver: {s}\n", .{caps.driver});
    print("Card: {s}\n", .{caps.card});
    print("Bus: {s}\n", .{caps.bus_info});
    print("Capabilities: {f}\n", .{caps.capabilities});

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

    //var gpa = switch (std.builtin.mode) {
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

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const params = comptime clap.parseParamsComptime(
        \\-h, --help             Display this help and exit.
        \\-n, --number <u8>      Device number
        \\
    );

    var diag = clap.Diagnostic{};
    var res = clap.parse(clap.Help, &params, clap.parsers.default, .{
        .diagnostic = &diag,
        .allocator = allocator,
    }) catch |err| {
        // Report useful error and exit.
        try diag.reportToFile(.stderr(), err);
        return err;
    };
    defer res.deinit();

    if (res.args.help != 0) {
        return clap.helpToFile(.stderr(), clap.Help, &params, .{});
    }

    const n = res.args.number orelse 0;
    try run(n);
}
