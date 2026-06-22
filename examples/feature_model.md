# Feature Model Example

这个例子展示如何用 MoonSatKit 描述一个小型配置约束：

- `feature_a`、`feature_b`、`feature_c` 三选一。
- 如果选择 `feature_a`，必须启用 `gate`。
- `gate` 等价于 `feature_b or feature_c` 的可解释门约束。

运行：

```bash
moon run cmd/main
```

输出包括：

- CNF 统计摘要
- DIMACS CNF
- DPLL trace
- SAT assignment

另一个内置示例是 `encode_n_queens(4)`，可用于验证行、列和对角线约束编码。
