//! This is the central access point for this library
//! Typical uses are initialization per path:
//!
//! ```zig
//! const dev = try Device.init("/dev/video1");
//! defer dev.deinit();
//! ```
//!
//! or per index:
//!
//! ```zig
//! const dev = try Device.fromId(1)
//! defer dev.deinit();
//! ```

const std = @import("std");
const v4l2 = @import("./v4l2.zig");
const func = @import("./func.zig");
const ioctllib = @import("./ioctl.zig");

const Iterator = ioctllib.Iterator;
const ControlIterator = func.ControlIterator;

const Device = @This();

/// Reference to the underling open file descriptor
fd: v4l2.Fd,

/// Device index (calculated from the open path)
index: u8,

fn indexToPath(number: u8, buf: []u8) ![]u8 {
    return try std.fmt.bufPrint(buf, "/dev/video{}", .{number});
}

fn ioctl(self: Device, request: v4l2.IOC, arg: *anyopaque) !usize {
    return func.ioctl(self.fd, request, arg);
}

/// Initialize device from path (ex: /dev/video0)
pub fn init(path: []const u8) !Device {
    return Device{
        .fd = try func.open(path),
        .index = try func.getIndex(path),
    };
}

/// Initialize device from device number (ex: select 0 for /dev/video0, 1 for /dev/video1 and so on)
pub fn fromId(number: u8) !Device {
    var buf: [32]u8 = undefined;
    const path = try indexToPath(number, &buf);
    return init(path);
}

/// Release all associated resources with the device.
pub fn deinit(self: Device) void {
    func.close(self.fd);
}

/// Fill the given buffer device path (ex: /dev/video0). Returns a slice with valid text
pub fn getPath(self: Device, buf: []u8) ![]const u8 {
    return indexToPath(self.index, buf);
}

/// Returns the device capabilities
pub fn queryCapability(self: Device) !v4l2.Capability {
    return func.queryCapability(self.fd);
}

/// Returns the active Format for the given buffer type
pub fn getFormat(self: Device, buffer_type: v4l2.BufType) !v4l2.Format {
    return func.getFormat(self.fd, buffer_type);
}

/// Sets the active Format for the given buffer type
pub fn setFormat(self: Device, buffer_type: v4l2.BufType, width: u32, height: u32, pixel_format: v4l2.PixelFmt) !void {
    return func.setFormat(self.fd, buffer_type, width, height, pixel_format);
}

/// Returns the current time per frame (period) for the given buffer type
pub fn getTimePerFame(self: Device, buffer_type: v4l2.BufType) !v4l2.Fract {
    return func.getTimePerFame(self.fd, buffer_type);
}

/// Returns the frames per second for the given buffer type
pub fn getFPS(self: Device, buffer_type: v4l2.BufType) !f64 {
    return func.getFPS(self.fd, buffer_type);
}

/// Sets the time per frame for the given buffer type
pub fn setTimePerFrame(self: Device, buffer_type: v4l2.BufType, fraction: v4l2.Fract) !void {
    return func.setTimePerFrame(self.fd, buffer_type, fraction);
}

/// Sets the frames per second for the given buffer type
pub fn setFPS(self: Device, buffer_type: v4l2.BufType, fps: u32) !void {
    return func.setFPS(self.fd, buffer_type, fps);
}

/// Iterate over the supported formats for the given buffer type on the active input
pub fn iterFormats(self: Device, buffer_type: v4l2.BufType) Iterator(v4l2.Fmtdesc) {
    return func.iterFormats(self.fd, buffer_type);
}

/// Iterate over the supported frame sizes for the given buffer type on the active input
pub fn iterFrameSizes(self: Device, pixel_format: v4l2.PixelFmt) Iterator(v4l2.Frmsizeenum) {
    return func.iterFrameSizes(self.fd, pixel_format);
}

/// Iterate over the supported intervals for the given buffer type on the active input
pub fn iterFrameIntervals(self: Device, pixel_format: v4l2.PixelFmt, width: u32, height: u32) Iterator(v4l2.Frmivalenum) {
    return func.iterFrameIntervals(self.fd, pixel_format, width, height);
}

/// Reserve the given amount of buffers of the given type and memory
pub fn requestBuffers(self: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory, count: u32) !v4l2.Requestbuffers {
    return func.requestBuffers(self.fd, buffer_type, memory, count);
}

/// Ask for buffer information
pub fn queryBuffer(self: Device, buffer_type: v4l2.BufType, index: u32) !v4l2.Buffer {
    return func.queryBuffer(self.fd, buffer_type, index);
}

/// Gives back the buffer to the kernel
pub fn enqueueBufferRaw(self: Device, buffer: *v4l2.Buffer) !void {
    return func.enqueueBufferRaw(self.fd, buffer);
}

/// Gives back the buffer to the kernel
pub fn enqueueBuffer(self: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory, index: u32, size: u32) !v4l2.Buffer {
    return func.enqueueBuffer(self.fd, buffer_type, memory, index, size);
}

/// Asks for the next ready buffer potentially blocking if needed
pub fn dequeueBuffer(self: Device, buffer_type: v4l2.BufType, memory: v4l2.Memory) !v4l2.Buffer {
    return try func.dequeueBuffer(self.fd, buffer_type, memory);
}

/// Returns the memory for the given memory map buffer
pub fn mmapBuffer(self: Device, buffer: *v4l2.Buffer) ![]u8 {
    return func.mmapBuffer(self.fd, buffer);
}

/// Unmap the given data
pub fn munmap(_: Device, data: []u8) void {
    return func.munmap(data);
}

/// Start stream
pub fn streamOn(self: Device, buffer_type: v4l2.BufType) !void {
    try func.streamOn(self.fd, buffer_type);
}

/// Stop stream
pub fn streamOff(self: Device, buffer_type: v4l2.BufType) !void {
    try func.streamOff(self.fd, buffer_type);
}

/// Get the active input index
pub fn getInput(self: Device) !u32 {
    return func.getInput(self.fd);
}

/// Get the active input information
pub fn getInputInfo(self: Device, index: u32) !v4l2.Input {
    return func.getInputInfo(self.fd, index);
}

/// Set the active input
pub fn setInput(self: Device, index: u32) !void {
    return func.setInput(self.fd, index);
}

/// Iterator over the supported buffers
pub fn iterInputs(self: Device) Iterator(v4l2.Input) {
    return func.iterInputs(self.fd);
}

/// Iterator over the supported controls
pub fn iterControls(self: Device) ControlIterator {
    return func.iterControls(self.fd);
}

/// Iterator over the menu for the given control
pub fn iterMenu(self: Device, ctrl_id: u32) Iterator(v4l2.QueryMenu) {
    return func.iterMenu(self.fd, ctrl_id);
}

/// Set the control value for the given ID
pub fn setControlValue(self: Device, ctrl_id: u32, value: i32) !void {
    return func.setControlValue(self.fd, ctrl_id, value);
}

/// Get control value for the given ID
pub fn getControlValue(self: Device, ctrl_id: u32) !i32 {
    return func.getControlValue(self.fd, ctrl_id);
}
