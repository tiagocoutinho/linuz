const std = @import("std");
const v4l2 = @import("./v4l2.zig");
const func = @import("./func.zig");
const StrTable = @import("../StrTable.zig");

const Allocator = std.mem.Allocator;
const Device = v4l2.Device;
const QueryExtCtrl = v4l2.QueryExtCtrl;
const ControlsTable = StrTable.Table(QueryExtCtrl);
const Self = @This();

device: Device,
table: ControlsTable,

/// Initialize Controls for the given device
pub fn init(allocator: Allocator, device: Device) !Self {
    var table = ControlsTable.init(allocator);
    var it = device.iterControls();
    while (try it.next()) |control| {
        const meaningful = std.mem.span(@as([*:0]const u8, &control.name));
        const copy = try allocator.dupe(u8, meaningful);
        try table.put(copy, control);
    }
    return .{
        .device = device,
        .table = table,
    };
}

/// Cleanup internal fields
pub fn deinit(self: *Self) void {
    self.table.deinit();
}

/// Get control information by name
pub fn getControl(self: *Self, name: []const u8) ?QueryExtCtrl {
    return self.table.get(name);
}

/// Get current value for the given control id
pub fn getValueById(self: *Self, ctrl_id: u32) !i32 {
    return self.device.getControlValue(ctrl_id);
}

/// Get current value for the given control name
pub fn getValue(self: *Self, name: []const u8) !?i32 {
    if (self.getControl(name)) |ctrl| {
        return try self.getValueById(ctrl.id);
    }
    return null;
}

/// Set control value for the given ID
pub fn setValueById(self: *Self, ctrl_id: u32, value: i32) !void {
    return self.device.setControlValue(ctrl_id, value);
}

/// Set control value for the given control name
pub fn setValue(self: *Self, name: []const u8, value: i32) !void {
    if (self.getControl(name)) |ctrl| {
        return try self.setValueById(ctrl.id, value);
    }
    return error.NotFound;
}
