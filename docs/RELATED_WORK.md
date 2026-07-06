# 与社区项目的差异

Mooncakes 已有 `AdUhTkJm/sat-solver`，其定位是使用 CDCL 算法求解 SAT，并支持 DIMACS CNF。MoonSatKit 不宣称替代该项目，也不把小型 DPLL 包装成高性能工业求解器。

MoonSatKit 聚焦求解器前面的建模与诊断层：

| 维度 | MoonSatKit | 已有 sat-solver |
| --- | --- | --- |
| 主要目标 | 建模、临时假设、冲突解释 | CDCL 求解 |
| 约束编码 | exactly-one、顺序计数器、逻辑门 | 以 CNF 求解为主 |
| 冲突诊断 | 确定性 deletion-minimal assumption core | 非本项目公开定位 |
| 后端 | Native、JS、Wasm、Wasm-GC | 以项目公开说明为准 |
| 互操作 | DIMACS 导入导出 | DIMACS 解析 |

典型组合方式是：上层使用 MoonSatKit 构建规则、验证小规模模型并解释冲突；规模增大后，将 DIMACS 交给专用 CDCL 求解器。两者是互补关系。

## 创新点的可验证边界

假设求解不会修改原始 CNF，因此同一个产品模型可以处理多次用户选择。冲突核算法按稳定顺序逐项删除假设，结果可复现；测试还会逐项移除 core 中的文字，确认剩余公式可满足。这里保证的是 inclusion-minimal，而非计算复杂度更高的 minimum-cardinality core。
