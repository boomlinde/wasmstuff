const System = @import("System.zig");

fn rules(c: u8) ?[]const u8 {
    return switch (c) {
        'X' => "F+[[X]-X]-F[-FX]+X",
        'F' => "FF",
        else => null,
    };
}

fn exec(c: u8, ctx: *System.Context) void {
    switch (c) {
        'F' => {
            const old = ctx.turtle.state.pos;
            ctx.turtle.advance(1);
            ctx.bounds.update(ctx.turtle.state.pos);
            ctx.line_drawer.line(
                ctx.bounds.transform(old),
                ctx.bounds.transform(ctx.turtle.state.pos),
            );
        },
        '-' => ctx.turtle.turn(-25),
        '+' => ctx.turtle.turn(25),
        '[' => ctx.turtle.store() catch {},
        ']' => ctx.turtle.restore() catch {},
        else => {},
    }
}

pub const system = System{
    .axiom = "-X",
    .rules = &rules,
    .exec = &exec,
};
