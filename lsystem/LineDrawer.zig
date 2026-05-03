const Vec2 = @import("Vec2.zig");

buffer: []f32,
drawn: usize = 0,

pub fn line(self: *@This(), a: Vec2, b: Vec2) void {
    if (self.drawn * 4 >= self.buffer.len) return;

    self.buffer[self.drawn * 4 + 0] = a.x;
    self.buffer[self.drawn * 4 + 1] = a.y;
    self.buffer[self.drawn * 4 + 2] = b.x;
    self.buffer[self.drawn * 4 + 3] = b.y;

    self.drawn += 1;
}
