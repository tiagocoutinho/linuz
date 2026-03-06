const func = @import("./func.zig");
pub const video = @import("./video/v4l2.zig");
pub const midi = @import("./midi/midi.zig");

pub const Fd = func.Fd;
pub const open = func.open;
pub const close = func.close;
pub const Device = func.Device;