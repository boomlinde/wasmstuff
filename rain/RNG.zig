const squirrel = @import("squirrel.zig");

seed: u32 = 0,
pos: u32 = 0,

pub fn float(self: *@This()) f32 {
    defer self.pos +%= 1;
    return squirrel.noise(self.pos, self.seed);
}

pub fn int(self: *@This()) u32 {
    defer self.pos +%= 1;
    return squirrel.hash(self.pos, self.seed);
}
