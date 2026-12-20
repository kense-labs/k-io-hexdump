import std;
import io_hexdump from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let src:    const u8[:] = "0123456789abcdef";
    let widths: i64[6]      = [0, 1, 4, 8, 16, 17];
    let offs:   i64[2]      = [-1, 0];
    let lens:   i64[4]      = [0, 1, 5, 16];
    for wi in 6 {
        for oi in 2 {
            for li in 4 {
                let w = widths[wi];
                let off = offs[oi];
                let n = lens[li];
                let want = w >= 1 && w <= 16 && off >= 0;
                var out: u8[>..] = [];
                var st = io_hexdump::DumpStats { .. };
                let rc = io_hexdump::format_bytes(src[0..n], w, off, out, st);
                var ok = true;
                if want {
                    let exp_lines = if n == 0 { 0 } else { (n + w - 1) / w };
                    if rc != 0 || st.lines != exp_lines || st.bytes != n { ok = false; }
                    if n == 0 && out.len != 0 { ok = false; }
                    if n > 0 && (out.len == 0 || out[out.len - 1] != 10) { ok = false; }
                } else {
                    if rc == 0 || out.len != 0 || st.lines != 0 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
}
