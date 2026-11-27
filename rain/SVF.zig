const std = @import("std");

cutoff: f32,
q: f32,

low: f32 = 0,
high: f32 = 0,
band: f32 = 0,
notch: f32 = 0,

pub fn process(self: *@This(), step: f32, in: f32) void {
    const scale = 1;
    const f: f32 = 2 * @sin(std.math.pi * self.cutoff * step);

    self.low = self.low + f * self.band;
    self.high = scale * in - self.low - self.q * self.band;
    self.band = f * self.high + self.band;
    self.notch = self.high + self.low;
}
