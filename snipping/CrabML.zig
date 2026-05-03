const CrabML = @This();
const std = @import("std");
const Stack = @import("stack.zig").Stack;
const eql = std.mem.eql;
const parseInt = std.fmt.parseInt;
const CrabVM = @import("CrabVM.zig");
const AppendBuffer = @import("appendbuffer.zig").AppendBuffer;
const Tokenizer = @import("Tokenizer.zig");

const MAX_NAME_LEN = 20;

pub const BufferedString = struct {
    len: u8 = 0,
    buf: [MAX_NAME_LEN]u8 = undefined,

    pub fn slice(self: *const @This()) []const u8 {
        return self.buf[0..self.len];
    }

    pub fn from(str: []const u8) !BufferedString {
        var ret = BufferedString{ .len = undefined, .buf = undefined };
        _ = try std.fmt.bufPrint(&ret.buf, "{s}", .{str});
        ret.len = @intCast(str.len);
        return ret;
    }
};

pub const Label = struct { name: BufferedString, addr: u32 };

labels: AppendBuffer(Label),
program: AppendBuffer(CrabVM.Instruction),
timescale: f64 = 2,

pub fn resolve(self: *const CrabML, label: []const u8) ?u32 {
    var iter = std.mem.reverseIterator(self.labels.buf[0..self.labels.idx]);

    while (iter.next()) |lbl| {
        if (eql(u8, lbl.name.slice(), label)) {
            return lbl.addr;
        }
    }
    return null;
}

pub fn compile(self: *CrabML, reader: std.io.AnyReader) !void {
    var token_buf: [64]u8 = undefined;
    var s = Stack(u32, 32){};
    var t = Tokenizer{ .reader = reader, .buf = &token_buf };

    while (try t.next()) |token| {
        if (eql(u8, token, ":")) {
            const name = try t.next() orelse return error.ExpectedName;
            try self.labels.append(.{
                .name = try BufferedString.from(name),
                .addr = @intCast(self.program.idx),
            });
        } else if (eql(u8, token, ";")) {
            try self.program.append(.rts);
        } else if (eql(u8, token, "/")) {
            const n = try t.next() orelse return error.ExpectedDiv;
            const div = try parseInt(u8, n, 10);
            if (div == 0) return error.ZeroDivision;
            try self.program.append(.{ .div = div });
        } else if (eql(u8, token, "[")) {
            const n = try t.next() orelse return error.ExpectedDiv;
            const count = try parseInt(u8, n, 10);
            if (count == 0) return error.ZeroCount;
            try self.program.append(.{ .begin = count });
            try s.push(@intCast(self.program.idx));
        } else if (eql(u8, token, "]")) {
            try self.program.append(.{
                .repeat = s.pop() orelse return error.StackUnderflow,
            });
        } else if (eql(u8, token, "$")) {
            const name = try t.next() orelse return error.ExpectedName;
            const addr = self.resolve(name) orelse return error.BadSubroutineName;
            try self.program.append(.{ .jsr = addr });
        } else if (eql(u8, token, ".")) {
            try self.program.append(.halt);
        } else if (eql(u8, token, "~")) {
            const n = try t.next() orelse return error.ExpectedBpm;
            const bpm = try parseInt(u8, n, 10);
            if (bpm == 0) return error.BadBpm;
            self.timescale = @as(f64, @floatFromInt(bpm)) / 240;
        } else for (token) |c| switch (c) {
            'l' => try self.program.append(.{ .step = .left }),
            'r' => try self.program.append(.{ .step = .right }),
            '-' => try self.program.append(.{ .step = null }),
            else => return error.InvalidPatternCharacter,
        };
    }
}

test CrabML {
    var label_buf: [10]Label = undefined;
    var program_buf: [20]CrabVM.Instruction = undefined;
    var c = CrabML{
        .labels = AppendBuffer(Label){ .buf = &label_buf },
        .program = AppendBuffer(CrabVM.Instruction){ .buf = &program_buf },
    };

    var prg = testStream(": SHORT /8 [2 [4 l--r-]] ; $SHORT .");
    const ins = [_]CrabVM.Instruction{
        .{ .div = 8 },
        .{ .begin = 2 },
        .{ .begin = 4 },
        .{ .step = .left },
        .{ .step = null },
        .{ .step = null },
        .{ .step = .right },
        .{ .step = null },
        .{ .repeat = 3 },
        .{ .repeat = 2 },
        .rts,
        .{ .jsr = 0 },
        .halt,
    };
    try c.compile(prg.reader().any());

    const t = std.testing;
    try t.expectEqualSlices(CrabVM.Instruction, &ins, c.program.slice());
}

fn testStream(str: []const u8) std.io.FixedBufferStream([]const u8) {
    return std.io.FixedBufferStream([]const u8){ .buffer = str, .pos = 0 };
}
