const RNG = @import("RNG.zig");

pub var rate_scale: f32 = 1;

rate: f32,
rng: *RNG,

next_ping: f32 = 0,

pub fn process(self: *@This(), step: f32) bool {
    defer self.next_ping -= step;
    if (self.next_ping <= 0) {
        self.next_ping += calcNext(self.rng, self.rate);
        return true;
    }
    return false;
}

fn calcNext(rng: *RNG, rate: f32) f32 {
    const u = @max(rng.float(), 0.000000001);
    return -@log(u) / @max(0.001, rate * rate_scale);
}
