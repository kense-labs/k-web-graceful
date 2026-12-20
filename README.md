# k-web-graceful

K0460 · 优雅停服 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

优雅停服排空状态机（RUNNING -> DRAINING -> STOPPED）：拒绝新请求、扣减在途请求、强制超时截止判定。

## 架构与安装

根门面 [`web_graceful.k`](web_graceful.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import web_graceful;`：

```sh
k add kense-labs/k-web-graceful --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](web_graceful.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：运行/排空/已停状态、在途请求完成数、停服截止时刻与非法负数输入组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
