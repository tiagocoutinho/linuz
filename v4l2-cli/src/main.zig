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

    const capture = v4l2.VideoCapture.init(dev);

    const curr_fmt = (try capture.getFormat()).fmt.pix;
    const curr_fps = try capture.getFPS();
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

    print("Current format: {}x{} {f} at {d} FPS\n", .{ curr_fmt.width, curr_fmt.height, curr_fmt.pixelformat, curr_fps });
}

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const params = comptime clap.parseParamsComptime(
        \\-h, --help             Display this help and exit.
        \\-d, --device <u8>      Device number
        \\--log-level <level>    Log level
    );

    const parsers = .{
        .u8 = clap.parsers.int(u8, 0),
        .level = clap.parsers.enumeration(std.log.Level),
    };
    var res = try clap.parse(clap.Help, &params, parsers, .{
        .allocator = allocator,
    });
    defer res.deinit();

    if (res.args.help != 0) {
        return clap.helpToFile(.stderr(), clap.Help, &params, .{});
    }

    const n = res.args.device orelse 0;
    try run(n);
}
