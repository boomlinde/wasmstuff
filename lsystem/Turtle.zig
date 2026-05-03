const tau = @import("std").math.tau;

const Stack = @import("stack.zig").Stack;
const Vec2 = @import("Vec2.zig");

const State = struct {
    pos: Vec2 = .{ .x = 0, .y = 0 },
    angle: f32 = 0,
};

state: State = .{},
storage: Stack(State, 32) = .{},

pub fn advance(self: *@This(), length: f32) void {
    const angle = tau * self.state.angle / 360.0;
    self.state.pos.x += length * @cos(angle);
    self.state.pos.y += length * @sin(angle);
}

pub fn turn(self: *@This(), angle: f32) void {
    self.state.angle += angle;
}

pub fn store(self: *@This()) !void {
    try self.storage.push(self.state);
}

pub fn restore(self: *@This()) !void {
    self.state = self.storage.pop() orelse return error.StackUnderflow;
}

pub fn reset(self: *@This()) void {
    self.* = .{};
}
