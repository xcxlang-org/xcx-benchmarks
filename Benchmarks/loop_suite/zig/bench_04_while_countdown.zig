const std = @import("std");

pub fn main() !void {
    const my_io = std.Io.Threaded.global_single_threaded.io();
    const stdout_file = std.Io.File.stdout();
    var stdout_buf: [4096]u8 = undefined;
    var writer = std.Io.File.Writer.initStreaming(stdout_file, my_io, &stdout_buf);
    defer writer.flush() catch {};

    var counter: usize = 0;
    const ptr = @as(*volatile usize, &counter);
    const t0 = std.Io.Timestamp.now(my_io, .awake);

    var a: i32 = 1000;
    while (a > 0) {
        var b: i32 = 1000;
        while (b > 0) {
            var c: i32 = 1000;
            while (c > 0) {
                ptr.* += 1;
                c -= 1;
            }
            b -= 1;
        }
        a -= 1;
    }

    const t1 = std.Io.Timestamp.now(my_io, .awake);
    const ms = @as(f64, @floatFromInt(t0.durationTo(t1).nanoseconds)) / 1000000.0;
    try writer.interface.print("[04] While Down: {d:.2} ms\n", .{ms});
}
