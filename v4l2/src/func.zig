const std = @import("std");
const v4l2 = @import("./root.zig");
const ioctllib = @import("./ioctl.zig");

const Fd = std.posix.fd_t;
const linux = std.os.linux;
const PREFIX = "/dev/video";
const IOC = v4l2.IOC;
const ioctl = ioctllib.ioctl;

pub fn f64ToRational(x: f64) struct { numerator: u32, denominator: u32 } {
    const maxU32 = std.math.maxInt(u32);
    const max_denominator = std.math.Min(maxU32, maxU32 / x);

    const a = std.math.abs(x);

    // Initialize continued fraction variables
    var num1: u64 = 1;
    var num2: u64 = 0;
    var den1: u64 = 0;
    var den2: u64 = 1;
    var b: u64 = @as(u64, @intFromFloat(a));
    var f = a - @as(f64, @floatFromInt(b));

    // Continued fraction algorithm
    while (f > std.math.f64_epsilon and den2 <= max_denominator) {
        const reciprocal = 1.0 / f;
        b = @as(u64, @intFromFloat(reciprocal));
        f = reciprocal - @as(f64, @floatFromInt(b));

        // Update numerator and denominator
        const new_num = b * num1 + num2;
        const new_den = b * den1 + den2;

        // Check for overflow
        if (new_num > std.math.maxInt(u32) or new_den > std.math.maxInt(u32)) break;

        num2 = num1;
        num1 = new_num;
        den2 = den1;
        den1 = new_den;
    }
    return .{ .numerator = @as(u32, @intCast(num1)), .denominator = @as(u32, @intCast(den1)) };
}

pub fn getIndex(path: []const u8) !u8 {
    return try std.fmt.parseInt(u8, path[PREFIX.len..], 10);
}

pub fn queryCapability(fd: Fd) !v4l2.Capability {
    var cap: v4l2.Capability = undefined;
    try ioctl(fd, IOC.querycap, &cap);
    return cap;
}

pub fn getFormat(fd: Fd, buffer_type: v4l2.BufType) !v4l2.Format {
    var fmt: v4l2.Format = undefined;
    fmt.type = buffer_type;
    try ioctl(fd, IOC.g_fmt, &fmt);
    return fmt;
}

pub fn getFormats(fd: Fd, buffer_type: v4l2.BufType, results: *std.ArrayList(v4l2.Fmtdesc)) !void {
    var fmt: v4l2.Fmtdesc = undefined;
    fmt.type = buffer_type;
    var iter = ioctllib.Iterator(v4l2.Fmtdesc).init(fd, IOC.enum_fmt, fmt);
    while (try iter.next()) |r| {
        try results.append(r);
    }
}

pub fn getFrameSizes(fd: Fd, pixel_format: v4l2.PixelFmt, results: *std.ArrayList(v4l2.Frmsizeenum)) !void {
    var fmt: v4l2.Frmsizeenum = undefined;
    fmt.pixel_format = pixel_format;
    var iter = ioctllib.Iterator(v4l2.Frmsizeenum).init(fd, IOC.enum_framesizes, fmt);
    while (try iter.next()) |r| {
        try results.append(r);
    }
}

pub fn getFrameIntervals(fd: Fd, pixel_format: v4l2.PixelFmt, width: u32, height: u32, results: *std.ArrayList(v4l2.Frmivalenum)) !void {
    var fmt: v4l2.Frmivalenum = undefined;
    fmt.pixel_format = pixel_format;
    fmt.width = width;
    fmt.height = height;
    var iter = ioctllib.Iterator(v4l2.Frmivalenum).init(fd, IOC.enum_frameintervals, fmt);
    while (try iter.next()) |r| {
        try results.append(r);
    }
}

pub fn setFormat(fd: Fd, buffer_type: v4l2.BufType, width: u32, height: u32, pixel_format: v4l2.PixelFmt) !v4l2.Format {
    var fmt: v4l2.Format = undefined;
    fmt.type = buffer_type;
    fmt.fmt.pix.pixelformat = pixel_format;
    fmt.fmt.pix.field = v4l2.Field.any;
    fmt.fmt.pix.width = width;
    fmt.fmt.pix.height = height;
    fmt.fmt.pix.bytesperline = 0;
    fmt.fmt.pix.sizeimage = 0;
    try ioctl(fd, IOC.s_fmt, &fmt);
}

pub fn getFPS(fd: Fd, buffer_type: v4l2.BufType) !f64 {
    var arg: v4l2.Streamparm = undefined;
    arg.type = buffer_type;
    try ioctl(fd, IOC.g_parm, &arg);
    var numerator = arg.parm.capture.timeperframe.numerator;
    var denominator = arg.parm.capture.timeperframe.denominator;
    if (buffer_type == v4l2.BufType.video_output) {
        numerator = arg.parm.output.timeperframe.numerator;
        denominator = arg.parm.output.timeperframe.denominator;
    }
    return @as(f64, @floatFromInt(denominator)) / @as(f64, @floatFromInt(numerator));
}

