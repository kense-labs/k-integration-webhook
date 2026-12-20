# k-integration-webhook

K0583 · 回调事件分发 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

回调事件签名校验与分发器：强制 HTTPS 端点、时间窗防重放、签名匹配、事件 ID 去重及 429 限流重试时间返回。

## 架构与安装

根门面 [`integration_webhook.k`](integration_webhook.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import integration_webhook;`：

```sh
k add kense-labs/k-integration-webhook --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](integration_webhook.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：端点协议、签名匹配、时间戳重放窗口、重复事件与 HTTP 429 限流响应组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
