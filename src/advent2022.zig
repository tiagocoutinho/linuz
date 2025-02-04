const std = @import("std");
const stdout = std.io.getStdOut().writer();

fn print(comptime format: []const u8, args: anytype) void {
    _ = stdout.print(format, args) catch {}; // Ignore errors
}

fn read_input(filename: []const u8) !std.fs.File {
    return try std.fs.cwd().openFile(filename, .{ .mode = .read_only });
}

fn day_1_puzzle_1() !u32 {
    const file = try read_input("src/input_1.txt");
    defer file.close();

    const reader = file.reader();

    var buffer: [64]u8 = undefined;

    var max: u32 = 0;
    var accum: u32 = 0;
    while (try reader.readUntilDelimiterOrEof(buffer[0..], '\n')) |line| {
        if (line.len == 0) {
            max = @max(max, accum);
            accum = 0;
        } else {
            accum += try std.fmt.parseInt(u32, line, 10);
        }
    }
    return max;
}

fn day_1_puzzle_2() !u32 {
    const file = try read_input("src/input_1.txt");
    defer file.close();

    const reader = file.reader();

    var buffer: [64]u8 = undefined;

    var max = [3]u32{ 0, 0, 0 };
    var accum: u32 = 0;
    while (try reader.readUntilDelimiterOrEof(buffer[0..], '\n')) |line| {
        if (line.len == 0) {
            if (accum > max[0]) {
                max[0] = accum;
            } else if (accum > max[1]) {
                max[1] = accum;
            } else if (accum > max[2]) {
                max[2] = accum;
            }
            accum = 0;
        } else {
            accum += try std.fmt.parseInt(u32, line, 10);
        }
    }
    return max[0] + max[1] + max[2];
}

fn day_2_puzzle_1() !u32 {
    const file = try read_input("src/input_2.txt");
    defer file.close();

    const reader = file.reader();

    var buffer: [8]u8 = undefined;
    var score: u32 = 0;
    while (try reader.readUntilDelimiterOrEof(buffer[0..], '\n')) |line| {
        const adversary: u8 = line[0] - 'A' + 1;
        const me: u8 = line[2] - 'X' + 1;
        score += me;
        if (adversary == me) { // tie
            score += 3;
        } else if ((me == 1 and adversary == 3) or (me == 3 and adversary == 2) or (me == 2 and adversary == 1)) { // win
            score += 6;
        }
    }
    return score;
}

fn day_2_puzzle_2() !u32 {
    const file = try read_input("src/input_2.txt");
    defer file.close();

    const reader = file.reader();

    var buffer: [8]u8 = undefined;
    var score: u32 = 0;
    while (try reader.readUntilDelimiterOrEof(buffer[0..], '\n')) |line| {
        const adversary: u8 = line[0] - 'A' + 1;
        const result: u8 = line[2] - 'X';
        score += switch (result) {
            0 => switch (adversary) {
                1 => 3,
                2 => 1,
                3 => 2,
                else => 0,
            },
            1 => 3 + adversary,
            2 => 6 + @as(u8, switch (adversary) {
                1 => 2,
                2 => 3,
                3 => 1,
                else => 0,
            }),
            else => 0,
        };
    }
    return score;
}

const Bag = std.bit_set.IntegerBitSet(26 * 2);

fn new_bag(items: []const u8) Bag {
    var bag = Bag.initEmpty();
    for (items) |c| {
        bag.set(if (c >= 'a') c - 'a' else c - 'A' + 26);
    }
    return bag;
}

fn day_3_puzzle_1() !usize {
    const file = try read_input("src/input_3.txt");
    defer file.close();

    const reader = file.reader();

    var buffer: [64]u8 = undefined;
    var score: usize = 0;
    while (try reader.readUntilDelimiterOrEof(buffer[0..], '\n')) |line| {
        var first_half = new_bag(line[0 .. line.len / 2]);
        const second_half = new_bag(line[line.len / 2 ..]);
        first_half.setIntersection(second_half);
        score += first_half.findFirstSet().? + 1;
    }
    return score;
}

fn day_3_puzzle_2() !usize {
    const file = try read_input("src/input_3.txt");
    defer file.close();

    const reader = file.reader();

    var buffer: [64]u8 = undefined;
    var score: usize = 0;
    var index: u8 = 0;
    var group = Bag.initFull();
    while (try reader.readUntilDelimiterOrEof(buffer[0..], '\n')) |line| {
        const bag = new_bag(line);
        group.setIntersection(bag);
        index += 1;
        if (index == 3) {
            score += group.findFirstSet().? + 1;
            group = Bag.initFull();
            index = 0;
        }
    }
    return score;
}

pub fn main() !void {
    const d1p1 = try day_1_puzzle_1();
    print("Day 1 Puzzle 1: {d}\n", .{d1p1});
    const d1p2 = try day_1_puzzle_2();
    print("Day 1 Puzzle 2: {d}\n", .{d1p2});
    const d2p1 = try day_2_puzzle_1();
    print("Day 2 Puzzle 1: {d}\n", .{d2p1});
    const d2p2 = try day_2_puzzle_2();
    print("Day 2 Puzzle 2: {d}\n", .{d2p2});
    const d3p1 = try day_3_puzzle_1();
    print("Day 3 Puzzle 1: {d}\n", .{d3p1});
    const d3p2 = try day_3_puzzle_2();
    print("Day 3 Puzzle 2: {d}\n", .{d3p2});
}
