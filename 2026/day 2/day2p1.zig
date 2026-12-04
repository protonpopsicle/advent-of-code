const std = @import("std");
const expect = std.testing.expect;

const waypoints = "roygbv";

fn match(cursor: usize, target: u8, astring: []const u8) usize {
    var i: usize = cursor + 1;

    while (true) : (i += 1) {
        const c = astring[i % astring.len];
        if (c == target) {
            return i;
        }
    }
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

    const chars: []const u8 = chars_buf[0..count];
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
