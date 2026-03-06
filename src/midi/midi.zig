const std = @import("std");
const linuz = @import("../linuz.zig");
const common = @import("../func.zig");

pub const Sequencer = @import("./Sequencer.zig");

const Fd = linuz.Fd;
const ioctl = common.ioctl;

pub const csequencer = @cImport({
    @cInclude("asm-generic/ioctl.h");
    @cInclude("sound/asequencer.h");
});

pub const ClientType = enum(c_int) {
    none = csequencer.NO_CLIENT,
    user = csequencer.USER_CLIENT,
    kernel = csequencer.KERNEL_CLIENT,
};

pub const Filter = packed struct(c_uint) {
    broadcast: bool = false,
    multicast: bool = false,
    bounce: bool = false,
    use_event: bool = false,
    reserved: u28 = 0,

    pub fn format(self: Filter, writer: anytype) !void {
        try common.format_bits(self, writer);
    }
};

pub const ClientInfo = extern struct {
    client: c_int = 0,
    type: ClientType = .none,
    name: [64]u8 = std.mem.zeroes([64]u8),
    filter: Filter = .{},
    multicast_filter: [8]u8 = std.mem.zeroes([8]u8),
    event_filter: [32]u8 = std.mem.zeroes([32]u8),
    num_ports: c_int = 0,
    event_lost: c_int = 0,
    card: c_int = 0,
    pid: c_int = 0,
    midi_version: c_uint = 0,
    group_filter: c_uint = 0,
    reserved: [48]u8 = std.mem.zeroes([48]u8),

    pub fn format(self: ClientInfo, writer: anytype) !void {
        try common.format_struct(self, writer);
    }
};

pub const Address = extern struct {
    client: u8 = 0,
    port: u8 = 0,

    pub fn format(self: Address, writer: anytype) !void {
        try common.format_struct(self, writer);
    }
};

pub const PortCapability = packed struct(c_uint) {
    read: bool = false,
    write: bool = false,
    sync_read: bool = false,
    sync_write: bool = false,
    duplex: bool = false,
    subs_read: bool = false,
    subs_write: bool = false,
    no_export: bool = false,
    reserved: u24 = 0,

    pub fn format(self: PortCapability, writer: anytype) !void {
        try common.format_bits(self, writer);
    }
};

pub const PortType = packed struct(c_uint) {
    specific: bool = false,
    generic: bool = false,
    gm: bool = false,
    gs: bool = false,
    xg: bool = false,
    mt32: bool = false,
    gm2: bool = false,
    ump: bool = false,
    synth: bool = false,
    direct_sample: bool = false,
    sample: bool = false,
    hardware: bool = false,
    software: bool = false,
    synthesizer: bool = false,
    port: bool = false,
    application: bool = false,
    reserved: u16 = 0,

    pub fn format(self: PortType, writer: anytype) !void {
        try common.format_bits(self, writer);
    }
};

pub const PortDirection = enum(u8) {
    unknown = csequencer.SNDRV_SEQ_PORT_DIR_UNKNOWN,
    input = csequencer.SNDRV_SEQ_PORT_DIR_INPUT,
    output = csequencer.SNDRV_SEQ_PORT_DIR_OUTPUT,
    bidirection = csequencer.SNDRV_SEQ_PORT_DIR_BIDIRECTION,
};

pub const PortInfo = extern struct {
    addr: Address = .{ .client = 0, .port = 0 },
    name: [64]u8 = std.mem.zeroes([64]u8),
    capability: PortCapability = .{},
    type: PortType = .{},
    midi_channels: c_int = 0,
    midi_voices: c_int = 0,
    synth_voices: c_int = 0,
    read_use: c_int = 0,
    write_use: c_int = 0,
    kernel: ?*anyopaque = std.mem.zeroes(?*anyopaque),
    flags: c_uint = 0,
    time_queue: u8 = 0,
    direction: PortDirection = .unknown,
    ump_group: u8 = 0,
    reserved: [57]u8 = std.mem.zeroes([57]u8),

    pub fn format(self: PortInfo, writer: anytype) !void {
        try common.format_struct(self, writer);
    }
};

pub const IOC = enum(u32) {
    CLIENT_ID = csequencer.SNDRV_SEQ_IOCTL_CLIENT_ID,
    GET_CLIENT_INFO = csequencer.SNDRV_SEQ_IOCTL_GET_CLIENT_INFO,
    SET_CLIENT_INFO = csequencer.SNDRV_SEQ_IOCTL_SET_CLIENT_INFO,
    QUERY_NEXT_CLIENT = csequencer.SNDRV_SEQ_IOCTL_QUERY_NEXT_CLIENT,
    QUERY_NEXT_PORT = csequencer.SNDRV_SEQ_IOCTL_QUERY_NEXT_PORT,
};

pub fn read_client_id(fd: Fd) !c_int {
    var id: c_int = undefined;
    try ioctl(fd, IOC.CLIENT_ID, &id);
    return id;
}

pub fn read_client_info(fd: Fd, client_id: c_int) !ClientInfo {
    var client_info = ClientInfo{ .client = client_id };
    try ioctl(fd, IOC.GET_CLIENT_INFO, &client_info);
    return client_info;
}

pub fn write_client_info(fd: Fd, client_info: *ClientInfo) !void {
    try ioctl(fd, IOC.SET_CLIENT_INFO, client_info);
}

pub fn next_client_info(fd: Fd, client_id: c_int) !?ClientInfo {
    var client = ClientInfo{ .client = client_id };
    ioctl(fd, IOC.QUERY_NEXT_CLIENT, &client) catch |err| {
        return if (err == error.NoEntry) null else err;
    };
    return client;
}

pub const ClientIterator = struct {
    fd: Fd,
    next_id: c_int = -1,

    pub fn next(self: *ClientIterator) !?ClientInfo {
        const result = try next_client_info(self.fd, self.next_id);
        if (result) |info| {
            self.next_id = info.client;
        }
        return result;
    }
};

pub fn next_port_info(fd: Fd, client_id: u8, port_id: u8) !?PortInfo {
    var port = PortInfo{ .addr = .{ .client = client_id, .port = port_id } };
    ioctl(fd, IOC.QUERY_NEXT_PORT, &port) catch |err| {
        return if (err == error.NoEntry) null else err;
    };
    return port;
}

pub const PortIterator = struct {
    fd: Fd,
    client_id: u8,
    next_id: u8 = 255,

    pub fn next(self: *PortIterator) !?PortInfo {
        const result = try next_port_info(self.fd, self.client_id, self.next_id);
        if (result) |info| {
            self.next_id = info.addr.port;
        }
        return result;
    }
};
