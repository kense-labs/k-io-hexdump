# 有限域契约验证

- 实现提交 `9b9129926603bcccb732862f9897d55661d2f9c4`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为标准十六进制与 ASCII 侧栏视图格式化器，按 1..16 字节行宽输出偏移、双十六进制位与可打印字符映射。
- [独立判据及枚举](model.k) 生成 56 个观察值，期望为真的有 24 个，为假的有 32 个。
- 输入边界为行宽 0..17（抽样边界值）、基础偏移 -1..16 与输入长度 0..10，验证行宽范围、行数与非空输出格式不变式。
- 契约文件 SHA-256 为 `c791b4a3413e6e9e4d8f548f4c46efa8df184c3407de5b5411f1c2697039e8ba`。

## 结果

```text
states: 111 generated, 56 distinct, 0 left on queue, depth 2
actions (times enabled): Done=55 Evaluate=55
VERDICT: PASS
states: 113 generated, 57 distinct, 0 left on queue, depth 2
actions (times enabled): Done=56 Evaluate=56
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if width < 1 || width > 16` 改为 `if width < 1 || width >= 16` 后，第 36 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
