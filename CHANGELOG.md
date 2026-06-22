# Changelog

## 0.1.0 - 2026-06-22

- 初始化 MoonSatKit 项目结构。
- 添加 Var、Lit、Clause、Cnf、CnfBuilder 等 SAT 基础模型。
- 添加 exactly-one、at-most-one、implication、equivalence 约束编码。
- 添加 Tseitin 风格 and/or 门编码。
- 添加 sequential counter at-most-k 编码。
- 添加 DIMACS CNF 导出、DIMACS CNF 解析和 assignment 导出。
- 添加小型可解释 DPLL 求解器，输出 unit / decision / conflict trace。
- 添加 CnfStats 统计摘要、CLI 演示、测试、设计文档和相关项目差异说明。
- 添加 N 皇后 SAT 编码示例，用于展示组合约束建模能力。
