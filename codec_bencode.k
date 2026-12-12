namespace codec_bencode;
import std;
struct Entry { parent: i64, kind: u8, key: i64, end_key: i64, start: i64, stop: i64, payload: i64, end_payload: i64 }
fn bencode_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "short read"; } if rc == 2 { return "invalid token"; } if rc == 3 { return "noncanonical number"; } if rc == 4 { return "unordered or duplicate key"; } if rc == 5 { return "depth exceeded"; } return "trailing bytes"; }
fn less(a: const u8[:], b: const u8[:]) -> bool {
    for i in a.len { if i >= b.len { return false; } if a[i] != b[i] { return a[i] < b[i]; } } return a.len < b.len;
}
fn bytes_value(s: const u8[:], p: i64&, start: i64&) -> i64 {
    let first = p; var n = 0;
    while p < s.len && ascii::is_digit(s[p]) {
        if p != first && s[first] == 48 { return 3; }
        let d = (s[p] as i64) - 48; if n > 922337203685477580 || (n == 922337203685477580 && d > 7) { return 3; }
        n = n * 10 + d; p += 1;
    }
    if p == s.len { return 1; } if first == p || s[p] != 58 { return 2; } p += 1; start = p;
    if n > s.len - p { return 1; } p += n; return 0;
}
recursive fn collection(s: const u8[:], p: i64&, budget: i64, parent: i64, dict: bool, out: Entry[>..]&) -> i64 {
    if budget <= 0 { return 5; } p += 1; var prev = -1; var end = 0;
    loop {
        if p == s.len { return 1; } if s[p] == 101 { p += 1; return 0; }
        var key = -1; var stop = -1;
        if dict {
            let rc = bytes_value(s, p, key); if rc != 0 { return rc; } stop = p;
            if prev >= 0 && !less(s[prev..end], s[key..stop]) { p = key; return 4; } prev = key; end = stop;
        }
        if p == s.len { return 1; } let tag = s[p]; let start = p; let id = out.len;
        out.push(Entry { parent: parent, kind: tag, key: key, end_key: stop, start: start, stop: 0, payload: 0, end_payload: 0 });
        if tag == 100 || tag == 108 {
            let rc = collection(s, p, budget - 1, id, tag == 100, out); if rc != 0 { return rc; }
            out[id].payload = start + 1; out[id].end_payload = p - 1;
        } else if tag == 105 {
            p += 1; out[id].payload = p; let negative = p < s.len && s[p] == 45; if negative { p += 1; } let first = p;
            while p < s.len && ascii::is_digit(s[p]) { p += 1; }
            if p == s.len { return 1; } if p == first || s[p] != 101 { return 2; }
            if s[first] == 48 && (negative || p > first + 1) { return 3; }
            out[id].end_payload = p; p += 1;
        } else {
            var a = 0; let rc = bytes_value(s, p, a); if rc != 0 { return rc; }
            out[id].kind = 58; out[id].payload = a; out[id].end_payload = p;
        }
        out[id].stop = p;
    }
}
fn parse_dict(s: const u8[:], limit: i64, out: Entry[>..]&, offset: i64&) -> i64 {
    offset = 0; if s.len == 0 { return 1; } if s[0] != 100 { return 2; } if limit > 128 { return 5; }
    var entries: Entry[>..] = []; let rc = collection(s, offset, limit, -1, true, entries); if rc != 0 { return rc; }
    if offset != s.len { return 6; } let base = out.len; for e in entries { var item = e; if item.parent >= 0 { item.parent += base; } out.push(item); } return 0;
}
