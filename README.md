# k-json-bind

K0232 · 类型映射 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对根对象按字段声明顺序绑定五类 JSON 值的原始字节范围，区分可选、缺失、允许 null 和类型不符。忽略额外字段，拒绝重复声明与重复键。失败不追加，深度上限 0–128，模式错误偏移为声明序号。不生成静态结构体，不转换数值或递归检查子模式。

## 架构与安装

根门面 [`json_bind.k`](json_bind.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import json_bind;`：

```sh
k add kense-labs/k-json-bind --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](json_bind.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五种声明类型、七种字段状态与必填及可空开关，核对字节范围、缺失与空值标记、错误类别和路径。端到端另测多字段失败不追加、Unicode、重放、重复声明及深度。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
