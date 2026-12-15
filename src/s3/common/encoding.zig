const std = @import("std");
const mem = std.mem;
const Writer = std.Io.Writer;

pub fn encodeQueryComponent(allocator: mem.Allocator, text: []const u8) ![]const u8 {
    return encodeURI(allocator, text, isUnreserved);
}

pub fn encodePath(allocator: mem.Allocator, text: []const u8) ![]const u8 {
    return encodeURI(allocator, text, isUnreservedOrSlash);
}

fn encodeURI(allocator: mem.Allocator, text: []const u8, comptime isValidChar: fn (u8) bool) ![]const u8 {
    var out = try Writer.Allocating.initCapacity(allocator, text.len * 3);
    defer out.deinit();

    try std.Uri.Component.percentEncode(&out.writer, text, isValidChar);
    try out.writer.flush();
    return try std.fmt.allocPrint(allocator, "{s}", .{out.written()});
}

fn isUnreserved(char: u8) bool {
    return std.ascii.isAlphanumeric(char) or
        char == '-' or char == '_' or char == '.' or char == '~';
}

fn isUnreservedOrSlash(char: u8) bool {
    return isUnreserved(char) or char == '/';
}

test "encode query component" {
    const allocator = std.testing.allocator;
    const values = [2]struct { value: []const u8, expected: []const u8 }{
        .{ .value = "bucket%/Prefix", .expected = "bucket%25%2FPrefix" },
        .{ .value = "bucket=encodedUri", .expected = "bucket%3DencodedUri" },
    };

    for (values) |uri| {
        const actual = try encodeQueryComponent(allocator, uri.value);
        defer allocator.free(actual);

        try std.testing.expectEqualSlices(u8, actual, uri.expected);
    }
}

test "encode query component with special caracters" {
    const allocator = std.testing.allocator;
    const value = "large/=:?#[uri]+%@!$,;(testing):";

    const encoded_value = try encodeQueryComponent(allocator, value);
    defer allocator.free(encoded_value);

    try std.testing.expectEqual(66, encoded_value.len);
}

test "encode large query component" {
    const allocator = std.testing.allocator;
    const value: [2048]u8 = @splat('$');

    const encoded_value = try encodeQueryComponent(allocator, &value);
    defer allocator.free(encoded_value);

    try std.testing.expectEqual(6144, encoded_value.len);
}

test "encode path" {
    const allocator = std.testing.allocator;
    const value = "large/=:?#[uri]+%@!$,;(testing):";

    const encoded_value = try encodePath(allocator, value);
    defer allocator.free(encoded_value);

    try std.testing.expectEqual(64, encoded_value.len);
}
