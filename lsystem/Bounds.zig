const Vec2 = @import("Vec2.zig");

min: Vec2 = .{ .x = 0, .y = 0 },
max: Vec2 = .{ .x = 0, .y = 0 },

pub fn update(self: *@This(), p: Vec2) void {
    self.min = .{
        .x = @min(self.min.x, p.x),
        .y = @min(self.min.y, p.y),
    };
    self.max = .{
        .x = @max(self.max.x, p.x),
        .y = @max(self.max.y, p.y),
    };
}

pub fn reset(self: *@This()) void {
    self.* = .{};
}

pub fn transform(self: *const @This(), p: Vec2) Vec2 {
    const delta = Vec2{
        .x = self.max.x - self.min.x,
        .y = self.max.y - self.min.y,
    };
    const scale = @max(delta.x, delta.y);
    const offset = Vec2{
        .x = (scale - delta.x) / (2 * scale),
        .y = (scale - delta.y) / (2 * scale),
    };

    return .{
        .x = (p.x - self.min.x) / scale + offset.x,
        .y = (p.y - self.min.y) / scale + offset.y,
    };
}
