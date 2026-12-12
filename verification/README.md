# 有限域契约验证

- 实现提交 `b679f2e50ed79a66a0fa766b172104d2673e8467`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对根对象按字段声明顺序绑定五类 JSON 值的原始字节范围，区分可选、缺失、允许 null 和类型不符。忽略额外字段，拒绝重复声明与重复键。失败不追加，深度上限 0–128，模式错误偏移为声明序号。不生成静态结构体，不转换数值或递归检查子模式。
- [独立判据及枚举](model.k) 生成 140 个观察值，期望为真的有 40 个，为假的有 100 个。
- 输入边界为五种声明类型、七种字段状态与必填及可空开关，核对字节范围、缺失与空值标记、错误类别和路径。端到端另测多字段失败不追加、Unicode、重放、重复声明及深度。
- 契约文件 SHA-256 为 `1a0af16058c86aeedcffc206f79dbd2776fcc705456a99adae590da4f2d0cc9c`。

## 结果

```text
states: 279 generated, 140 distinct, 0 left on queue, depth 2
actions (times enabled): Done=139 Evaluate=139
VERDICT: PASS
states: 281 generated, 141 distinct, 0 left on queue, depth 2
actions (times enabled): Done=140 Evaluate=140
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if f.required {` 改为 `if !f.required {` 后，第 24 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
