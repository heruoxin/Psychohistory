# 地球文明五十年形式化编年史预测（2027–2077）
## Formal Psychohistory of Earth Civilization under the AI Transition

本仓库包含针对 **2027–2077 年（50 年时间跨度）** 地球文明在人工智能浪潮下结构性相变的完整多模型协作研究、经验数据集、灰犀牛与黑天鹅随机过程建模、**Lean 4 形式化验证定理库**、蒙特卡洛 60% 置信区间（`[P20, P80]`）数值模拟引擎，以及最终的架构总纲与可读编年史文献。

### 核心产物导航

1. **最终可读主编年史（中文长卷）**：[`CHRONICLE_2027_2077_CN.md`](./CHRONICLE_2027_2077_CN.md)
2. **详细文档架构与方法论总纲**：[`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md)
3. **研究宪章与形式化规范**：[`CHARTER.md`](./CHARTER.md)
4. **经验基线与文献数据库（2012–2026）**：[`data/`](./data/) & [`docs/01_EMPIRICAL_BASELINE_2026.md`](./docs/01_EMPIRICAL_BASELINE_2026.md)
5. **黑天鹅与灰犀牛概率故障树**：[`docs/02_SHOCK_TAXONOMY_BAYESIAN.md`](./docs/02_SHOCK_TAXONOMY_BAYESIAN.md)
6. **文明动力学公理系统**：[`docs/03_AXIOMATIC_SYSTEM.md`](./docs/03_AXIOMATIC_SYSTEM.md)
7. **三大演化分支对比与 60% 置信区间矩阵**：[`docs/04_REGIME_TRAJECTORIES.md`](./docs/04_REGIME_TRAJECTORIES.md)
8. **旧人类—AI—新人类三元博弈与生命形态专论**：[`docs/05_TRIPARTITE_ONTOLOGY.md`](./docs/05_TRIPARTITE_ONTOLOGY.md)
9. **多模型会商与红蓝军压力测试档案**：[`debates/`](./debates/) & [`docs/06_COUNCIL_SYNTHESIS.md`](./docs/06_COUNCIL_SYNTHESIS.md)
10. **Lean 4 形式化验证推理代码库（零 `sorry`）**：[`lean/`](./lean/)
11. **随机动力学与蒙特卡洛 60% 置信区间校准引擎**：[`sim/`](./sim/)
12. **Git 完整演进审计与定理溯源矩阵**：[`docs/07_GIT_PROVENANCE_AND_AUDIT.md`](./docs/07_GIT_PROVENANCE_AND_AUDIT.md)

### 形式化验证复现命令

```bash
# 1. 验证 Lean 4 形式化定理库（确保 0 sorry, 0 error）
cd lean && ~/.elan/bin/lake build

# 2. 运行蒙特卡洛随机动力学模拟与 60% 置信区间导出
cd ../sim && python3 run_monte_carlo.py && python3 export_lean_certificates.py
```
