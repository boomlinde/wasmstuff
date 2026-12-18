const std = @import("std");
const SVF = @import("SVF.zig");
const Geiger = @import("Geiger.zig");
const RNG = @import("RNG.zig");

pub const Mix = struct { lp: f32 = 0, hp: f32 = 0, bp: f32 = 0 };

g: Geiger,
amp: f32,
left: []SVF,
right: []SVF,
mix: Mix,

pub fn process(self: *@This(), step: f32) struct { f32, f32 } {
    const dist = self.g.rng.float();
    const val: f32 = if (self.g.process(step)) self.amp * dist * dist else 0;
    const idx = self.g.rng.int() % self.left.len;
    const angle = self.g.rng.float() * std.math.tau;
    const p_left = @cos(angle * std.math.pi / 2);
    const p_right = @sin(angle * std.math.pi / 2);

    var left: f32 = 0;
    var right: f32 = 0;
    for (self.left, self.right, 0..) |*fleft, *fright, i| {
        const v_left: f32 = if (i == idx) val * p_left else 0;
        const v_right: f32 = if (i == idx) val * p_right else 0;
        fleft.process(step, v_left);
        fright.process(step, v_right);
        left += fleft.band * self.mix.bp;
        right += fright.band * self.mix.bp;
        left += fleft.high * self.mix.hp;
        right += fright.high * self.mix.hp;
        left += fleft.low * self.mix.lp;
        right += fright.low * self.mix.lp;
    }
    return .{ left, right };
}
