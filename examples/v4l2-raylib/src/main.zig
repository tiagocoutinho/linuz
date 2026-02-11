const std = @import("std");
const v4l2 = @import("v4l2");
const ray = @cImport({
    @cInclude("raylib.h");
});

pub fn main() !void {
    var args = std.process.args();
    _ = args.skip();
    const arg = args.next() orelse "0";
    const n = try std.fmt.parseInt(u8, arg, 10);

    ray.SetTraceLogLevel(ray.LOG_ERROR);

    const dev = try v4l2.Device.fromId(n);
    defer dev.deinit();
    const caps = try dev.queryCapability();
    const capture = v4l2.VideoCapture.init(dev);
    try capture.setFormat(1280, 960, .grey);
    try capture.setFPS(30);
    const fmt = try capture.getFormat();

    const c_frame_width: c_int = @intCast(fmt.fmt.pix.width);
    const c_frame_height: c_int = @intCast(fmt.fmt.pix.height);

    const screenWidth = c_frame_width + 40;
    const screenHeight = c_frame_height + 40 + 50;

    ray.InitWindow(@intCast(screenWidth), @intCast(screenHeight), "V4L2");
    defer ray.CloseWindow();
    var texture: ray.Texture2D = undefined;
    ray.SetTargetFPS(120);

    const stream = try capture.stream(2);
    defer stream.deinit();
    try stream.start();
    var frameNb: u64 = 0;
    while (!ray.WindowShouldClose()) {
        ray.BeginDrawing();
        defer ray.EndDrawing();

        ray.ClearBackground(ray.GRAY);
        ray.DrawText(&caps.card, 20, 25, 30, ray.DARKBLUE);

        var frame = try stream.dequeFrame();
        defer stream.enqueueFrame(&frame) catch {};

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
