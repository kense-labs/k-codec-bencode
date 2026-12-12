import std;
import codec_bencode from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    let keys = ["", "a", "aa", "b", "\x80", "\xff"];
    for i in keys.len { for j in keys.len { for limit in 3 { for final in [true, false] {
        var s = str("d"); format(s, keys[i].len); s.push(58); s.append(keys[i]); s.append("i0e"); format(s, keys[j].len); s.push(58); let second = s.len; s.append(keys[j]); s.append("le"); if final { s.push(101); }
        var out: codec_bencode::Entry[>..] = []; var p = 0; let rc = codec_bencode::parse_dict(s, limit, out, p);
        let valid = i < j && limit == 2 && final;
        let ok = if valid { out.len == 2 && out[1].key == second && out[1].stop == s.len - 1 && p == s.len } else { out.len == 0 && (if limit == 0 { rc == 5 } else if i >= j { rc == 4 && p == second } else if limit == 1 { rc == 5 } else { rc == 1 }) };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
}
