# 相关项目差异说明

本文件用于说明 MoonSatKit 与 MoonBit 社区已有 SAT 项目的关系。

## 社区已有项目

Mooncakes 上已有 `AdUhTkJm/sat-solver`。其公开说明显示该项目是一个 SAT 求解器，使用 CDCL 算法求解布尔可满足性问题，支持 DIMACS CNF 解析，也支持手动指定变量和添加子句；页面同时说明它只能在 native 后端使用。

## MoonSatKit 的差异

MoonSatKit 不定位为高性能 CDCL 求解器，也不试图替代已有 `sat-solver`。本项目的定位是后端中立的 SAT 建模、CNF 编码、DIMACS 交换与可解释小型 DPLL 工具库。

核心差异：

- 建模优先：提供 `CnfBuilder`、`exactly_one`、`at_most_k_sequential`、`implies`、`equivalent`、`and_gate`、`or_gate` 等编码接口。
- 可解释优先：`solve` 返回 `trace`，记录 unit propagation、decision、conflict 和 satisfied。
- 后端中立：核心库不依赖文件系统、Native IO 或外部 solver，适合 JS、Wasm、Native 多后端复用。
- 交换格式：既能导出 DIMACS，也能解析小型 DIMACS CNF，并能输出 assignment DIMACS。
- 教学与测试友好：保留小型 DPLL，便于教学、约束建模验证、CNF 用例生成和外部 solver 对照。

## 独立价值

MoonSatKit 更像 SAT 生态中的“前端建模与调试层”：上层项目可以用它生成 CNF、解释约束、做小规模正确性验证，再把 DIMACS 交给外部高性能 solver。这个方向与已有 CDCL 求解器互补，而不是重复。
