const std = @import("std");

var print_buf: [1024]u8 = undefined;
pub extern fn print(message: [*]const u8, length: usize) void;

pub fn log(comptime fmt: []const u8, args: anytype) void {
    const c = std.fmt.bufPrint(&print_buf, fmt, args) catch &print_buf;
    print(c.ptr, c.len);
}
