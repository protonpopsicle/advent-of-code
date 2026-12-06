const std = @import("std");
const expect = std.testing.expect;

const waypoints = "roygbv";
const waypoints_ordered = "oygbvr";

fn match(cursor: usize, target: u8, astring: []const u8) usize {
    var i: usize = cursor + 1;

    while (true) : (i += 1) {
        const c = astring[i % astring.len];
        if (c == target) {
            return i;
        }
    }
}

fn customLessThan(_: void, lhs: u8, rhs: u8) bool {
    const lhs_i = std.mem.findScalar(u8, waypoints_ordered, lhs) orelse return false;
    const rhs_i = std.mem.findScalar(u8, waypoints_ordered, rhs) orelse return false;
    return lhs_i > rhs_i;
}

pub fn main(init: std.process.Init) !void {
    var file_buf: [64 * 1024]u8 = undefined;
    const content = try std.Io.Dir.cwd().readFile(init.io, "input.txt", &file_buf);

    var chars_buf: [10 * 1000]u8 = undefined;
    var count: usize = 0;

    for (content) |c| {
        if (c == '\n' or c == '\r' or c == ' ') continue;

        chars_buf[count] = c;
        count += 1;
    }

    const chars: []u8 = chars_buf[0..count];
    std.mem.sort(u8, chars, {}, customLessThan);

    var cursor: usize = 0;
    var next_cursor: usize = 0;
    var dist: usize = 0;

    for (chars) |target| {
        next_cursor = match(cursor, target, waypoints);
        dist += next_cursor - cursor;
        cursor = next_cursor;
    }

    std.debug.print("total: {d}\n", .{dist});
}
