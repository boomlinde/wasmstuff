x: f32,
y: f32,

pub fn add(self: @This(), other: @This()) @This() {
    return .{ .x = self.x + other.x, .y = self.y + other.y };
}

pub fn mul(self: @This(), other: @This()) @This() {
    return .{ .x = self.x * other.x, .y = self.y * other.y };
}
