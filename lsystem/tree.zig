const System = @import("System.zig");

fn rules(c: u8) ?[]const u8 {
    return switch (c) {
        '0' => "1[0]0",
        '1' => "11",
        else => null,
    };
}

fn exec(c: u8, ctx: *System.Context) void {
    switch (c) {
        '0', '1' => {
            const old = ctx.turtle.state.pos;
            ctx.turtle.advance(1);
            ctx.bounds.update(ctx.turtle.state.pos);
            ctx.line_drawer.line(
                ctx.bounds.transform(old),
                ctx.bounds.transform(ctx.turtle.state.pos),
            );
        },
        '[' => {
            ctx.turtle.store() catch {};
            ctx.turtle.turn(-45);
        },
        ']' => {
            ctx.turtle.restore() catch {};
            ctx.turtle.turn(45);
        },
        else => {},
    }
}

pub const system = System{
    .axiom = "0",
    .rules = &rules,
    .exec = &exec,
};
