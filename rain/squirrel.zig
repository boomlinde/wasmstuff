const std = @import("std");

const one_over_max_uint: f64 = @as(f64, 1) / @as(f64, @floatFromInt(std.math.maxInt(u32)));

// Adapted from code by Squirrel Eiserloh, licensed under CC-BY-3.0 US
// noting that, "Attribution in source code comments (even closed-source/commercial code) is sufficient."
// https://gist.github.com/apkd/eb733523bee790c3b15e9aac39713ef8#file-squirrelnoise5-cs
pub fn hash(pos: u32, seed: u32) u32 {
    const SQ5_BIT_NOISE1: u32 = 0b11010010101010000000101000111111;
    const SQ5_BIT_NOISE2: u32 = 0b10101000100001001111000110010111;
    const SQ5_BIT_NOISE3: u32 = 0b01101100011100110110111101001011;
    const SQ5_BIT_NOISE4: u32 = 0b10110111100111110011101010111011;
    const SQ5_BIT_NOISE5: u32 = 0b00011011010101101100010011110101;

    var mangled: u32 = pos;
    mangled *%= SQ5_BIT_NOISE1;
    mangled +%= seed;
    mangled ^= mangled >> 9;
    mangled +%= SQ5_BIT_NOISE2;
    mangled ^= mangled >> 11;
    mangled *%= SQ5_BIT_NOISE3;
    mangled ^= mangled >> 13;
    mangled +%= SQ5_BIT_NOISE4;
    mangled ^= mangled >> 15;
    mangled *%= SQ5_BIT_NOISE5;
    mangled ^= mangled >> 17;

    return mangled;
}

pub fn noise(pos: u32, seed: u32) f32 {
    return @as(f32, @floatCast(one_over_max_uint * @as(f64, @floatFromInt(hash(pos, seed)))));
}
