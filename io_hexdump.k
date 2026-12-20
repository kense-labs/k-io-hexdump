namespace io_hexdump;
import std;
import .internal.io_hexdump_core;

struct DumpStats {
    lines: i64 = 0,
    bytes: i64 = 0,
}

fn hexdump_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "row width must be 1..16"; }
    return "negative base offset";
}

fn format_bytes(data: const u8[:], width: i64, base_offset: i64, out: u8[>..]&, stats: DumpStats&) -> i64 {
    stats = DumpStats { .. };
    if width < 1 || width > 16 {
        return 1;
    }
    if base_offset < 0 {
        return 2;
    }
    var pos: i64 = 0;
    while pos < data.len {
        let rem = data.len - pos;
        let take = if rem < width { rem } else { width };
        io_hexdump_core::push_hex_u32(base_offset + pos, out);
        out.append(": ");
        for i in width {
            if i < take {
                io_hexdump_core::push_hex_byte(data[pos + i], out);
            } else {
                out.append("  ");
            }
            out.push(32);
        }
        out.push(124);
        for i in take {
            out.push(io_hexdump_core::ascii_or_dot(data[pos + i]));
        }
        out.push(124);
        out.push(10);
        pos += take;
        stats.lines += 1;
    }
    stats.bytes = data.len;
    return 0;
}
