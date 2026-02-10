const std = @import("std");
const v4l2 = @import("./v4l2.zig");
const ioctllib = @import("./ioctl.zig");

const Allocator = std.mem.Allocator;

const Device = v4l2.Device;
const BufType = v4l2.BufType;
const PixelFmt = v4l2.PixelFmt;
const Format = v4l2.Format;
const Memory = v4l2.Memory;
const Stream = v4l2.Stream;
const BufferManager = v4l2.BufferManager;
const video_capture = BufType.video_capture;
const Iterator = ioctllib.Iterator;

const VideoCapture = @This();

device: Device,

pub fn init(device: Device) VideoCapture {
    return VideoCapture{
        .device = device,
    };
}

pub fn getFormat(self: VideoCapture) !Format {
    return self.device.getFormat(video_capture);
}

pub fn setFormat(self: VideoCapture, width: u32, height: u32, pixel_format: PixelFmt) !Format {
    return self.device.setFormat(video_capture, width, height, pixel_format);
}

pub fn getTimePerFame(self: VideoCapture) !v4l2.Fract {
    return self.device.getTimePerFame(video_capture);
}

pub fn getFPS(self: VideoCapture) !f64 {
    return self.device.getFPS(video_capture);
}

pub fn setTimePerFrame(self: VideoCapture, fraction: v4l2.Fract) !void {
    return self.device.setTimePerFrame(video_capture, fraction);
}

pub fn setFPS(self: VideoCapture, fps: u32) !void {
    return self.device.setFPS(video_capture, fps);
}

pub fn iterFormats(self: VideoCapture) Iterator(v4l2.Fmtdesc) {
    return self.device.iterFormats(video_capture);
}

pub fn iterFrameSizes(self: VideoCapture, pixel_format: v4l2.PixelFmt) Iterator(v4l2.Frmsizeenum) {
    return self.device.iterFrameSizes(pixel_format);
}

pub fn iterFrameIntervals(self: VideoCapture, pixel_format: v4l2.PixelFmt, width: u32, height: u32) Iterator(v4l2.Frmivalenum) {
    return self.device.iterFrameIntervals(pixel_format, width, height);
}

pub fn streamOn(self: VideoCapture) !void {
    try self.device.streamOn(BufType.video_capture);
}

pub fn streamOff(self: VideoCapture) !void {
    try self.device.streamOff(BufType.video_capture);
}

pub const AcquisitionOptions = struct {
    memory: Memory = Memory.mmap,
    nb_buffers: u8 = 2,
};

pub fn arm(self: VideoCapture, allocator: Allocator, options: AcquisitionOptions) !Stream {
    const buffer = try BufferManager.init(allocator, self.device, BufType.video_capture, options.memory, options.nb_buffers);
    return Stream.init(self, buffer);
}
