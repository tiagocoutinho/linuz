const std = @import("std");
const v4l2 = @import("v4l2");
const clap = @import("clap");
const ray = @cImport({
    @cInclude("raylib.h");
});

const print = std.debug.print;
const IOC = v4l2.IOC;
const linux = std.os.linux;

pub const std_options: std.Options = .{
    .log_level = .info,
};

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const params = comptime clap.parseParamsComptime(
        \\-h, --help             Display this help and exit.
        \\-d, --device <u8>      Device number
    );
    const parsers = .{
        .u8 = clap.parsers.int(u8, 0),
    };
    var res = try clap.parse(clap.Help, &params, parsers, .{
        .allocator = allocator,
    });
    defer res.deinit();

    if (res.args.help != 0) {
        return clap.helpToFile(.stderr(), clap.Help, &params, .{});
    }
    
    const n = res.args.device orelse 0;
    
    ray.SetTraceLogLevel(ray.LOG_WARNING);

    const dev = try v4l2.Device.fromId(n);
    defer dev.deinit();
    const caps = try dev.queryCapability();
    const video_capture = v4l2.VideoCapture.init(dev);
    _ = try video_capture.setFormat(1280, 960, v4l2.PixelFmt.grey);
    try video_capture.setTimePerFrame(.{ .numerator = 1, .denominator = 120 });
    const fmt = try video_capture.getFormat();

    const c_frame_width: c_int = @intCast(fmt.fmt.pix.width);
    const c_frame_height: c_int = @intCast(fmt.fmt.pix.height);

    const screenWidth = c_frame_width + 40;
    const screenHeight = c_frame_height + 40 + 50;

    ray.InitWindow(@intCast(screenWidth), @intCast(screenHeight), "V4L2");
    defer ray.CloseWindow();
    var texture: ray.Texture2D = undefined;
    ray.SetTargetFPS(120);

    const stream = try video_capture.arm(allocator, .{});
    defer stream.deinit();
    try stream.start();
    var frameNb: u64 = 0;
    while (!ray.WindowShouldClose()) {
        ray.BeginDrawing();
        defer ray.EndDrawing();

        ray.ClearBackground(ray.GRAY);
        ray.DrawText(&caps.card, 20, 25, 30, ray.DARKBLUE);

        var frame = try stream.next();
        defer stream.destroyFrame(&frame);

        if (frameNb == 0) {
            const img: ray.Image = .{
                .width = c_frame_width,
                .height = c_frame_height,
                .data = @ptrCast(frame.data.ptr),
                .format = ray.PIXELFORMAT_UNCOMPRESSED_GRAYSCALE,
                .mipmaps = 1,
            };
            texture = ray.LoadTextureFromImage(img);
        } else {
            ray.UpdateTexture(texture, @ptrCast(frame.data.ptr));
        }
        ray.DrawTexture(texture, 20, 20 + 50, ray.WHITE);
        frameNb += 1;
    }
}
