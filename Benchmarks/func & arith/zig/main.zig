const std = @import("std");

fn add(a: i64, b: i64) i64 {
    return @mod(a + b, 4294967296);
}

fn mul(x: i64, y: i64) i64 {
    return @mod(add(x, y) * 2, 4294967296);
}

const Pair = struct { a: i64, b: i64 };

pub fn main() !void {
    const my_io = std.Io.Threaded.global_single_threaded.io();
    const stdout_file = std.Io.File.stdout();
    var stdout_buf: [4096]u8 = undefined;
    var writer = std.Io.File.Writer.initStreaming(stdout_file, my_io, &stdout_buf);
    defer writer.flush() catch {};

    const n: usize = 1000000;

    // --- 1. CROSS_FUNC 1M ---
    var acc: i64 = 0;
    const ptr = @as(*volatile i64, &acc);
    const t0_cross = std.Io.Timestamp.now(my_io, .awake);
    var i: usize = 0;
    while (i < n) : (i += 1) {
        ptr.* = mul(ptr.*, 1);
    }
    const t1_cross = std.Io.Timestamp.now(my_io, .awake);
    const cross_ms = @as(f64, @floatFromInt(t0_cross.durationTo(t1_cross).nanoseconds)) / 1000000.0;
    const print_acc = if (acc >= 2147483648) acc - 4294967296 else acc;
    try writer.interface.print("cross_func 1M: {d:.2} ms (acc={d})\n", .{ cross_ms, print_acc });

    // --- 2. INLINE_ARITH 1M ---
    var acc2: i64 = 0;
    const ptr2 = @as(*volatile i64, &acc2);
    const t0_inline = std.Io.Timestamp.now(my_io, .awake);
    i = 0;
    while (i < n) : (i += 1) {
        ptr2.* = @mod((ptr2.* + 1) * 2, 4294967296);
    }
    const t1_inline = std.Io.Timestamp.now(my_io, .awake);
    const inline_ms = @as(f64, @floatFromInt(t0_inline.durationTo(t1_inline).nanoseconds)) / 1000000.0;
    const print_acc2 = if (acc2 >= 2147483648) acc2 - 4294967296 else acc2;
    try writer.interface.print("inline_arith 1M: {d:.2} ms (acc2={d})\n", .{ inline_ms, print_acc2 });

    // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
    const allocator = std.heap.c_allocator;
    const t0_alloc = std.Io.Timestamp.now(my_io, .awake);
    var arr = try allocator.alloc(Pair, n);
    defer allocator.free(arr);

    i = 0;
    while (i < n) : (i += 1) {
        arr[i].a = @intCast(i);
        arr[i].b = @intCast(i * 2);
    }

    var total: i64 = 0;
    i = 0;
    while (i < n) : (i += 1) {
        total += arr[i].a + arr[i].b;
    }
    const t1_alloc = std.Io.Timestamp.now(my_io, .awake);
    const alloc_ms = @as(f64, @floatFromInt(t0_alloc.durationTo(t1_alloc).nanoseconds)) / 1000000.0;
    try writer.interface.print("array_alloc_1m: {d:.2} ms (sum={d})\n", .{ alloc_ms, total });
}
