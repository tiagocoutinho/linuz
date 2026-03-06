const std = @import("std");
const linuz = @import("../linuz.zig");
const midi = linuz.midi;
const Sequencer = @This();

const DEV_PATH = "/dev";
const ALSA_PATH = DEV_PATH ++ "/snd";
const SEQUENCER_PATH = ALSA_PATH ++ "/seq";

fd: linuz.Fd,
name: []const u8,
info: midi.ClientInfo,

pub fn init(name: []const u8) !Sequencer {
    const fd = try linuz.open(SEQUENCER_PATH);
    const id = try midi.read_client_id(fd);
    var info = try midi.read_client_info(fd, id);
    @memcpy(info.name[0..name.len], name);
    @memset(info.name[name.len..info.name.len], 0);
    info.name[name.len] = 0;
    try midi.write_client_info(fd, &info);
    return .{
        .fd = fd,
        .name = name,
        .info = info,
    };
}

pub fn iterClients(self: Sequencer) midi.ClientIterator {
    return .{ .fd = self.fd };
}

pub fn iterPorts(self: Sequencer, client_id: u8) midi.PortIterator {
    return .{ .fd = self.fd, .client_id = client_id };
}
