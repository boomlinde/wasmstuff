pub fn Stack(comptime T: type, comptime size: usize) type {
    return struct {
        buf: [size]T = undefined,
        idx: usize = 0,

        pub inline fn push(self: *@This(), value: T) !void {
            if (self.idx >= self.buf.len) return error.StackOverflow;
            self.buf[self.idx] = value;
            self.idx += 1;
        }

        pub inline fn pop(self: *@This()) ?T {
            if (self.idx == 0) return null;
            self.idx -= 1;
            return self.buf[self.idx];
        }
    };
}
