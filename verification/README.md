# 有限域契约验证

- 实现提交 `3e023c6f1734b0a749b7d0bf63a8ae1775c169f0`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.bittorrent.org/beps/bep_0003.html 解析字典、列表、字节串和不限位数的整数字面量。按原始字节严格递增检查键，拒绝重复、负零与非最短长度写法。返回值及载荷范围和父索引，深度最多 128。根限字典，不解释上层元数据。
- [独立判据及枚举](model.k) 生成 216 个观察值，期望为真的有 15 个，为假的有 201 个。
- 输入边界为六种有序二进制键两两组合、三档深度与终止符开关，核对排序错误偏移、父级和输出边界。另测 bencodepy 0.9.5 固定向量、所有截断、空记录、非规范整数、长度溢出、未知字段及追加重放。
- 契约文件 SHA-256 为 `08a9b02bc491e705796b6de1c89fa82a58b369e090f41b77d1590661b6c4d41a`。

## 结果

```text
states: 431 generated, 216 distinct, 0 left on queue, depth 2
actions (times enabled): Done=215 Evaluate=215
VERDICT: PASS
states: 433 generated, 217 distinct, 0 left on queue, depth 2
actions (times enabled): Done=216 Evaluate=216
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `return a[i] < b[i]` 改为 `return a[i] > b[i]` 后，第 56 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
