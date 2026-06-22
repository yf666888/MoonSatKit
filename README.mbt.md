# MoonSatKit

MoonSatKit 是一个面向 MoonBit 的 SAT 建模、CNF 编码、DIMACS 交换与可解释 DPLL 工具库。

项目不定位为和现有 CDCL SAT solver 重复竞争，而是聚焦后端中立的约束建模层：用 MoonBit 原生结构描述变量、文字、子句、CNF、exactly-one / at-most-one / implication 等常用约束，导出 DIMACS，并提供小型 DPLL 求解和 Trace，方便编译器、配置求解、依赖约束、形式化验证教学和 SAT 用例生成。

## 当前能力

- SAT 基础模型：`Var`、`Lit`、`Clause`、`Cnf`
- DIMACS CNF 导出
- DIMACS CNF 解析和 assignment 导出
- 约束编码：at least one、at most one、exactly one、implication、equivalence
- 顺序计数器：`at_most_k_sequential`
- Tseitin 风格门编码：`and_gate`、`or_gate`
- 组合问题编码：`encode_n_queens`
- 可解释小型 DPLL：输出 SAT / UNSAT、assignment 与 trace
- Trace：记录 unit propagation、decision、conflict
- CnfStats：统计变量、子句、文字数量和最大子句长度
- 后端中立：核心库不依赖 Native IO、浏览器、文件系统或外部 solver

## 与已有项目的关系

MoonBit 社区已有 `AdUhTkJm/sat-solver`，它是支持 DIMACS 的 CDCL SAT 求解器，且公开说明中标注只能在 native 后端使用。

MoonSatKit 避开这个方向：它不主打高性能 CDCL，而是做“建模与编码工具箱 + 可解释教学型 DPLL”。目标是让上层项目能够生成 CNF、解释约束、导出 DIMACS、做小规模求解和测试，而不是替代成熟 SAT solver。

## 快速开始

```bash
moon test
moon run cmd/main
```

```moonbit nocheck
let builder = @moonsatkit.CnfBuilder::new()
let a = builder.new_var("a")
let b = builder.new_var("b")
builder.exactly_one([a, b])
let result = @moonsatkit.solve(builder.cnf())
```

N 皇后示例：

```moonbit nocheck
///|
let cnf = @moonsatkit.encode_n_queens(4)

///|
let result = @moonsatkit.solve(cnf)
```

## 文档

- [设计说明](docs/DESIGN.md)
- [相关项目差异说明](docs/RELATED_WORK.md)
- [公开开发跟踪](docs/TRACKING.md)
