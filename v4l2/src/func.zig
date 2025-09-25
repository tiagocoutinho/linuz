const std = @import("std");
const v4l2 = @import("./root.zig");
const ioctllib = @import("./ioctl.zig");

const Fd = std.posix.fd_t;
const linux = std.os.linux;
const PREFIX = "/dev/video";
const IOC = v4l2.IOC;
const ioctl = ioctllib.ioctl;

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
