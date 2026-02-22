const std = @import("std");

const Allocator = std.mem.Allocator;

pub fn Table(T: type) type {

    const Map = std.StringHashMap(T);

    return struct {
        allocator: Allocator,
        names: std.ArrayList([]const u8),
        map: Map,

        const Self = @This();

        pub fn init(allocator: Allocator) Self {
            return .{
                .allocator = allocator,
                .names = .empty,
                .map = Map.init(allocator),
            };
        }

        pub fn clear(self: *Self) void {
            for (self.names.items) |item| {
                self.allocator.free(item);
            }
            self.map.clearRetainingCapacity();
            self.names.clearRetainingCapacity();
        }

        pub fn put(self: *Self, key: []const u8, value: T) !void {
            const copy = try self.allocator.dupe(u8, key);
            errdefer self.allocator.free(copy);
            try self.names.append(self.allocator, copy);
            try self.map.put(copy, value);
        }

        pub fn get(self: *Self, key: []const u8) ?T {
            if (self.map.getEntry(key)) |entry| {
                return entry.value_ptr.*;
            }
            return null;
        }

        pub fn deinit(self: *Self) void {
            self.clear();
            self.map.deinit();
            self.names.deinit(self.allocator);
        }
    };
}
