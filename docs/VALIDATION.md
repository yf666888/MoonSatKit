# 验收记录

## 可复现命令

```bash
moon fmt --check
moon check --target all
moon test --target js
moon test --target wasm
moon test --target wasm-gc
moon run --target js cmd/main
moon run --target js cmd/bench
moon info
git diff --check
```

## 2026-07-06 本地结果

- `moon check --target all` 通过，覆盖 Native、JavaScript、Wasm、Wasm-GC 编译。
- 测试总数为 22；Wasm 与 Wasm-GC 执行通过。
- 当前 Windows 环境缺少系统 C 编译器和 `node.exe`，因此 Native 与 JavaScript 在本机未执行。
- GitHub Actions 使用 Ubuntu 与四后端矩阵补足持续验证。
- 基准程序输出确定性结构指标，不把单机耗时包装为跨平台性能结论。

## 冲突核验收不变量

1. 假设不会写回原始 CNF。
2. 无关假设会被剔除。
3. 删除 core 中任意一个文字后，公式恢复可满足。
4. 基础 CNF 已不可满足时，假设 core 为空。
5. 越界变量不会进入求解，而是返回无效报告。
