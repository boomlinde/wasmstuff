const Stack = @import("stack.zig").Stack;

const CrabVM = @This();

pub const Tap = enum { left, right };
pub const Instruction = union(enum) {
    div: u8,
    step: ?Tap,
    begin: u32,
    repeat: u32,
    jsr: u32,
    rts,
    halt,
};

program: []const Instruction = &.{},
pc: u32 = 0,

wait: f64 = 0,
stack: Stack(usize, 32) = .{},
div: u8 = 1,

pub fn reset(self: *CrabVM, program: []const Instruction, pc: u32) void {
    self.pc = pc;
    self.program = program;
    self.wait = 0.5;
    self.div = 1;
    self.stack.idx = 0;
}

pub fn exec(self: *CrabVM, timestep: f64) !?Tap {
    var tapped: ?Tap = null;
    defer {
        if (self.wait > 0) self.wait -= timestep;
    }
    while (self.pc < self.program.len and self.wait <= 0) {
        const ins = self.program[self.pc];
        self.pc += 1;
        switch (ins) {
            .div => |v| self.div = v,
            .step => |tap| {
                tapped = tapped orelse tap;
                self.wait += 1 / @as(f64, @floatFromInt(self.div));
            },
            .begin => |count| try self.stack.push(count),
            .repeat => |addr| {
                const count = self.stack.pop() orelse return error.EmptyStackRepeat;
                if (count > 1) {
                    try self.stack.push(count - 1);
                    self.pc = addr;
                }
            },
            .jsr => |addr| {
                try self.stack.push(self.pc);
                self.pc = addr;
            },
            .rts => self.pc = self.stack.pop() orelse return error.EmptyStackRts,
            .halt => self.pc = self.program.len,
        }
    }
    return tapped;
}
