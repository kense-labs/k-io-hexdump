namespace io_hexdump_core;
import std;

inline fn safe_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}

inline fn hex_nibble(n: i64) -> u8 {
    let v = n & 15;
    return (if v < 10 { 48 + v } else { 87 + v }) as u8;
}

inline fn ascii_or_dot(b: u8) -> u8 {
    return if b >= 32 && b <= 126 { b } else { 46 };
}

inline fn append_row(chunk: const u8[:], width: i64, offset: i64, out: u8[>..]&) {
    var row: u8[128] = [0; 128];
    row[0] = hex_nibble(offset >> 28);
    row[1] = hex_nibble(offset >> 24);
    row[2] = hex_nibble(offset >> 20);
    row[3] = hex_nibble(offset >> 16);
    row[4] = hex_nibble(offset >> 12);
    row[5] = hex_nibble(offset >> 8);
    row[6] = hex_nibble(offset >> 4);
    row[7] = hex_nibble(offset);
    row[8] = 58;
    row[9] = 32;
    var k: i64 = 10;
    let take = chunk.len;
    for i in 0..take {
        let v = chunk[i] as i64;
        row[k & 127] = hex_nibble(v >> 4);
        row[(k + 1) & 127] = hex_nibble(v);
        row[(k + 2) & 127] = 32;
        k += 3;
    }
    for i in take..width {
        row[k & 127] = 32;
        row[(k + 1) & 127] = 32;
        row[(k + 2) & 127] = 32;
        k += 3;
    }
    row[k & 127] = 124;
    k += 1;
    for i in 0..take {
        row[k & 127] = ascii_or_dot(chunk[i]);
        k += 1;
    }
    row[k & 127] = 124;
    row[(k + 1) & 127] = 10;
    k += 2;
    out.append(safe_sub(row[0..128], 0, k));
}
