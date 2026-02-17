const std = @import("std");
const v4l2 = @import("./v4l2.zig");
const ioctllib = @import("./ioctl.zig");

const Device = v4l2.Device;
const BufType = v4l2.BufType;
const PixelFmt = v4l2.PixelFmt;
const Format = v4l2.Format;
const Memory = v4l2.Memory;
const Buffer = v4l2.Buffer;
const Frame = v4l2.Frame;
const Iterator = ioctllib.Iterator;

const Self = @This();

device: Device,

/// Create a capture for a device
pub fn init(device: Device) Self {
    return Self{
        .device = device,
    };
}

/// Get current video capture format
pub fn getFormat(self: Self) !Format {
    return self.device.getFormat(.video_capture);
}

/// Adjust the current video capture format
pub fn setFormat(self: Self, width: u32, height: u32, pixel_format: PixelFmt) !void {
    return self.device.setFormat(.video_capture, width, height, pixel_format);
}

/// Get the current frame period
pub fn getTimePerFame(self: Self) !v4l2.Fract {
    return self.device.getTimePerFame(.video_capture);
}

/// Get the current frames per second
pub fn getFPS(self: Self) !f64 {
    return self.device.getFPS(.video_capture);
}

/// Set frame period
pub fn setTimePerFrame(self: Self, fraction: v4l2.Fract) !void {
    return self.device.setTimePerFrame(.video_capture, fraction);
}

/// Set frames per second on the video capture
pub fn setFPS(self: Self, fps: u32) !void {
    return self.device.setFPS(.video_capture, fps);
}

/// List supported formats via iterator
pub fn iterFormats(self: Self) Iterator(v4l2.Fmtdesc) {
    return self.device.iterFormats(.video_capture);
}

/// List supported frames sizes via iterator
pub fn iterFrameSizes(self: Self, pixel_format: v4l2.PixelFmt) Iterator(v4l2.Frmsizeenum) {
    return self.device.iterFrameSizes(pixel_format);
}

/// List supported frames intervals via iterator
pub fn iterFrameIntervals(self: Self, pixel_format: v4l2.PixelFmt, width: u32, height: u32) Iterator(v4l2.Frmivalenum) {
    return self.device.iterFrameIntervals(pixel_format, width, height);
}

/// Activate video capture
pub fn streamOn(self: Self) !void {
    try self.device.streamOn(BufType.video_capture);
}

/// Deactivate video capture
pub fn streamOff(self: Self) !void {
    try self.device.streamOff(BufType.video_capture);
}

/// Initiate
pub fn requestBuffers(self: Self, memory: v4l2.Memory, count: u32) !v4l2.Requestbuffers {
    return self.device.requestBuffers(.video_capture, memory, count);
}

pub fn queryBuffer(self: Self, index: u32) !v4l2.Buffer {
    return self.device.queryBuffer(.video_capture, index);
}

pub fn enqueueBufferRaw(self: Self, buffer: *v4l2.Buffer) !void {
    return self.device.enqueueBufferRaw(buffer);
}

pub fn dequeueBuffer(self: Self, memory: v4l2.Memory) !v4l2.Buffer {
    return self.device.dequeueBuffer(.video_capture, memory);
}

pub fn mmapBuffer(self: Self, buffer: *v4l2.Buffer) ![]u8 {
    return self.device.mmapBuffer(buffer);
}

pub fn munmap(self: Self, data: []u8) void {
    return self.device.munmap(data);
}

fn Stream(comptime nb_buffers: u32) type {
    return struct {
        capture: Self,
        format: Format,
        buffers: [nb_buffers]Buffer = undefined,
        memories: [nb_buffers][]u8 = undefined,

        const CaptureStream = @This();

        fn init(capture: Self) !CaptureStream {
            var result: CaptureStream = .{ .capture = capture, .format = try capture.getFormat() };
            _ = try capture.requestBuffers(.mmap, nb_buffers);
            
            for (0..nb_buffers) |index| {
                result.buffers[index] = try capture.queryBuffer(@intCast(index));
                const buff = &result.buffers[index];
                result.memories[index] = try capture.mmapBuffer(buff);
                try capture.enqueueBufferRaw(buff);
            }

            return result;
        }

        pub fn deinit(s: CaptureStream) void {
            s.capture.streamOff() catch {
                std.log.warn("Failed to turn off stream", .{});
            };
            for (s.memories) |memory| {
                s.capture.munmap(memory);
            }
            _ = s.capture.requestBuffers(.mmap, 0) catch {
                std.log.warn("Failed to free buffers", .{});
            };
        }

        pub fn start(s: CaptureStream) !void {
            return s.capture.streamOn();
        }

        pub fn stop(s: CaptureStream) !void {
            return s.capture.streamOff();
        }

        pub fn dequeFrame(s: CaptureStream) !Frame {
            const buffer = try s.capture.dequeueBuffer(.mmap);
            const data = s.memories[buffer.index][0..buffer.bytesused];

            return .{ .buffer = buffer, .data = data, .fmt = s.format };
        }

        pub fn enqueueFrame(s: CaptureStream, frame: *Frame) !void {
            _ = try s.capture.enqueueBufferRaw(&frame.buffer);
        }
    };
}

/// Arm the device with N mmap buffers ready for video capture.
pub fn arm(self: Self, comptime nb_buffers: u32) !Stream(nb_buffers) {
    return Stream(nb_buffers).init(self);
}


fn UserStream(comptime nb_buffers: u32) type {
    return struct {
        capture: Self,
        format: Format,
        buffers: [nb_buffers]Buffer = undefined,
        memories: [nb_buffers][]u8 = undefined,

        const CaptureStream = @This();

        fn init(allocator: std.mem.Allocator, capture: Self) !CaptureStream {
            const format = try capture.getFormat();
            var result: CaptureStream = .{ .capture = capture, .format = format };
            _ = try capture.requestBuffers(.userptr, nb_buffers);
            const size = format.fmt.pix.sizeimage;
            for (0..nb_buffers) |index| {
                result.buffers[index] = try capture.queryBuffer(@intCast(index));
                var buff = &result.buffers[index];
                const mem = try allocator.alloc(u8, size);
                buff.m.userptr = @intFromPtr(mem.ptr);
                buff.length = @intCast( mem.len);
                result.memories[index] = mem;
                try capture.enqueueBufferRaw(buff);
            }

            return result;
        }

        pub fn deinit(s: CaptureStream, allocator: std.mem.Allocator) void {
            s.capture.streamOff() catch {
                std.log.warn("Failed to turn off stream", .{});
            };
            for (s.memories) |memory| {
                allocator.free(memory);
            }
            _ = s.capture.requestBuffers(.mmap, 0) catch {
                std.log.warn("Failed to free buffers", .{});
            };
        }

        pub fn start(s: CaptureStream) !void {
            return s.capture.streamOn();
        }

        pub fn stop(s: CaptureStream) !void {
            return s.capture.streamOff();
        }

        pub fn dequeFrame(s: CaptureStream) !Frame {
            const buffer = try s.capture.dequeueBuffer(.mmap);
            const data = s.memories[buffer.index][0..buffer.bytesused];

            return .{ .buffer = buffer, .data = data, .fmt = s.format };
        }

        pub fn enqueueFrame(s: CaptureStream, frame: *Frame) !void {
            _ = try s.capture.enqueueBufferRaw(&frame.buffer);
        }
    };
}


pub fn armUser(self: Self, allocator: std.mem.Allocator, comptime nb_buffers: u32) !UserStream(nb_buffers) {
    return UserStream(nb_buffers).init(allocator, self);
}