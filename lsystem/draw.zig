const std = @import("std");
const LineDrawer = @import("LineDrawer.zig");
const sierpinski = @import("sierpinski.zig").system;
const tree = @import("tree.zig").system;
const dragon = @import("dragon.zig").system;
const fern = @import("fern.zig").system;

const max_lines = 100000;
pub export var line_buf: [max_lines * 4]f32 = undefined;

export fn draw(rule_type: u8, iterations: usize) usize {
    var ld = LineDrawer{ .buffer = &line_buf };
    switch (rule_type) {
        0 => tree.run(iterations, &ld),
        1 => dragon.run(iterations, &ld),
        2 => sierpinski.run(iterations, &ld),
        3 => fern.run(iterations, &ld),
        else => {},
    }
    return ld.drawn;
}
