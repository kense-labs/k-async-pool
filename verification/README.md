# 有限域契约验证

- 实现提交 `d1f95e27e9cc57c81ea8f7381f2946c57b3bf0a4`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为最多 64 项的 FIFO 整数任务池，调用方领取后执行异步任务，按编号完成或取消。没有后台线程。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 60 个，为假的有 196 个。
- 输入边界为枚举并发上限 1 到 4 和 0 到 7 个提交，核对首轮调度和重复完成。
- 契约文件 SHA-256 为 `f6f254b5b9e6ebde0f9872a48972a20abdd8a12f804fb5cc6f4034f2a8a2d7c0`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if p.active >= p.limit { return -1; }` 改为 `    if p.active > p.limit { return -1; }` 后，第 17 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
