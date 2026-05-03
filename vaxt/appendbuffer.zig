pub fn AppendBuffer(comptime T: type) type {
    return struct {
        buf: []T,
        len: usize = 0,

        pub fn append(self: *@This(), value: T) !void {
            if (self.len >= self.buf.len) return error.BufferFull;
            self.buf[self.len] = value;
            self.len += 1;
        }

        pub inline fn slice(self: *const @This()) []T {
            return self.buf[0..self.len];
        }
    };
}
