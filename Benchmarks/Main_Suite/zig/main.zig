const std = @import("std");

fn fib(n: i32) i32 {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

pub fn main() !void {
    const my_io = std.Io.Threaded.global_single_threaded.io();
    const stdout_file = std.Io.File.stdout();
    var stdout_buf: [4096]u8 = undefined;
    var writer = std.Io.File.Writer.initStreaming(stdout_file, my_io, &stdout_buf);
    defer writer.flush() catch {};

    // --- 1. FIB(30) ---
    const t0_fib = std.Io.Timestamp.now(my_io, .awake);
    const res_fib = fib(30);
    const t1_fib = std.Io.Timestamp.now(my_io, .awake);
    const time_fib = @as(f64, @floatFromInt(t0_fib.durationTo(t1_fib).nanoseconds)) / 1000000.0;
    try writer.interface.print("fib(30): {d:.2} ms (result={d})\n", .{ time_fib, res_fib });

    // --- 2. LCG(100M) ---
    var state: i64 = 1;
    var sink: i64 = 0;
    const iters: usize = 100_000_000;
    const t0_lcg = std.Io.Timestamp.now(my_io, .awake);
    for (0..iters) |_| {
        state = @mod((state * 1103515245 + 12345), 2147483648);
        sink = @mod(sink + state, 2147483648);
    }
    const t1_lcg = std.Io.Timestamp.now(my_io, .awake);
    const time_lcg = @as(f64, @floatFromInt(t0_lcg.durationTo(t1_lcg).nanoseconds)) / 1000000.0;
    try writer.interface.print("lcg(100m): {d:.2} ms (result={d}, sink={d})\n", .{ time_lcg, state, sink });

    // --- 3. SIEVE(10M) ---
    const limit: usize = 10_000_000;
    const allocator = std.heap.page_allocator;
    const sieve = try allocator.alloc(bool, limit + 1);
    defer allocator.free(sieve);
    @memset(sieve, true);
    sieve[0] = false;
    sieve[1] = false;

    const t0_sieve = std.Io.Timestamp.now(my_io, .awake);
    var i: usize = 2;
    while (i * i <= limit) : (i += 1) {
        if (sieve[i]) {
            var j: usize = i * i;
            while (j <= limit) : (j += i) {
                sieve[j] = false;
            }
        }
    }
    var prime_count: u32 = 0;
    for (2..limit + 1) |k| {
        if (sieve[k]) prime_count += 1;
    }
    const t1_sieve = std.Io.Timestamp.now(my_io, .awake);
    const time_sieve = @as(f64, @floatFromInt(t0_sieve.durationTo(t1_sieve).nanoseconds)) / 1000000.0;
    try writer.interface.print("sieve: {d:.2} ms (primes={d})\n", .{ time_sieve, prime_count });

    // --- 4. JSON (STDLIB) ---
    var payload: std.Io.Writer.Allocating = .init(allocator);
    defer payload.deinit();
    try payload.writer.writeByte('[');
    for (0..1000) |user_index| {
        if (user_index > 0) try payload.writer.writeByte(',');
        try payload.writer.print("{{\"id\":{d},\"name\":\"User_{d}\",\"active\":true,\"tags\":[\"a\",\"b\"]}}", .{ user_index, user_index });
    }
    try payload.writer.writeByte(']');

    const t0_json = std.Io.Timestamp.now(my_io, .awake);
    const data = try std.json.parseFromSlice(std.json.Value, allocator, payload.written(), .{});
    defer data.deinit();
    const extracted_name = data.value.array.items[499].object.get("name").?.string;
    const t1_json = std.Io.Timestamp.now(my_io, .awake);
    const time_json = @as(f64, @floatFromInt(t0_json.durationTo(t1_json).nanoseconds)) / 1000000.0;
    try writer.interface.print("json: {d:.2} ms (extracted={s})\n", .{ time_json, extracted_name });
}
