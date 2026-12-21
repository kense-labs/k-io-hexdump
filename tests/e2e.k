import std;
import io_hexdump from "..";

fn main() {
    var out: u8[>..] = [];
    var st = io_hexdump::DumpStats { .. };
    var sample: u8[>..] = [];
    sample.append("Hi");
    sample.push(0);
    sample.push(127);
    // 01: valid 4-byte row dump
    assert(io_hexdump::format_bytes(sample[..], 4, 0, out, st) == 0);
    assert(st.lines == 1 && st.bytes == 4);
    assert(out[..] == "00000000: 48 69 00 7f |Hi..|\n");

    // 02: width out of range & negative offset
    var out2: u8[>..] = [];
    let rc_w = io_hexdump::format_bytes(sample[..], 17, 0, out2, st);
    assert(rc_w == 1 && io_hexdump::hexdump_diagnostic(rc_w) == "row width must be 1..16");
    let rc_o = io_hexdump::format_bytes(sample[..], 16, -1, out2, st);
    assert(rc_o == 2 && io_hexdump::hexdump_diagnostic(rc_o) == "negative base offset");

    // 03: empty input produces 0 lines
    var out3: u8[>..] = [];
    assert(io_hexdump::format_bytes("", 16, 16, out3, st) == 0 && st.lines == 0 && out3.len == 0);

    // 04: partial last row pads missing hex columns
    var out4: u8[>..] = [];
    assert(io_hexdump::format_bytes("Hi", 4, 0, out4, st) == 0 && st.lines == 1 && st.bytes == 2);
    assert(out4[..] == "00000000: 48 69       |Hi|\n");
    assert(io_hexdump::hexdump_diagnostic(0) == "ok");

    // 05: line_count, encode_hex, decode_hex, format_compact
    assert(io_hexdump::line_count(0, 16) == 0 && io_hexdump::line_count(17, 16) == 2 && io_hexdump::line_count(5, 0) == -1);
    var hx: u8[>..] = [];
    io_hexdump::encode_hex("Hi", false, hx);
    assert(hx[..] == "4869");
    var hx_up: u8[>..] = [];
    io_hexdump::encode_hex("\xab\xcd", true, hx_up);
    assert(hx_up[..] == "ABCD");
    var cmp: u8[>..] = [];
    io_hexdump::format_compact("Hi", ':', cmp);
    assert(cmp[..] == "48:69");
    var dec: u8[>..] = [];
    assert(io_hexdump::decode_hex("48 69\n", dec) == 0 && dec[..] == "Hi");
    assert(io_hexdump::decode_hex("486", dec) == 1);
    assert(io_hexdump::decode_hex("48zz", dec) == 2);
    print("E2E OK");
}
