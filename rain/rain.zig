const std = @import("std");
const RNG = @import("RNG.zig");
const SVF = @import("SVF.zig");
const Geiger = @import("Geiger.zig");
const Droplets = @import("Droplets.zig");

var rng = RNG{};
var l: f32 = 0;
var r: f32 = 0;

const q1 = 0.5;
const q2 = 0.7;

fn tentbank() [12]SVF {
    return .{
        .{ .cutoff = 560, .q = q1 },
        .{ .cutoff = 570, .q = q1 },
        .{ .cutoff = 580, .q = q1 },
        .{ .cutoff = 590, .q = q1 },

        .{ .cutoff = 510, .q = q2 },
        .{ .cutoff = 520, .q = q2 },
        .{ .cutoff = 530, .q = q2 },
        .{ .cutoff = 540, .q = q2 },
        .{ .cutoff = 1010, .q = q2 },
        .{ .cutoff = 820, .q = q2 },
        .{ .cutoff = 930, .q = q2 },
        .{ .cutoff = 760, .q = q2 },
    };
}

fn groundbank() [5]SVF {
    return .{
        .{ .cutoff = 200, .q = 0.9 },
        .{ .cutoff = 60, .q = q1 },
        .{ .cutoff = 70, .q = q1 },
        .{ .cutoff = 80, .q = q1 },
        .{ .cutoff = 90, .q = q1 },
    };
}

fn higherbank() [1]SVF {
    return .{.{ .cutoff = 5000, .q = 0.2 }};
}

const BG = struct {
    f: SVF = .{ .cutoff = 961, .q = 0.8 },
    g: Geiger = .{ .rate = 8000, .rng = &rng },

    fn process(self: *BG, step: f32) f32 {
        const ping3 = self.g.process(step);
        const n = rng.float() * 2 - 1;
        self.f.process(step, n * (if (ping3) @as(f32, 1) else @as(f32, 0)));
        return self.f.band * 0.1;
    }
};

var bgl = BG{};
var bgr = BG{};

// filter banks
var tent_left = tentbank();
var tent_right = tentbank();
var ground_left = groundbank();
var ground_right = groundbank();
var higher_left = higherbank();
var higher_right = higherbank();

var tent = Droplets{
    .g = .{ .rate = 19, .rng = &rng },
    .amp = 0.8,
    .left = &tent_left,
    .right = &tent_right,
    .mix = .{ .bp = 1 },
};

var ground = Droplets{
    .g = .{ .rate = 100, .rng = &rng },
    .amp = 0.4,
    .left = &ground_left,
    .right = &ground_right,
    .mix = .{ .bp = 1, .lp = 0 },
};

var higher = Droplets{
    .g = .{ .rate = 10, .rng = &rng },
    .amp = 0.05,
    .left = &higher_left,
    .right = &higher_right,
    .mix = .{ .bp = 1 },
};

pub export fn seed(s: u32) void {
    rng.seed = s;
}

pub export fn process(step: f32) void {
    l, r = processOne(step);
}

fn processOne(step: f32) struct { f32, f32 } {
    const tl, const tr = tent.process(step);
    const gl, const gr = ground.process(step);
    const hl, const hr = higher.process(step);
    const bl = bgl.process(step);
    const br = bgr.process(step);

    return .{
        (tl + gl + hl + bl) * 16,
        (tr + gr + hr + br) * 16,
    };
}

pub export fn left() f32 {
    return l;
}

pub export fn right() f32 {
    return r;
}
