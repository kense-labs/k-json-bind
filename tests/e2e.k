import std;
import json_bind from "..";
fn main() {
    let schema = [json_bind::Field { name: "中", kind: "array", required: true, nullable: false }, json_bind::Field { name: "x/~", kind: "string", required: false, nullable: true }];
    let src = "{\"x/~\":null,\"\\u4e2d\":[1],\"extra\":0}";
    var out: json_bind::Bound[>..] = []; var p = str(""); var off = 0;
    assert(json_bind::bind_fields(src, schema, 2, out, p, off) == 0 && out.len == 2 && src[out[0].start..out[0].stop] == "[1]" && out[1].is_null);
    assert(json_bind::bind_fields("{\"中\":[],\"x/~\":false}", schema, 2, out, p, off) == 6 && p[..] == "/x~1~0" && out.len == 2);
    assert(json_bind::bind_diagnostic(json_bind::bind_fields(src, schema, 1, out, p, off)) == "depth limit" && p[..] == "/中");
    let dup = [schema[0], schema[0]]; assert(json_bind::bind_fields(src, dup, 2, out, p, off) == 8 && off == 1 && out.len == 2);
    var again: json_bind::Bound[>..] = []; assert(json_bind::bind_fields(src, schema, 2, again, p, off) == 0 && again[0].start == out[0].start);
    let num_schema = [json_bind::Field { name: "n", kind: "number", required: true, nullable: false }, json_bind::Field { name: "opt", kind: "string", required: false, nullable: false }];
    var out2: json_bind::Bound[>..] = [];
    assert(json_bind::bind_fields("{\"n\":42,\"unused\":\"😀\"}", num_schema, 2, out2, p, off) == 0 && out2.len == 2 && !out2[1].present);
    assert(json_bind::bind_fields("{}", num_schema, 2, out2, p, off) == 7);
    print("E2E OK");
}
