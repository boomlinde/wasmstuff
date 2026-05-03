const std = @import("std");
const tau = std.math.tau;

pub const max_commands = 20000;
export var x_buf: [max_commands]f32 = undefined;
export var y_buf: [max_commands]f32 = undefined;

var prng = std.Random.DefaultPrng.init(12345);

export fn update(
    n_corners: usize,
    move_ratio: f32,
    concaveness: f32,
    iterations: usize,
    reset: bool,
) void {
    if (reset) prng = std.Random.DefaultPrng.init(12345);

    var origin = randomCorner(n_corners, concaveness);

    for (0..iterations) |i| {
        const target = randomCorner(n_corners, concaveness);
        origin = lerp(origin, target, move_ratio);
        x_buf[i] = origin.x;
        y_buf[i] = origin.y;
    }
}

const Vec2 = struct { x: f32, y: f32 };

inline fn randomCorner(n_corners: usize, concaveness: f32) Vec2 {
    return corner(
        prng.random().intRangeLessThan(usize, 0, n_corners),
        n_corners,
        concaveness,
    );
}

fn corner(n: usize, n_corners: usize, concaveness: f32) Vec2 {
    const angle = @as(f32, @floatFromInt(n)) / @as(f32, @floatFromInt(n_corners));

    const conc_ratio: f32 = if ((n & 1) == 0) 1 else 1 - concaveness;

    return .{
        .x = 0.5 + conc_ratio * 0.48 * @cos(tau * (angle - 0.25)),
        .y = 0.5 + conc_ratio * 0.48 * @sin(tau * (angle - 0.25)),
    };
}

fn lerp(start: Vec2, end: Vec2, ratio: f32) Vec2 {
    return .{
        .x = start.x + (end.x - start.x) * ratio,
        .y = start.y + (end.y - start.y) * ratio,
    };
}
