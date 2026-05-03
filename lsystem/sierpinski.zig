const System = @import("System.zig");

fn rules(c: u8) ?[]const u8 {
    return switch (c) {
        'A' => "B-A-B",
        'B' => "A+B+A",
        else => null,
    };
}

fn exec(c: u8, ctx: *System.Context) void {
    switch (c) {
        'A', 'B' => {
            const old = ctx.turtle.state.pos;

            ctx.turtle.advance(1);
            ctx.bounds.update(ctx.turtle.state.pos);
            ctx.line_drawer.line(
                ctx.bounds.transform(old),
                ctx.bounds.transform(ctx.turtle.state.pos),
            );
        },
        '-' => ctx.turtle.turn(-60),
        '+' => ctx.turtle.turn(60),
        else => {},
    }
}

pub const system = System{
    .axiom = "A",
    .rules = &rules,
    .exec = &exec,
};
