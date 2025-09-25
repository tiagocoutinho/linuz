const std = @import("std");
const v4l2 = @import("./root.zig");

const Device = v4l2.Device;
const BufType = v4l2.BufType;
const PixFormat = v4l2.PixFormat;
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

pub fn setFormat(self: VideoCapture, width: u32, height: u32, pixel_format: PixFormat) !Format {
    return self.device.setFormat(video_capture, width, height, pixel_format);
}

pub fn getFormats(self: VideoCapture, results: *std.ArrayList(v4l2.Fmtdesc)) !void {
    return self.device.getFormats(video_capture, results);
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
