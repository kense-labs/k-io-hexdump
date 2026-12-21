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
