pub fn AppendBuffer(comptime T: type) type {
    return struct {
        buf: []T,
        idx: usize = 0,

        pub fn append(self: *@This(), v: T) !void {
            if (self.idx >= self.buf.len) return error.BufferFull;
            self.buf[self.idx] = v;
            self.idx += 1;
        }

        pub inline fn slice(self: *const @This()) []T {
            return self.buf[0..self.idx];
        }
    };
}
