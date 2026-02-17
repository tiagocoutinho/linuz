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
    try capture.setFormat(1024, 768, .rgb24);
    try capture.setFPS(10);
    const fmt = try capture.getFormat();

    const fWidth: c_int = @intCast(fmt.fmt.pix.width);
    const fHeight: c_int = @intCast(fmt.fmt.pix.height);
    const border = 20;
    const nb = 1;
    const sWidth = nb * fWidth + (nb + 1) * border;
    const sHeight = fHeight + 2 * border + 50;

    ray.InitWindow(@intCast(sWidth), @intCast(sHeight), "Zig V4L2");
    defer ray.CloseWindow();
    ray.SetTargetFPS(30);

    var images: [nb]ray.Image = undefined;
    var textures: [nb]ray.Texture2D = undefined;

    for (0..nb) |i| {
        images[i] = .{
            .width = fWidth,
            .height = fHeight,
            .data = null,
            .format = ray.PIXELFORMAT_UNCOMPRESSED_R8G8B8,
            .mipmaps = 1,
        };
        textures[i] = ray.LoadTextureFromImage(images[i]);
    }

    //var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    //defer _ = gpa.deinit();
    //const allocator = gpa.allocator();
    //const stream = try capture.arm(nb, .{.userptr = allocator});
    const stream = try capture.arm(nb, .mmap);
    defer stream.deinit();
    try stream.start();
    while (!ray.WindowShouldClose()) {
        ray.BeginDrawing();
        defer ray.EndDrawing();

        ray.ClearBackground(ray.GRAY);
        var frame = try stream.dequeFrame();
        defer stream.enqueueFrame(&frame) catch {};
        ray.DrawText(&caps.card, 20, 25, 30, ray.DARKBLUE);

        for (0..nb) |i| {
            ray.UpdateTexture(textures[i], @ptrCast(stream.memories[i]));
            ray.DrawTexture(textures[i], border + @as(c_int, @intCast(i)) * (fWidth + border), border + 50, ray.WHITE);
        }
    }
}
