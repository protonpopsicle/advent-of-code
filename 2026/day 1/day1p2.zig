const std = @import("std");
const expect = std.testing.expect;

const Leaderboard = struct {
    values: [3]i32 = .{ 0, 0, 0 },
    counts: [3]usize = .{ std.math.maxInt(usize), std.math.maxInt(usize), std.math.maxInt(usize) },

    fn update(self: *Leaderboard, value: i32, count: usize) void {
        if (count < self.counts[0]) {
            self.counts[2] = self.counts[1];
            self.values[2] = self.values[1];
            self.counts[1] = self.counts[0];
            self.values[1] = self.values[0];
            self.counts[0] = count;
            self.values[0] = value;
        } else if (count < self.counts[1]) {
            self.counts[2] = self.counts[1];
            self.values[2] = self.values[1];
            self.counts[1] = count;
            self.values[1] = value;
        } else if (count < self.counts[2]) {
            self.counts[2] = count;
            self.values[2] = value;
        }
    }
};

pub fn main(init: std.process.Init) !void {
    var file_buf: [64 * 1024]u8 = undefined;
    const content = try std.Io.Dir.cwd().readFile(init.io, "input.txt", &file_buf);

    var numbers_buf: [10 * 1000]i32 = undefined;
    var count: usize = 0;

    var it = std.mem.tokenizeAny(u8, content, " \t\r\n");
    while (it.next()) |token| {
        if (count >= numbers_buf.len) return error.TooManyNumbers;

        numbers_buf[count] = try std.fmt.parseInt(i32, token, 10);
        count += 1;
    }

    const numbers = numbers_buf[0..count];
    std.mem.sort(i32, numbers, {}, std.sort.desc(i32));

    var prev_n: ?i32 = null;
    var run_count: usize = 0;

    var leaderboard = Leaderboard{};

    for (numbers) |n| {
        if (prev_n != null and n != prev_n) {
            const previous = prev_n.?;
            leaderboard.update(previous, run_count);

            run_count = 0;
        }
        prev_n = n;
        run_count += 1;
    }
    if (prev_n) |previous| {
        leaderboard.update(previous, run_count);
    }

    for (leaderboard.values, leaderboard.counts) |leader, leader_count| {
        std.debug.print("{d}: {d}\n", .{ leader, leader_count });
    }
    const total: i32 = leaderboard.values[0] * leaderboard.values[1] * leaderboard.values[2];
    std.debug.print("total: {d}\n", .{total});
}
