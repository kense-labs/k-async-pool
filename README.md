# k-async-pool

K 语言的有界任务池库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

最多 64 项的 FIFO 整数任务池，调用方领取后执行异步任务，按编号完成或取消。没有后台线程。

## 使用

```k
import async_pool from "kense-labs/k-async-pool@main";
```

[实际接口](async_pool.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为枚举并发上限 1 到 4 和 0 到 7 个提交，核对首轮调度和重复完成。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
