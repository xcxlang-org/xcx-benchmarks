const std = @import("std");

pub fn main() !void {
    const my_io = std.Io.Threaded.global_single_threaded.io();
    const stdout_file = std.Io.File.stdout();
    var stdout_buf: [4096]u8 = undefined;
    var writer = std.Io.File.Writer.initStreaming(stdout_file, my_io, &stdout_buf);
    defer writer.flush() catch {};

    const allocator = std.heap.c_allocator;

    var s = try allocator.alloc(u8, 1);
    s[0] = 0;
    var len: usize = 0;

    const t0 = std.Io.Timestamp.now(my_io, .awake);

    var i: usize = 0;
    while (i < 100000) : (i += 1) {
        s = try allocator.realloc(s, len + 2);
        s[len] = 'a';
        len += 1;
        s[len] = 0;
    }

    const t1 = std.Io.Timestamp.now(my_io, .awake);
    const ms = @as(f64, @floatFromInt(t0.durationTo(t1).nanoseconds)) / 1000000.0;
    try writer.interface.print("[10] Str Concat 100k: {d:.2} ms (len={d})\n", .{ ms, len });
    allocator.free(s);
}
