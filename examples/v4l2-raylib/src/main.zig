const std = @import("std");
const v4l2 = @import("v4l2");
const ray = @cImport({
    @cInclude("raylib.h");
});

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();
    var args = std.process.args();
    _ = args.skip();
    const arg = args.next() orelse "0";
    const n = try std.fmt.parseInt(u8, arg, 10);

    ray.SetTraceLogLevel(ray.LOG_ERROR);

    const dev = try v4l2.Device.fromId(n);
    defer dev.deinit();
    const caps = try dev.queryCapability();
    const capture = v4l2.VideoCapture.init(dev);
    try capture.setFormat(1280, 960, .rgb24);
    try capture.setFPS(30);
    const fmt = try capture.getFormat();

    const fWidth: c_int = @intCast(fmt.fmt.pix.width);
    const fHeight: c_int = @intCast(fmt.fmt.pix.height);
    const sWidth = fWidth + 40;
    const sHeight = fHeight + 40 + 50;

    ray.InitWindow(@intCast(sWidth), @intCast(sHeight), "Zig V4L2");
    defer ray.CloseWindow();
    var texture: ray.Texture2D = undefined;
    ray.SetTargetFPS(30);

    const img: ray.Image = .{
        .width = fWidth,
        .height = fHeight,
        .data = null,
        .format = ray.PIXELFORMAT_UNCOMPRESSED_R8G8B8,
        .mipmaps = 1,
    };
    texture = ray.LoadTextureFromImage(img);

    const stream = try capture.armUser(allocator, 2);
    defer stream.deinit(allocator);
    try stream.start();
    while (!ray.WindowShouldClose()) {
        ray.BeginDrawing();
        defer ray.EndDrawing();

        ray.ClearBackground(ray.GRAY);
        var frame = try stream.dequeFrame();
        defer stream.enqueueFrame(&frame) catch {};
        ray.DrawText(&caps.card, 20, 25, 30, ray.DARKBLUE);
        ray.UpdateTexture(texture, @ptrCast(frame.data.ptr));
        ray.DrawTexture(texture, 20, 20 + 50, ray.WHITE);
    }
}
