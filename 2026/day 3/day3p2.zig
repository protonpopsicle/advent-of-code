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
            // we are checking this # as a top left corner
            const x_count: usize = row.len - x;
            const sx: isize = @intCast(x);
            const sy: isize = @intCast(y);

            // for each row in the grid
            const y_count: usize = grid.len - y;
            for (0..y_count) |j| {
                for (1..x_count) |i| {
                    const x2: usize = x + i;
                    const y2: usize = y + j;
                    const peek: u8 = grid[y2][x2];
                    if (peek == '.') continue;
                    std.debug.print("checking neighbour: {c} {},{}\n", .{ peek, x2, y2 });
                    // std.debug.print("possible square: {},{}-{},{}\n", .{ x, y, x2, y2 });
                    const sx2: isize = @intCast(x2);
                    const sy2: isize = @intCast(y2);
                    const x_offset: isize = sx2 - sx;
                    const y_offset: isize = sy2 - sy;
                    const x3: isize = sx - y_offset;
                    if (x3 < 0 or x3 >= row.len) continue;
                    const y3: isize = sy + x_offset;
                    if (y3 >= grid.len or y3 < 0) continue;
                    const x4: isize = sx2 - y_offset;
                    if (x4 < 0 or x4 >= row.len) continue;
                    const y4: isize = sy + y_offset + x_offset;
                    if (y4 >= grid.len) continue;
                    const ux3: usize = @intCast(x3);
                    const uy3: usize = @intCast(y3);
                    const ux4: usize = @intCast(x4);
                    const uy4: usize = @intCast(y4);
                    if (grid[uy3][ux3] == '.') continue;
                    if (grid[uy4][ux4] == '.') continue;
                    found_count += 1;
                }
            }
        }
    }
    std.debug.print("found: {}\n", .{found_count});
}
