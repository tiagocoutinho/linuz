
const v4l2 = @import("./root.zig");

const Device = @This();

pub const InitOptions = struct {};

filename: []u8,
index: u8,
fd: i32,
options: InitOptions,

pub fn init(fd: i32, options: InitOptions) !Device {
    const self: Device() = .{
        .filename = "",
        .index = 0,
        .fd = fd,
        .options = options,
    };
    return self;
}
