const std = @import("std");
const v4l2 = @import("v4l2");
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
    ray.SetTraceLogLevel(ray.LOG_WARNING);

    const dev = try v4l2.Device.fromId(10);
    defer dev.deinit();
    const caps = try dev.queryCapability();
    const video_capture = v4l2.VideoCapture.init(dev);
    _ = try video_capture.setFormat(640, 480, v4l2.PixelFmt.grey);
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

        const frame = try stream.read();
        print("Frame #{}\n", .{frame.frameNb()});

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
