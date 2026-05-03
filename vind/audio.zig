const std = @import("std");
const BandpassFilter = @import("BandpassFilter.zig");

var outbuf: [8 * 1024]f32 = undefined;
var prng: std.Random.DefaultPrng = undefined;

var bpf1 = BandpassFilter{};
var bpf2 = BandpassFilter{};
var bpf3 = BandpassFilter{};

var l1 = SinOsc{};
var l2 = SinOsc{};
var l3 = SinOsc{};

export fn init(seed: u32) void {
    prng = .init(seed);
}

export fn processBuffer(sample_rate: f32, len: usize, cutoff: f32, q: f32) [*]f32 {
    for (0..len) |i| outbuf[i] = @call(.always_inline, process, .{ sample_rate, cutoff, q });
    return &outbuf;
}

fn process(sample_rate: f32, cutoff: f32, q: f32) f32 {
    const l1v = l1.next(0.05, 0, sample_rate);
    const l2v = l2.next(0.03 + 0.25 * l1v, 0, sample_rate);
    const l3v = l3.next(0.07 + 0.27 * l2v, 0, sample_rate);
    const c = @max(0, @min(20000, 100 * std.math.pow(f32, 2, cutoff + l3v * 0.5)));
    const r = prng.random().float(f32) - 0.5;
    const b1 = bpf1.next(r, c, q, sample_rate);
    const b2 = bpf1.next(b1, c, q, sample_rate);
    const b3 = bpf2.next(b2, c, q, sample_rate);
    return b3;
}

const SinOsc = struct {
    phase: f32 = 0,
    fn next(self: *@This(), freq: f32, phase_offset: f32, sample_rate: f32) f32 {
        defer self.phase = @mod(self.phase + freq / sample_rate, 1);
        return @sin((self.phase + phase_offset) * std.math.tau);
    }
};
