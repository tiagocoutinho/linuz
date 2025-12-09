const std = @import("std");
const v4l2 = @import("./root.zig");

const Device = v4l2.Device;
const BufType = v4l2.BufType;
const PixelFmt = v4l2.PixelFmt;
const Format = v4l2.Format;
const Memory = v4l2.Memory;
const Stream = v4l2.Stream;
const BufferManager = v4l2.BufferManager;
const video_capture = BufType.video_capture;
const VideoCapture = @This();

device: Device,
memory: Memory,
nb_buffers: u8,

pub fn init(device: Device, memory: Memory, nb_buffers: u8) VideoCapture {
    return VideoCapture{
        .device = device,
        .memory = memory,
        .nb_buffers = nb_buffers,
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

pub fn getFormats(self: VideoCapture, results: *std.ArrayList(v4l2.Fmtdesc)) !void {
    return self.device.getFormats(video_capture, results);
}

pub fn getFrameSizes(self: VideoCapture, pixel_format: v4l2.PixelFmt, results: *std.ArrayList(v4l2.Frmsizeenum)) !void {
    return self.device.getFrameSizes(pixel_format, results);
}

pub fn getFrameIntervals(self: VideoCapture, pixel_format: v4l2.PixelFmt, width: u32, height: u32, results: *std.ArrayList(v4l2.Frmivalenum)) !void {
    return self.device.getFrameIntervals(pixel_format, width, height, results);
}

pub fn streamOn(self: VideoCapture) !void {
    try self.device.streamOn(BufType.video_capture);
}

pub fn streamOff(self: VideoCapture) !void {
    try self.device.streamOff(BufType.video_capture);
}

pub fn stream(self: VideoCapture) !Stream {
    return Stream.init(self);
}

pub fn buffer(self: VideoCapture) !BufferManager {
    return BufferManager.init(self.device, BufType.video_capture, self.memory, self.nb_buffers);
}
