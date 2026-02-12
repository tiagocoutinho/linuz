const v4l2 = @import("./v4l2.zig");
const func = @import("./func.zig");

const Device = v4l2.Device;

const Self = @This();

device: Device,

pub fn init(device: Device) Self {
    return .{
        .device = device,
    };
}

pub fn iterator(self: Self) func.ControlIterator {
    return self.device.iterControls();
}

pub fn canGetValue(ctrl: v4l2.QueryExtCtrl) bool {
    const flags = ctrl.flags;
    if (flags.DISABLED or flags.WRITE_ONLY or flags.INACTIVE or flags.HAS_PAYLOAD or ctrl.type == .ctrl_class) {
        return false;
    }
    return true;
}

pub fn canSetValue(ctrl: v4l2.QueryExtCtrl) bool {
    const flags = ctrl.flags;
    if (flags.DISABLED or flags.READ_ONLY or flags.INACTIVE or flags.HAS_PAYLOAD or ctrl.type == .ctrl_class) {
        return false;
    }
    return true;
}

pub fn setValue(self: Self, id: u32, value: i32) !void {
    try self.device.setControlValue(id, value);
}

pub fn getValue(self: Self, id: u32) !i32 {
    return self.device.getControlValue(id);
}

