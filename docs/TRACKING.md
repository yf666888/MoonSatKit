# 公开开发跟踪

MoonSatKit 按公开仓库持续开发方式推进，核心证据包括提交记录、Issue、Pull Request、CHANGELOG、ROADMAP、CI 和设计文档。

## 当前提交主题

- 项目骨架与元信息
- SAT 基础模型
- CNF Builder
- 常见约束编码
- 顺序计数器 at-most-k
- Tseitin 风格 and/or 门编码
- DIMACS 导入导出
- 可解释 DPLL 求解
- N 皇后 SAT 编码
- CLI 演示
- 相关项目差异说明

## 后续工单建议

1. 支持 Tseitin 公式 AST。
2. 支持 pseudo-Boolean 编码。
3. 增加 Sudoku / graph coloring 示例。
4. 增加 watched literals 教学实现。
5. 增加与外部 solver 的 DIMACS 对照脚本。

## 合并请求建议

- `feat/formula-ast`
- `feat/pb-encoder`
- `example/n-queens`
- `docs/external-solver`
