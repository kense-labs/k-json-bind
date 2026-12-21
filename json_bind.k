namespace json_bind;
import std;
import .internal.tree;
struct Field { name: const u8[:], kind: const u8[:], required: bool, nullable: bool }
struct Bound { present: bool, is_null: bool, start: i64, stop: i64 }
inline fn bind_diagnostic(rc: i64) -> const u8[:] { if rc == 6 { return "type mismatch"; } if rc == 7 { return "required field missing"; } if rc == 8 { return "invalid schema"; } return tree::message(rc); }
fn accepts(kind: const u8[:], c: u8) -> bool {
    if kind == "object" { return c == 123; } if kind == "array" { return c == 91; }
    if kind == "string" { return c == 34; } if kind == "boolean" { return c == 116 || c == 102; }
    return c == 45 || ascii::is_digit(c);
}
fn bind_fields(src: const u8[:], fields: const Field[:], limit: i64, out: Bound[>..]&, path: u8[>..]&, offset: i64&) -> i64 {
    var nodes: tree::Node[>..] = []; var keys = str(""); let rc = tree::parse(src, limit, nodes, keys, path, offset); if rc != 0 { return rc; }
    if nodes[0].kind != 123 { offset = nodes[0].start; return 6; }
    var pending: Bound[>..] = [];
    for f, i in fields {
        offset = i;
        if f.kind != "object" && f.kind != "array" && f.kind != "string" && f.kind != "boolean" && f.kind != "number" { tree::segment(path, f.name); return 8; }
        for j in i { if fields[j].name == f.name { tree::segment(path, f.name); return 8; } }
        let id = tree::find(nodes, keys, 0, nodes.len, f.name);
        if id < 0 {
            if f.required { offset = nodes[0].stop - 1; tree::segment(path, f.name); return 7; }
            pending.push(Bound { present: false, is_null: false, start: -1, stop: -1 }); continue;
        }
        let n = nodes[id]; let nil = n.kind == 110;
        if (nil && !f.nullable) || (!nil && !accepts(f.kind, n.kind)) { offset = n.start; tree::segment(path, f.name); return 6; }
        pending.push(Bound { present: true, is_null: nil, start: n.start, stop: n.stop });
    }
    out.append(pending); offset = src.len; return 0;
}
