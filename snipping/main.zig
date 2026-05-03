const std = @import("std");
const log = @import("log.zig").log;
const AppendBuffer = @import("appendbuffer.zig").AppendBuffer;
const CrabML = @import("CrabML.zig");
const CrabVM = @import("CrabVM.zig");
const Snap = @import("Snap.zig");

export var left: [2 * 1024]f32 = undefined;
export var right: [2 * 1024]f32 = undefined;

export var src_buf: [1024 * 1024]u8 = undefined;
var program_buf: [1024 * 1024]CrabVM.Instruction = undefined;
var label_buf: [1024]CrabML.Label = undefined;
var left_snapped = false;
var right_snapped = false;
var timescale: f64 = 0.5;

var crabvms = [4]CrabVM{ CrabVM{}, CrabVM{}, CrabVM{}, CrabVM{} };
var crab: struct { left: Snap, right: Snap } = .{
    .left = Snap{ .freq = 400, .mod_freq = 899 },
    .right = Snap{ .freq = 700, .mod_freq = 775 },
};

pub export fn snappedLeft() bool {
    return left_snapped;
}

pub export fn snappedRight() bool {
    return right_snapped;
}

pub export fn init() void {
    for (&crabvms) |*t| t.reset(&.{}, 0);
}

pub export fn compileAndRun(len: usize) void {
    var c = CrabML{
        .program = AppendBuffer(CrabVM.Instruction){ .buf = &program_buf },
        .labels = AppendBuffer(CrabML.Label){ .buf = &label_buf },
    };
    var stream = std.io.FixedBufferStream([]const u8){
        .buffer = src_buf[0..len],
        .pos = 0,
    };
    c.compile(stream.reader().any()) catch |err| {
        log("failed to compile: {}", .{err});
        return;
    };

    timescale = c.timescale;
    for (&crabvms) |*t| t.reset(c.program.slice(), c.program.idx);

    if (c.resolve("0")) |addr| crabvms[0].pc = addr;
    if (c.resolve("1")) |addr| crabvms[1].pc = addr;
    if (c.resolve("2")) |addr| crabvms[0].pc = addr;
    if (c.resolve("3")) |addr| crabvms[1].pc = addr;
    log("ok", .{});
}

export fn processBuffer(sample_rate: f64, len: usize) void {
    left_snapped = false;
    right_snapped = false;
    const step: f64 = @as(f64, 1) / sample_rate;
    for (0..len) |i| {
        for (&crabvms) |*crabvm| {
            if (crabvm.exec(step * timescale) catch null) |side| switch (side) {
                .left => {
                    crab.left.trigger();
                    left_snapped = true;
                },
                .right => {
                    crab.right.trigger();
                    right_snapped = true;
                },
            };
        }
        const l_snip = crab.left.next(step);
        const r_snip = crab.right.next(step);
        left[i] = l_snip * 0.7 + r_snip * 0.2;
        right[i] = r_snip * 0.7 + l_snip * 0.2;
    }
}
