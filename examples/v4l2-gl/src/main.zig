const std = @import("std");
const rgfw = @import("rgfw");
const gl = @import("gl");
const v4l2 = @import("v4l2");
const clap = @import("clap");

fn create_texture(width: i32, height: i32) c_uint {
    var texture: c_uint = 0; 
    gl.GenTextures(1, @ptrCast(&texture));
    gl.BindTexture(gl.TEXTURE_2D, texture);
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
    //gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP);
    //gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP);
    gl.TexImage2D(
        gl.TEXTURE_2D,
        0,
        gl.RGB,
        width,
        height,
        0,
        gl.RGB,
        gl.UNSIGNED_BYTE,
        null,
    );
    return texture;
}

fn update_texture(_: c_uint, frame: v4l2.Frame) void {
    gl.TexSubImage2D(
        gl.TEXTURE_2D,
        0,
        0,
        0,
        @intCast(frame.width()),
        @intCast(frame.height()),
        gl.RGB,
        gl.UNSIGNED_BYTE,
        @ptrCast(frame.data.ptr),
    );
}

fn run(n: u8) !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const dev = try v4l2.Device.fromId(n);
    defer dev.deinit();
    
    const capture = v4l2.VideoCapture.init(dev);
    _ = try capture.setFormat(640, 480, v4l2.PixelFmt.rgb24);
    _ = try capture.setFPS(120);
    const fmt = (try capture.getFormat()).fmt.pix;
    const width: i32 = @intCast(fmt.width);
    const height: i32 = @intCast(fmt.height);
    var aspect: f64 = @floatFromInt(height);
    aspect /= @floatFromInt(width);
    const window_width = 1980;
    const window_height: i32 = @intFromFloat(window_width * aspect);
    rgfw.setClassName("RGFW Basic");
    const dims = rgfw.Rect{
        .x = 0,
        .y = 0,
        .width = window_width,
        .height = window_height,
    };
    const window: *rgfw.Window = rgfw.createWindow("V4L2 demo", dims, .{});
    defer window.close();

    var gl_procs: gl.ProcTable = undefined;
    if (!gl_procs.init(rgfw.getProcAddress)) {
        return error.GLInitFailed;
    }
    gl.makeProcTableCurrent(&gl_procs);
    defer gl.makeProcTableCurrent(null);

    gl.Enable(gl.TEXTURE_2D);
    const texture = create_texture(width, height);
    std.debug.print("texture id={}\n", .{texture});
    defer gl.DeleteTextures(1, @ptrCast(&texture));

    const stream = try capture.arm(allocator, .{});
    defer stream.deinit();
    try stream.start();

    var running = true;
    while (running and !window.isPressed(.escape)) {
        while (window.checkEvent() != null) {
            if (window.event.type == .quit) {
                running = false;
                break;
            }
        } 
        const frame = try stream.read();
        std.debug.print("Frame #{} {}x{} {*}\n", .{frame.frameNb(), frame.width(), frame.height(), frame.data.ptr});
        update_texture(texture, frame);
        drawLoop(window);
    }
}

fn drawLoop(window: *rgfw.Window) void {
    window.makeCurrent();

    gl.ClearColor(1, 1, 1, 1);

    gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);

    gl.Begin(gl.QUADS);
    {
        gl.TexCoord2f(0.0, 1.0);
        gl.Vertex3f(-1.0, -1.0, 0.0);

        gl.TexCoord2f(1.0, 1.0);
        gl.Vertex3f(1.0, -1.0, 0.0);
        
        gl.TexCoord2f(1.0, 0.0);
        gl.Vertex3f(1.0, 1.0, 0.0);

        gl.TexCoord2f(0.0, 0.0);
        gl.Vertex3f(-1.0, 1.0, 0.0);
    }
    gl.End();

    window.swapBuffers();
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
        return clap.help(std.io.getStdErr().writer(), clap.Help, &params, .{});
    }

    const n = res.args.device orelse 0;
    try run(n);
}