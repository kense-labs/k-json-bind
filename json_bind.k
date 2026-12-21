namespace json_bind;
import std;
import json;
import .internal.tree;
struct Field { name: const u8[:], kind: const u8[:], required: bool, nullable: bool }
struct Bound { present: bool, is_null: bool, start: i64, stop: i64 }
inline fn bind_diagnostic(rc: i64) -> const u8[:] { if rc == 6 { return "type mismatch"; } if rc == 7 { return "required field missing"; } if rc == 8 { return "invalid schema"; } return tree::message(rc); }
inline fn accepts(kind: const u8[:], c: u8) -> bool {
    if kind.len == 0 { return false; }
    let k0 = kind[0];
    if k0 == 111 { return c == 123; }
    if k0 == 97 { return c == 91; }
    if k0 == 115 { return c == 34; }
    if k0 == 98 { return c == 116 || c == 102; }
    return c == 45 || (c >= 48 && c <= 57);
}
inline fn raw_value(src: const u8[:], bound: Bound) -> const u8[:] {
    if !bound.present || bound.is_null || bound.start < 0 || bound.stop < bound.start || bound.stop > src.len { return ""; }
    return src[bound.start..bound.stop];
}
inline fn as_bool(src: const u8[:], bound: Bound, out: bool&) -> bool {
    if !bound.present || bound.is_null || bound.start < 0 || bound.stop > src.len { return false; }
    let len = bound.stop - bound.start;
    if len == 4 && src[bound.start..bound.stop] == "true" { out = true; return true; }
    if len == 5 && src[bound.start..bound.stop] == "false" { out = false; return true; }
    return false;
}
fn as_i64(src: const u8[:], bound: Bound, out: i64&) -> bool {
    if !bound.present || bound.is_null || bound.start < 0 || bound.stop <= bound.start || bound.stop > src.len { return false; }
    var i = bound.start;
    var neg = false;
    if src[i] == 45 { neg = true; i += 1; }
    if i >= bound.stop { return false; }
    let limit: u64 = if neg { 9223372036854775808 } else { 9223372036854775807 };
    var acc: u64 = 0;
    while i < bound.stop {
        let c = src[i];
        if c < 48 || c > 57 { return false; }
        let d: u64 = c - 48;
        if acc > (limit - d) / 10 { return false; }
        acc = acc * 10 + d;
        i += 1;
    }
    if neg {
        if acc == 9223372036854775808 { out = -9223372036854775807 - 1; } else { out = -(acc as i64); }
    } else {
        out = acc as i64;
    }
    return true;
}
fn decode_string(src: const u8[:], bound: Bound, out: u8[>..]&) -> bool {
    if !bound.present || bound.is_null || bound.start < 0 || bound.stop < bound.start + 2 || bound.stop > src.len { return false; }
    if src[bound.start] != 34 || src[bound.stop - 1] != 34 { return false; }
    let end, escaped = json::scan_string(src, bound.start + 1);
    if end != bound.stop - 1 { return false; }
    if escaped {
        let _, ok = json::decode_string(src, bound.start + 1, end, out);
        return ok;
    }
    out.append(src[bound.start + 1..end]);
    return true;
}
fn bind_fields(src: const u8[:], fields: const Field[:], limit: i64, out: Bound[>..]&, path: u8[>..]&, offset: i64&) -> i64 {
    var nodes: tree::Node[>..] = []; var keys = str(""); let rc = tree::parse(src, limit, nodes, keys, path, offset); if rc != 0 { return rc; }
    if nodes[0].kind != 123 { offset = nodes[0].start; return 6; }
    let saved_out = out.len;
    for f, i in fields {
        offset = i;
        if f.kind != "object" && f.kind != "array" && f.kind != "string" && f.kind != "boolean" && f.kind != "number" { while out.len > saved_out { out.pop(); } tree::segment(path, f.name); return 8; }
        for j in i { if fields[j].name == f.name { while out.len > saved_out { out.pop(); } tree::segment(path, f.name); return 8; } }
        let id = tree::find(nodes, keys, 0, nodes.len, f.name);
        if id < 0 {
            if f.required { while out.len > saved_out { out.pop(); } offset = nodes[0].stop - 1; tree::segment(path, f.name); return 7; }
            out.push(Bound { present: false, is_null: false, start: -1, stop: -1 }); continue;
        }
        let n = nodes[id]; let nil = n.kind == 110;
        if (nil && !f.nullable) || (!nil && !accepts(f.kind, n.kind)) { while out.len > saved_out { out.pop(); } offset = n.start; tree::segment(path, f.name); return 6; }
        out.push(Bound { present: true, is_null: nil, start: n.start, stop: n.stop });
    }
    offset = src.len; return 0;
}
