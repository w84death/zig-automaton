const std = @import("std");

const LINE_LENGTH = 80;
const SPEED_PENALITY = 33;

const Pair = struct {
    left: u8,
    right: u8,
};

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    defer _ = gpa.deinit();

    // Rules: (left, right) -> new char
    var rules = std.AutoHashMap(Pair, u8).init(allocator);
    defer rules.deinit();

    try rules.put(.{ .left = ' ', .right = ' ' }, ' ');
    try rules.put(.{ .left = ' ', .right = '|' }, '+');
    try rules.put(.{ .left = '|', .right = ' ' }, '+');
    try rules.put(.{ .left = '|', .right = '|' }, '_');
    try rules.put(.{ .left = '_', .right = ' ' }, ' ');
    try rules.put(.{ .left = ' ', .right = '_' }, ' ');
    try rules.put(.{ .left = '_', .right = '_' }, ' ');
    try rules.put(.{ .left = '_', .right = '|' }, '+');
    try rules.put(.{ .left = '|', .right = '_' }, '+');
    try rules.put(.{ .left = ' ', .right = '+' }, '|');
    try rules.put(.{ .left = '+', .right = ' ' }, '|');
    try rules.put(.{ .left = '+', .right = '+' }, '_');
    try rules.put(.{ .left = '_', .right = '+' }, ' ');
    try rules.put(.{ .left = '+', .right = '_' }, ' ');

    const seed: f64 = @floatFromInt(std.time.timestamp());
    var line = try allocator.alloc(u8, LINE_LENGTH);
    for (0..LINE_LENGTH) |i| {
        const st: f32 = @floatFromInt(i);
        const val = std.math.sin(st * seed * 10);
        line[i] = if (val < -0.5) '|' else if (val > 0.5) '+' else ' ';
    }
    while (true) {
        std.debug.print("{s}\n", .{line});
        std.Thread.sleep(SPEED_PENALITY * std.time.ns_per_ms);

        var new_line = try allocator.alloc(u8, line.len);
        for (0..line.len) |i| {
            const left = if (i == 0) line[line.len - 1] else line[i - 1];
            const right = if (i == line.len - 1) line[0] else line[i + 1];
            const key = Pair{ .left = left, .right = right };
            new_line[i] = rules.get(key) orelse ' ';
        }
        allocator.free(line);
        line = new_line;
    }
}
