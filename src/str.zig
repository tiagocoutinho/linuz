const std = @import("std");

pub fn join(allocator: std.mem.Allocator, strings: []const []const u8, delimiter: []const u8) ![]u8 {
    if (strings.len == 0) return try allocator.dupe(u8, "");

    // Calculate total length: sum of string lengths + delimiters
    var total_len: usize = 0;
    for (strings) |s| {
        total_len += s.len;
    }
    total_len += delimiter.len * (strings.len - 1);

    // Allocate memory for the result
    var result = try allocator.alloc(u8, total_len);
    var offset: usize = 0;

    // Copy strings and delimiters
    for (strings, 0..) |s, i| {
        @memcpy(result[offset .. offset + s.len], s);
        offset += s.len;
        if (i < strings.len - 1) {
            @memcpy(result[offset .. offset + delimiter.len], delimiter);
            offset += delimiter.len;
        }
    }

    return result;
}
