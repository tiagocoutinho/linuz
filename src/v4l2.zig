const std = @import("std");
const stdout = std.io.getStdOut().writer();
const linux = std.os.linux;
const v4l2 = @cImport({
    @cInclude("linux/videodev2.h");
});

const Capability = packed struct(u32) {
    VIDEO_CAPTURE: bool, // Is a video capture device
    VIDEO_OUTPUT: bool, // Is a video output device
    VIDEO_OVERLAY: bool, // Can do video overlay
    _RESERVED1: bool,
    VBI_CAPTURE: bool, // Is a raw VBI capture device
    VBI_OUTPUT: bool, // Is a raw VBI output device
    SLICED_VBI_CAPTURE: bool, // Is a sliced VBI capture device
    SLICED_VBI_OUTPUT: bool, // Is a sliced VBI output device
    RDS_CAPTURE: bool, // RDS data capture
    VIDEO_OUTPUT_OVERLAY: bool, // Can do video output overlay
    HW_FREQ_SEEK: bool, // Can do hardware frequency seek
    RDS_OUTPUT: bool, // Is an RDS encoder
    VIDEO_CAPTURE_MPLANE: bool,
    VIDEO_OUTPUT_MPLANE: bool,
    VIDEO_M2M_MPLANE: bool,
    VIDEO_M2M: bool,
    TUNER: bool, // has a tuner
    AUDIO: bool, // has audio support
    RADIO: bool, // is a radio device
    MODULATOR: bool, // has a modulator
    SDR_CAPTURE: bool, // Is a SDR capture device
    EXT_PIX_FORMAT: bool, // Supports the extended pixel format
    SDR_OUTPUT: bool, // Is a SDR output device
    META_CAPTURE: bool, // Is a metadata capture device
    READWRITE: bool, // reawrite systemcalls */
    ASYNCIO: bool, // async O */
    STREAMING: bool, // streaming O ioctls */
    META_OUTPUT: bool, // Is a metadata output device
    TOUCH: bool, // Is a touch device
    IO_MC: bool, // Is input/output controlled by the media controller
    _RESERVED2: bool,
    DEVICE_CAPS: bool, // sets device capabilities field
};

fn print_fmt(comptime T: type, value: T) void {
    inline for (std.meta.fields(T)) |field| {
        if (@field(value, field.name)) {
            print("{s}, ", .{field.name});
        }
    }
}

fn errno_to_string(errno: u32) []const u8 {
    return switch (errno) {
        linux.EINVAL => "Invalid argument",
        linux.EPERM => "Operation not permitted",
        linux.ENOENT => "No such file or directory",
        linux.EBADF => "Bad file descriptor",
        else => "Unknown error",
    };
}

fn print(comptime format: []const u8, args: anytype) void {
    _ = stdout.print(format, args) catch {}; // Ignore errors
}

pub fn main() !void {
    const device_path = "/dev/video5";
    const fd = try std.posix.open(device_path, .{ .ACCMODE = .RDWR }, 0o664);
    defer std.posix.close(fd);

    var cap: v4l2.struct_v4l2_capability = undefined;
    const ret = linux.ioctl(fd, v4l2.VIDIOC_QUERYCAP, @intFromPtr(&cap));
    if (ret < 0) {
        std.debug.print("Failed to query capabilities: {s}\\n", .{errno_to_string(std.os.linux.getErrno())});
        return;
    }

    const caps: Capability = @bitCast(cap.capabilities);
    const dev_caps: Capability = @bitCast(cap.device_caps);

    // Print the device capabilities
    print("Driver: {s}\n", .{cap.driver});
    print("Card: {s}\n", .{cap.card});
    print("Bus Info: {s}\n", .{cap.bus_info});
    print("Version: {d}\n", .{cap.version});
    print("Capabilities: ", .{});
    print_fmt(Capability, caps);
    print("\nDevice capabilities: ", .{});
    print_fmt(Capability, dev_caps);
    print("\n", .{});
}
