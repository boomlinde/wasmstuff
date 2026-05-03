const tau = @import("std").math.tau;

const Snap = @This();

freq: f32 = 1399,
mod_freq: f32 = 1700,
amp_decay: f32 = 500,
mod_decay: f32 = 500,
mod_level: f32 = 1,

phase: f32 = 0,
mod_phase: f32 = 0,
amp: f32 = 0,
mod: f32 = 0,

pub fn next(self: *Snap, step: f64) f32 {
    defer self.phase = @mod(self.phase + self.freq * @as(f32, @floatCast(step)), 1);
    defer self.mod_phase = @mod(self.mod_phase + self.mod_freq * @as(f32, @floatCast(step)), 1);
    defer self.amp *= (1 - self.amp_decay * @as(f32, @floatCast(step)));
    defer self.mod *= (1 - self.mod_decay * @as(f32, @floatCast(step)));

    const mod = self.mod_level * @sin(self.mod_phase * tau) * self.mod;
    return @sin((self.phase + mod) * tau) * self.amp;
}

pub fn trigger(self: *Snap) void {
    self.phase = 0;
    self.mod_phase = 0;
    self.amp = 1;
    self.mod = 1;
}
