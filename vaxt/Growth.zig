const std = @import("std");
const tau = std.math.tau;
const Vec2 = @import("Vec2.zig");
const AppendBuffer = @import("appendbuffer.zig").AppendBuffer;

const Growth = @This();

var buf: [1000]Growth = undefined;

pub var all = AppendBuffer(Growth){ .buf = &buf };

pub var prng = std.Random.DefaultPrng.init(12345);

pos: Vec2,
angle: f32,
time_left: f32,
speed: f32,
turn: f32,
thickness: f32,
narrowing: f32,
spawn_chance: f32,

fn rnd() f32 {
    return prng.random().float(f32);
}

pub fn createRandom(
    angle: ?f32,
    pos: Vec2,
    thickness: f32,
    life_scale: f32,
    speed_scale: f32,
    turn_scale: f32,
    spawn_chance: f32,
) !void {
    if (rnd() > spawn_chance) return;

    try all.append(.{
        .pos = pos,
        .angle = (angle orelse prng.random().float(f32)) + (0.2 * prng.random().float(f32)) - 0.1,
        .time_left = (rnd() * 2 + 1) * life_scale,
        .speed = (75 + 50 * rnd()) * speed_scale,
        .turn = turn_scale * (rnd() - 0.5) * 0.5,
        .thickness = thickness,
        .narrowing = 0.1 + rnd() * 0.05,
        .spawn_chance = spawn_chance,
    });
}

pub fn update(self: *Growth, dt: f32) !void {
    if (self.time_left <= 0) return;

    self.time_left -= dt;
    if (self.time_left <= 0) {
        for (0..3) |_| {
            try createRandom(
                self.angle,
                self.pos,
                0.9 * self.thickness,
                0.5,
                0.5,
                1.5,
                self.spawn_chance * 0.99,
            );
        }
        return;
    }

    self.pos = self.pos.add(.{
        .x = @cos(self.angle * tau) * self.speed * dt,
        .y = @sin(self.angle * tau) * self.speed * dt,
    });
    self.angle += self.turn * dt;
    const n = (1 - self.narrowing) * dt;
    self.thickness *= (1 - n);
    self.speed *= (1 - 0.1 * dt);
}