pub fn setFPS(fd: Fd, buffer_type: v4l2.BufType, fps: 64) !void {
    var arg: v4l2.Streamparm = undefined;
    arg.type = buffer_type;
    const fraction = f64ToRational(fps);
    if (buffer_type == v4l2.BufType.video_capture) {
        arg.parm.capture.timeperframe.denominator = fraction.numerator;
        arg.parm.capture.timeperframe.numerator = fraction.denominator;
    } else {
        arg.parm.output.timeperframe.denominator = fraction.numerator;
        arg.parm.output.timeperframe.numerator = fraction.denominator;
    }

    try ioctl(fd, IOC.s_parm, &arg);
}

pub fn requestBuffers(fd: Fd, buffer_type: v4l2.BufType, memory: v4l2.Memory, count: u32) !v4l2.Requestbuffers {
    var request: v4l2.Requestbuffers = undefined;
    request.type = buffer_type;
    request.memory = memory;
    request.count = count;
    try ioctl(fd, IOC.reqbufs, &request);
    return request;
}

pub fn queryBuffer(fd: Fd, buffer_type: v4l2.BufType, index: u32) !v4l2.Buffer {
    var buffer: v4l2.Buffer = undefined;
    buffer.type = buffer_type;
    buffer.index = index;
    try ioctl(fd, IOC.querybuf, &buffer);
    return buffer;
}

pub fn enqueueBufferRaw(fd: Fd, buffer: *v4l2.Buffer) !void {
    try ioctl(fd, IOC.qbuf, buffer);
}

pub fn enqueueBuffer(fd: Fd, buffer_type: v4l2.BufType, memory: v4l2.Memory, index: u32, size: u32) !v4l2.Buffer {
    var buffer: v4l2.Buffer = undefined;
    buffer.type = buffer_type;
    buffer.memory = memory;
    buffer.index = index;
    buffer.bytesused = size;
    buffer.field = v4l2.Field.none;
    const ts = std.time.microTimestamp();
    buffer.timestamp.sec = @divTrunc(ts, 1_000_000);
    buffer.timestamp.usec = @rem(ts, 1_000_000);
    try enqueueBufferRaw(fd, &buffer);
    return buffer;
}

pub fn dequeueBuffer(fd: Fd, buffer_type: v4l2.BufType, memory: v4l2.Memory) !v4l2.Buffer {
    var buffer: v4l2.Buffer = undefined;
    buffer.index = 0;
    buffer.type = buffer_type;
    buffer.memory = memory;
    try ioctl(fd, IOC.dqbuf, &buffer);
    return buffer;
}

pub fn dequeueEvent(fd: Fd) !v4l2.Event {
    var event: v4l2.Event = undefined;
    try ioctl(fd, IOC.dqevent, &event);
    return event;
}

pub fn mmapBuffer(fd: Fd, buffer: *v4l2.Buffer) ![]u8 {
    std.log.debug("mmap fd={} length={} offset={}", .{ fd, buffer.length, buffer.m.offset });
    return std.posix.mmap(null, buffer.length, std.posix.PROT.READ | std.posix.PROT.WRITE, .{ .TYPE = .SHARED }, fd, buffer.m.offset);
}

pub fn streamOn(fd: Fd, buffer_type: v4l2.BufType) !void {
    try ioctl(fd, IOC.streamon, @constCast(&buffer_type));
}

pub fn streamOff(fd: Fd, buffer_type: v4l2.BufType) !void {
    try ioctl(fd, IOC.streamoff, @constCast(&buffer_type));
}

pub const PathIterator = struct {
    dir: std.fs.Dir,
    iterator: std.fs.Dir.Iterator,

    pub fn init() !PathIterator {
        const dir = try std.fs.openDirAbsolute("/dev", .{ .iterate = true });
        return PathIterator{
            .dir = dir,
            .iterator = dir.iterate(),
        };
    }

    pub fn deinit(self: *PathIterator) void {
        self.dir.close();
    }

    /// Returns the next V4L2 device path or null if no more devices are found.
    /// The caller is responsible for freeing the returned path.
    pub fn next(self: *PathIterator, allocator: std.mem.Allocator) !?[]u8 {
        while (try self.iterator.next()) |entry| {
            // Check for entries starting with "video" followed by digits
            if (!std.mem.startsWith(u8, entry.name, "video")) {
                continue;
            }
            for (entry.name["video".len..]) |c| {
                if (!std.ascii.isDigit(c)) {
                    continue;
                }
            }
            return try std.fs.path.join(allocator, &[_][]const u8{ "/dev", entry.name });
        }
        return null;
    }
};
