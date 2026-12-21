# 类型映射接口草案

建议导入名为 `json_bind`。以下为讨论用伪签名，未承诺 K ABI。

```text
bind_fields(src, fields, limit, out, path, offset) -> i64
bind_diagnostic(rc) -> const u8[:]
raw_value(src, bound) -> const u8[:]
as_bool(src, bound, out) -> bool
as_i64(src, bound, out) -> bool
decode_string(src, bound, out) -> bool
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档节点与选项，首个夹具使用「为类型映射构造最小有效文档节点与选项，调用 bind_fields。对照组覆盖对象、数组、空值和 Unicode 键」 |
| 成功 | 返回节点或结构化错误，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。嵌套超限时终止并报告路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
