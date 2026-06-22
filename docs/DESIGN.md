# MoonSatKit 设计说明

## 目标

MoonSatKit 的目标不是实现最大规模 SAT 求解性能，而是提供 MoonBit 原生的 SAT 建模、编码、交换和解释能力。

## 模块边界

- `Var` / `Lit` / `Clause` / `Cnf`：SAT 基础数据模型。
- `CnfBuilder`：约束建模入口，负责把常见约束编码成 CNF。
- `DIMACS`：与外部工具交换 CNF 和 assignment。
- `DPLL`：小型可解释求解器，用于测试、教学和小规模验证。
- `CnfStats`：输出变量、子句、文字数量和最大子句长度。
- `encode_n_queens`：展示如何把组合约束问题编码为 SAT。

## 编码策略

`exactly_one` 使用一个 at-least-one 子句加 pairwise at-most-one 子句，适合小规模配置约束。

`at_most_k_sequential` 使用顺序计数器思想，为每个输入位置和计数层创建辅助变量，避免组合爆炸，适合需要更深工作量的 cardinality constraint。

`and_gate` 与 `or_gate` 使用 Tseitin 风格双向约束，将布尔门转换为 CNF，便于后续接入公式编码。

`encode_n_queens` 使用行 exactly-one、列 at-most-one 与对角线互斥子句，展示配置约束之外的组合问题建模方式。

## 求解策略

当前 `solve` 实现小型 DPLL：

1. 反复执行 unit propagation。
2. 检测空子句 conflict。
3. 选择第一个未赋值变量做 decision。
4. 递归尝试 true / false 分支。
5. 输出 assignment 与 trace。

该求解器不是 CDCL，不做 clause learning、VSIDS、restart 或 watched literals。这个限制是有意保留的：项目重点是可解释和后端中立，未来可通过 DIMACS 对接高性能 solver。
