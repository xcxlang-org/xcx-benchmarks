const std = @import("std");

pub fn main() !void {
    const my_io = std.Io.Threaded.global_single_threaded.io();
    const stdout_file = std.Io.File.stdout();
    var stdout_buf: [4096]u8 = undefined;
    var writer = std.Io.File.Writer.initStreaming(stdout_file, my_io, &stdout_buf);
    defer writer.flush() catch {};

    var acc: f64 = 0.0;
    const ptr = @as(*volatile f64, &acc);
    const t0 = std.Io.Timestamp.now(my_io, .awake);

    var a: usize = 1;
    while (a <= 1000) : (a += 1) {
        var b: usize = 1;
        while (b <= 1000) : (b += 1) {
            const val = @as(f64, @floatFromInt(a * b)) / 1000.0;
            ptr.* += val;
        }
    }

    const t1 = std.Io.Timestamp.now(my_io, .awake);
    const ms = @as(f64, @floatFromInt(t0.durationTo(t1).nanoseconds)) / 1000000.0;
    try writer.interface.print("[09] Float Arith: {d:.2} ms\n", .{ms});
}
