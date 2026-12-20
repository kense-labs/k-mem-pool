# 有限域契约验证

- 实现提交 `d6c5910424ca341eaa53e4da869f135f46577c92`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为定长缓冲复用池，按槽位与代次租借固定块缓冲，检测池耗尽与重复归还错误。
- [独立判据及枚举](model.k) 生成 45 个观察值，期望为真的有 18 个，为假的有 27 个。
- 输入边界为槽位上限 1..4、已借出数量 0..4 及请求长度 0..64 共 60 组租借与归还用例。
- 契约文件 SHA-256 为 `a48ef21f8e30b76681f38366e00874a341c09af38d866dec2cad6d370f91ed00`。

## 结果

```text
states: 89 generated, 45 distinct, 0 left on queue, depth 2
actions (times enabled): Done=44 Evaluate=44
VERDICT: PASS
states: 91 generated, 46 distinct, 0 left on queue, depth 2
actions (times enabled): Done=45 Evaluate=45
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if size <= 0 || size > p.block_size {` 改为 `    if size < 0 || size > p.block_size {` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
