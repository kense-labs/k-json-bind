# k-json-bind

K0232 · 类型映射 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对根对象按字段声明顺序绑定五类 JSON 值的原始字节范围，区分可选、缺失、允许 null 和类型不符。忽略额外字段，拒绝重复声明与重复键。失败不追加，深度上限 0–128，模式错误偏移为声明序号。不生成静态结构体，不转换数值或递归检查子模式。

## 使用与验证

在消费项目运行 `k add kense-labs/k-json-bind` 和 `k lock`，然后在源码中使用 `import json_bind;`。

[实现](json_bind.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五种声明类型、七种字段状态与必填及可空开关，核对字节范围、缺失与空值标记、错误类别和路径。端到端另测多字段失败不追加、Unicode、重放、重复声明及深度。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
