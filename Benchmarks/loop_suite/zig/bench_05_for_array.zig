const std = @import("std");

pub fn main() !void {
    const my_io = std.Io.Threaded.global_single_threaded.io();
    const stdout_file = std.Io.File.stdout();
    var stdout_buf: [4096]u8 = undefined;
    var writer = std.Io.File.Writer.initStreaming(stdout_file, my_io, &stdout_buf);
    defer writer.flush() catch {};

    const items = [_]i32{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
    var counter: usize = 0;
    const ptr = @as(*volatile usize, &counter);
    const t0 = std.Io.Timestamp.now(my_io, .awake);

    var x: usize = 0;
    while (x < 100000) : (x += 1) {
        for (items) |el| {
            ptr.* += @intCast(el);
        }
    }

    const t1 = std.Io.Timestamp.now(my_io, .awake);
    const ms = @as(f64, @floatFromInt(t0.durationTo(t1).nanoseconds)) / 1000000.0;
    try writer.interface.print("[05] For Array: {d:.2} ms\n", .{ms});
}
