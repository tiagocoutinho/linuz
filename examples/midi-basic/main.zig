const std = @import("std");
const linuz = @import("linuz");

const Midi = linuz.midi.Sequencer;

pub fn main() !void {
    const midi = try Midi.init("Bla");
    std.debug.print("I'm {f}\n\n", .{midi.info});

    var it = midi.iterClients();
    while (try it.next()) |client| {
        std.debug.print("Client: {f}\n", .{client});
        var itPort = midi.iterPorts(@intCast(client.client));
        while (try itPort.next()) |port| {
            std.debug.print("  Port: {f}\n", .{ port });
        }
    }
}
