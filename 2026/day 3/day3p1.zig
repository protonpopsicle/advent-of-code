const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var file_buf: [64 * 1024]u8 = undefined;
    const content = try std.Io.Dir.cwd().readFile(init.io, "input.txt", &file_buf);

    var rows_buf: [1000][]const u8 = undefined;
    var height: usize = 0;

    var lines = std.mem.splitScalar(u8, content, '\n');
    while (lines.next()) |raw_line| {
        const row = std.mem.trimEnd(u8, raw_line, "\r");
        if (row.len == 0) continue;

        if (height == rows_buf.len) return error.TooManyRows;
        rows_buf[height] = row;
        height += 1;
    }

    const grid = rows_buf[0..height];
    if (grid.len == 0) return error.EmptyGrid;
    var found_count: usize = 0;

    for (grid, 0..) |row, y| {
        for (row, 0..) |cell, x| {
            // grid[y][x] is the same character as cell.
            if (cell == '.') continue;
            // std.debug.print("checking cell: {c} {},{}\n", .{ cell, x, y });
            // we are checking this # as a top left corner
            const count: usize = row.len - x;

            for (1..count) |i| {
                const x2: usize = x + i;
                const y2: usize = y + i;
                if (y2 >= grid.len) break;
                const peek: u8 = grid[y][x2];
                if (peek == '.') continue;
                // std.debug.print("checking neighbour: {c} {},{}\n", .{ peek, x2, y });
                // std.debug.print("possible square: {},{}-{},{}\n", .{ x, y, x2, y2 });
                if (grid[y2][x] == '.') continue;
                if (grid[y2][x2] == '.') continue;
                found_count += 1;
            }
        }
    }
    std.debug.print("found: {}\n", .{found_count});
}
