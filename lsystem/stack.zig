pub fn Stack(comptime T: type, comptime max_size: usize) type {
    return struct {
        buf: [max_size]T = undefined,
        idx: usize = 0,

        pub fn push(self: *@This(), value: T) !void {
            if (self.idx >= max_size) return error.StackOverflow;
            self.buf[self.idx] = value;
            self.idx += 1;
        }

        pub fn pop(self: *@This()) ?T {
            if (self.idx == 0) return null;
            self.idx -= 1;
            return self.buf[self.idx];
        }

        pub fn top(self: *const @This()) ?T {
            if (self.idx == 0) return null;
            return self.buf[self.idx - 1];
        }
    };
}
