namespace io_hexdump_core;
import std;

fn hex_nibble(n: i64) -> u8 {
    let v = n & 15;
    if v < 10 { return (48 + v) as u8; }
    return (87 + v) as u8;
}

fn push_hex_u32(val: i64, out: u8[>..]&) {
    for i in 8 {
        let shift = (7 - i) * 4;
        out.push(hex_nibble((val >> shift) & 15));
    }
}

fn push_hex_byte(b: u8, out: u8[>..]&) {
    let v = b as i64;
    out.push(hex_nibble(v >> 4));
    out.push(hex_nibble(v & 15));
}

fn ascii_or_dot(b: u8) -> u8 {
    if b >= 32 && b <= 126 { return b; }
    return 46;
}
