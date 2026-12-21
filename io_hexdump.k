namespace io_hexdump;
import std;
import .internal.io_hexdump_core;

struct DumpStats {
    lines: i64 = 0,
    bytes: i64 = 0,
}

inline fn hexdump_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "row width must be 1..16"; }
    return "negative base offset";
}

inline fn format_bytes(data: const u8[:], width: i64, base_offset: i64, out: u8[>..]&, stats: DumpStats&) -> i64 {
    stats = DumpStats { .. };
    if width < 1 || width > 16 {
        return 1;
    }
    if base_offset < 0 {
        return 2;
    }
    var pos: i64 = 0;
    while pos < data.len {
        let p = pos;
        let rem = data.len - p;
        let take = if rem < width { rem } else { width };
        io_hexdump_core::append_row(io_hexdump_core::safe_sub(data, p, p + take), width, base_offset + p, out);
        pos = p + take;
        stats.lines += 1;
    }
    stats.bytes = data.len;
    return 0;
}

inline fn line_count(byte_len: i64, width: i64) -> i64 {
    if byte_len < 0 || width < 1 || width > 16 { return -1; }
    if byte_len == 0 { return 0; }
    return (byte_len + width - 1) / width;
}

inline fn encode_hex(data: const u8[:], upper: bool, out: u8[>..]&) {
    let base: i64 = if upper { 55 } else { 87 };
    for i in data.len {
        let v = data[i] as i64;
        let hi = (v >> 4) & 15;
        let lo = v & 15;
        out.push((if hi < 10 { 48 + hi } else { base + hi }) as u8);
        out.push((if lo < 10 { 48 + lo } else { base + lo }) as u8);
    }
}

inline fn format_compact(data: const u8[:], sep: u8, out: u8[>..]&) {
    for i in data.len {
        if i > 0 { out.push(sep); }
        let v = data[i] as i64;
        out.push(io_hexdump_core::hex_nibble(v >> 4));
        out.push(io_hexdump_core::hex_nibble(v));
    }
}

inline fn decode_hex(hex: const u8[:], out: u8[>..]&) -> i64 {
    let mark = out.len;
    var have_hi = false;
    var hi_val: i64 = 0;
    for i in hex.len {
        let c = hex[i];
        if c == 32 || c == 10 || c == 13 || c == 9 { continue; }
        var d: i64 = -1;
        if c >= 48 && c <= 57 { d = (c - 48) as i64; }
        else if c >= 97 && c <= 102 { d = (c - 87) as i64; }
        else if c >= 65 && c <= 70 { d = (c - 55) as i64; }
        else { out.resize(mark); return 2; }
        if !have_hi {
            hi_val = d;
            have_hi = true;
        } else {
            out.push(((hi_val << 4) | d) as u8);
            have_hi = false;
        }
    }
    if have_hi { out.resize(mark); return 1; }
    return 0;
}
