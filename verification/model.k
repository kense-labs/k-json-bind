import std;
import json_bind from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    let types = ["array", "object", "number", "boolean", "string"];
    let values = ["[]", "{}", "-1", "false", "\"中\"", "null", ""];
    for i in types.len { for j in values.len { for required in [true, false] { for nullable in [true, false] {
        let schema = [json_bind::Field { name: "a", kind: types[i], required: required, nullable: nullable }];
        var src = str("{"); if j != 6 { src.append("\"a\":"); src.append(values[j]); } src.push(125);
        var out: json_bind::Bound[>..] = []; var p = str(""); var off = 0;
        let rc = json_bind::bind_fields(src, schema, 2, out, p, off);
        let valid = i == j || (j == 5 && nullable) || (j == 6 && !required);
        var ok = if valid { out.len == 1 && out[0].present == (j != 6) && out[0].is_null == (j == 5) && (if j == 6 { out[0].start == -1 } else { out[0].start == 5 && out[0].stop == src.len - 1 }) } else { out.len == 0 && p[..] == "/a" && rc == (if j == 6 { 7 } else { 6 }) };
        if valid && ok && j < 5 {
            ok = ok && json_bind::raw_value(src, out[0]) == values[j];
            if j == 2 { var iv: i64 = 0; ok = ok && json_bind::as_i64(src, out[0], iv) && iv == -1; }
            else if j == 3 { var bv = true; ok = ok && json_bind::as_bool(src, out[0], bv) && !bv; }
            else if j == 4 { var sb = str(""); ok = ok && json_bind::decode_string(src, out[0], sb) && sb[..] == "中"; }
        }
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
}
