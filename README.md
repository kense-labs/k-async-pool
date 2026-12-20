# k-async-pool

K0143 · 有界任务池 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

最多 64 项的 FIFO 整数任务池，调用方领取后执行异步任务，按编号完成或取消。没有后台线程。

## 架构与安装

公开接口与实现位于 [`async_pool.k`](async_pool.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_pool;`：

```sh
k add kense-labs/k-async-pool --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_pool.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：枚举并发上限 1 到 4 和 0 到 7 个提交，核对首轮调度和重复完成。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
