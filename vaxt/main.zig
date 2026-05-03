const std = @import("std");
const Growth = @import("Growth.zig");

pub extern fn dot(x: f32, y: f32, r: f32) void;

pub export fn init(seed: usize) void {
    Growth.all.len = 0;
    Growth.prng = std.Random.DefaultPrng.init(seed);
    Growth.createRandom(
        null,
        .{ .x = 0, .y = 0 },
        15,
        0.5,
        1,
        1,
        1,
    ) catch {};
}

pub export fn update(dt: f32) void {
    for (Growth.all.slice()) |*g| {
        dot(g.pos.x * 1.5 + 400, g.pos.y * 1.5 + 400, g.thickness);
        g.update(dt) catch {};
    }
}
