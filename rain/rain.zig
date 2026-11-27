const std = @import("std");
const RNG = @import("RNG.zig");
const SVF = @import("SVF.zig");
const Geiger = @import("Geiger.zig");

var rng = RNG{};
var l: f32 = 0;
var r: f32 = 0;
var g: Geiger = .{ .rate = 25, .rng = &rng };

const base1 = 50;
const base2 = 500;
const q1 = 0.4;
const q2 = 0.7;

fn bank() [16]SVF {
    return .{
        SVF{ .cutoff = base1 + 10, .q = q1 },
        SVF{ .cutoff = base1 + 20, .q = q1 },
        SVF{ .cutoff = base1 + 30, .q = q1 },
        SVF{ .cutoff = base1 + 40, .q = q1 },
        SVF{ .cutoff = 50 + base1 + 10, .q = q1 },
        SVF{ .cutoff = 30 + base1 + 20, .q = q1 },
        SVF{ .cutoff = 40 + base1 + 30, .q = q1 },
        SVF{ .cutoff = 22 + base1 + 40, .q = q1 },

        SVF{ .cutoff = base2 + 10, .q = q2 },
        SVF{ .cutoff = base2 + 20, .q = q2 },
        SVF{ .cutoff = base2 + 30, .q = q2 },
        SVF{ .cutoff = base2 + 40, .q = q2 },
        SVF{ .cutoff = 500 + base2 + 10, .q = q2 },
        SVF{ .cutoff = 300 + base2 + 20, .q = q2 },
        SVF{ .cutoff = 400 + base2 + 30, .q = q2 },
        SVF{ .cutoff = 220 + base2 + 40, .q = q2 },
    };
}

var filters_left = bank();
var filters_right = bank();

const BG = struct {
    rumble: SVF = .{ .cutoff = 200, .q = 0.9 },
    higher: SVF = .{ .cutoff = 5000, .q = 0.2 },
    mid: SVF = .{ .cutoff = 1000, .q = 0.5 },
    g1: Geiger = .{ .rate = 5, .rng = &rng },
    g2: Geiger = .{ .rate = 100, .rng = &rng },
    g3: Geiger = .{ .rate = 8000, .rng = &rng },

    fn process(self: *BG, step: f32) f32 {
        const ping1 = self.g1.process(step);
        const ping2 = self.g2.process(step);
        const ping3 = self.g3.process(step);
        const n = rng.float() * 2 - 1;
        self.rumble.process(step, n * n * (if (ping2) @as(f32, 1) else @as(f32, 0)));
        self.higher.process(step, n * n * (if (ping1) @as(f32, 1) else @as(f32, 0)));
        self.mid.process(step, n * (if (ping3) @as(f32, 1) else @as(f32, 0)));
        return self.rumble.band + self.rumble.low * 0.5 + self.mid.band * 0.2 + self.higher.band * 0.1;
    }
};

var bgl = BG{};
var bgr = BG{};

const Out = struct { l: f32, r: f32 };

const scale = 0.8;

pub export fn process(step: f32) void {
    const out = processOne(step);
    l = out.l;
    r = out.r;
}

fn processOne(step: f32) Out {
    const dist = rng.float();
    const val: f32 = if (g.process(step)) scale * dist * dist else 0;
    const idx = rng.int() % filters_left.len;
    const angle = rng.float() * std.math.tau;
    const p_left = @cos(angle * std.math.pi / 2);
    const p_right = @sin(angle * std.math.pi / 2);
    var sum_left: f32 = 0;
    var sum_right: f32 = 0;

    for (&filters_left, &filters_right, 0..) |*fleft, *fright, i| {
        const v_left: f32 = if (i == idx) val * p_left else 0;
        const v_right: f32 = if (i == idx) val * p_right else 0;
        fleft.process(step, v_left);
        fright.process(step, v_right);
        sum_left += fleft.band;
        sum_right += fright.band;
    }

    return .{
        .l = sum_left + scale * 0.5 * bgl.process(step),
        .r = sum_right + scale * 0.5 * bgr.process(step),
    };
}

pub export fn left() f32 {
    return l;
}

pub export fn right() f32 {
    return r;
}
