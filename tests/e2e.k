import std;
import codec_bencode from "..";
fn main() {
    // bencodepy 0.9.5 encode({b'id':-300,b'title':'茶'.encode(),b'x':[b'\0',42]})
    let s = "d2:idi-300e5:title3:茶1:xl1:\x00i42eee";
    var out: codec_bencode::Entry[>..] = []; var p = 0;
    assert(codec_bencode::parse_dict("de", 1, out, p) == 0 && out.len == 0);
    assert(codec_bencode::parse_dict(s, 2, out, p) == 0 && out.len == 5 && s[out[0].payload..out[0].end_payload] == "-300" && s[out[1].payload..out[1].end_payload] == "茶" && out[4].parent == 2);
    for i in s.len { assert(codec_bencode::parse_dict(s[0..i], 2, out, p) == 1 && p <= i && out.len == 5); }
    assert(codec_bencode::bencode_diagnostic(codec_bencode::parse_dict("d1:ai-0ee", 1, out, p)) == "noncanonical number");
    for bad in ["d1:ai01ee", "d1:a01:xe", "d1:a9223372036854775808:e", "d1:aleee", "d1:xdi2eee"] { assert(codec_bencode::parse_dict(bad, 3, out, p) != 0 && out.len == 5); }
    assert(codec_bencode::parse_dict(s, 2, out, p) == 0 && out[9].parent == 7);
    print("E2E OK");
}
