const std = @import("std");
const LineDrawer = @import("LineDrawer.zig");
const Turtle = @import("Turtle.zig");
const Bounds = @import("Bounds.zig");

pub const Context = struct {
    turtle: Turtle,
    bounds: Bounds,
    line_drawer: *LineDrawer,
};

axiom: []const u8,
rules: *const fn (c: u8) ?[]const u8,
exec: *const fn (c: u8, ctx: *Context) void,

pub fn run(self: *const @This(), iterations: usize, ld: *LineDrawer) void {
    var empty_buf = [_]f32{};
    var noop_line_drawer = LineDrawer{ .buffer = &empty_buf };

    var ctx = Context{
        .turtle = .{},
        .bounds = .{},
        .line_drawer = &noop_line_drawer,
    };
    eval(iterations, self.axiom, self.rules, self.exec, &ctx);

    ctx.turtle.reset();
    ctx.line_drawer = ld;
    eval(iterations, self.axiom, self.rules, self.exec, &ctx);
}

pub fn eval(
    iterations: usize,
    axiom: []const u8,
    rules: *const fn (c: u8) ?[]const u8,
    execute: *const fn (c: u8, ctx: *Context) void,
    ctx: *Context,
) void {
    for (axiom) |c| if (iterations == 0) execute(c, ctx) else {
        const unexpanded: []const u8 = &[_]u8{c};
        const expanded = rules(c) orelse unexpanded;
        eval(iterations - 1, expanded, rules, execute, ctx);
    };
}

test eval {
    const Harness = struct {
        var buf: [256]u8 = undefined;
        var len: usize = 0;

        fn execute(c: u8, _: *anyopaque) void {
            if (len >= buf.len) return;
            buf[len] = c;
            len += 1;
        }

        fn rules(c: u8) ?[]const u8 {
            return switch (c) {
                'A' => "AB",
                'B' => "A",
                else => null,
            };
        }
    };

    const expected = [_][]const u8{
        "A",
        "AB",
        "ABA",
        "ABAAB",
        "ABAABABA",
        "ABAABABAABAAB",
        "ABAABABAABAABABAABABA",
        "ABAABABAABAABABAABABAABAABABAABAAB",
    };

    for (expected, 0..) |exp, iterations| {
        Harness.len = 0;
        eval(iterations, "A", Harness.rules, Harness.execute, &.{});
        try std.testing.expectEqualStrings(exp, Harness.buf[0..Harness.len]);
    }
}
