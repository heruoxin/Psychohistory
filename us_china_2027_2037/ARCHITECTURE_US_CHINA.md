# 中美 AI 产业十年竞争（2027–2037）专项研究：形式化推理体系、半年度随机孪生与文档架构总纲

**文档编号**：`FH-USCN-ARCH-2027-2037`  
**专项代号**：`FutureHistory-USChina-2027-2037`（嵌套于 `FutureHistory-2027-2077` 全球五十年文明动力学主框架）  
**时间网格与基准截点**：$t_0 = 2026\text{-}12\text{-}30$ ｜ 半年度步长 $\Delta t = 0.5\text{ yr}$，共 `23` 个截面（`2026H2` 基准至 `2037H2` 终局）  
**核心置信口径**：中心 60% 置信区间 `[P20, P80]` + 中位数 `P50`（含 `[P10, P90]` 外翼与四大终局相区 `10,000 Bps` 精确分割）  
**工具链与数值引擎**：`leanprover/lean4:v4.37.1`（零 Mathlib、零 `sorry`、零裸 `axiom`、零 `native_decide`）× Python 3.12 / NumPy 向量化高斯 Copula + Hawkes–Markov 引擎（`130,000` 轨，`SEED = 20272037`）  
**上游总纲互锁**：[ARCHITECTURE.md](file:///home/antigravity/future-history/docs/ARCHITECTURE.md)、[CHARTER.md](file:///home/antigravity/future-history/CHARTER.md)、[01_EMPIRICAL_BASELINE_2026.md](file:///home/antigravity/future-history/docs/01_EMPIRICAL_BASELINE_2026.md)、[03_AXIOMATIC_SYSTEM.md](file:///home/antigravity/future-history/docs/03_AXIOMATIC_SYSTEM.md)、[rt2_regional_6blocs_and_blindspots.md](file:///home/antigravity/future-history/debates/wave5_redteam/rt2_regional_6blocs_and_blindspots.md)

> [!IMPORTANT]
> **专项架构元宣言：以“六层正交错配 + 双死区动力学 + 内核机检证书”终结线性追赶叙事**  
> 本专项并非脱离地球文明总体演进的孤立双边国别报告，而是将全球五十年主框架（`FutureHistory-2027-2077`）的首十年闸口（`2026H2–2037H2`）在时间分辨率上加密 `2×`（$\Delta t = 1.0\text{ yr} \to 0.5\text{ yr}$）、在空间与产业链分辨率上拆解为**中美六层非对称产业栈（`L1–L6`）与第三方摇摆市场三元生态**的高倍率显微镜。从 `48` 项双边实证先验（`UC01–UC48`）与 `16` 组跨层先验相关（`COR-01..16`）出发，经非对称子博弈精炼均衡（SPE）与 `12` 节点双边 Hawkes 冲击矩阵推演，在 Lean 4.37.1 原生内核中证得 `USChinaCompetition.lean` 八大博弈动力学定理，再由 `130,000` 轨半年度耦合蒙特卡洛导出 `us_cn_ci60_2027_2037.json`，最终经 `export_us_cn_lean_certs.py` 自动编译为 `USChinaChronicleProofs.lean` 全部 `23` 个半年度截面的 `by decide` 机器证书并汇总为上下两卷可读编年史。

---

## 第一章：嵌套于全球五十年 `FutureHistory` 公理体系的双尺度架构

### 1.1 全球五十年主流形（`2027–2077`）与中美首十年子流形（`2026H2–2037H2`）的嵌入契约

在主库 [ARCHITECTURE.md](file:///home/antigravity/future-history/docs/ARCHITECTURE.md) 定义的四阶反文学化推理架构中，2027–2037 年是决定人类文明进入哪一条中长期轨道的**佩雷斯安装期总闸口**。专项子系统通过三大数学接口无缝嵌入全球主模型，严禁任何跨尺度参数漂移：

1. **顶层模态与宏观边界同源（Global-to-Bilateral Boundary Coupling）**：
   - **三模态对数池先验与马尔可夫漂移对齐**：`2026H2` 初始模态权重锚定主库 `RC07` 对数意见池 `(0.2472, 0.4542, 0.2986)` 及外层 `Dirichlet(6.724, 12.352, 8.120)`；在半年度残余马尔可夫矩阵与双边冲击激发联合驱动下，停滞模态 $\mathcal{R}_S$ 于 **`2032H2` 达到十年唯一全局峰值 `36.27%`（`3627 Bps`）**，与主库 [Regimes.lean](file:///home/antigravity/future-history/lean/FutureHistory/Regimes.lean) `perez_2032_unique_global_peak` 及 [ChronicleProofs.lean](file:///home/antigravity/future-history/lean/FutureHistory/ChronicleProofs.lean#L740-L750) `perez_peak_and_post2032_dc_elec_monotone` 完全锁相。
   - **全球劳动份额与主权债双楔同源**：专项背景层直接继承 `RC02` 全球/美国劳动收入份额 $s_L(2026\text{H2}) = 52.80\%$（`5280 Bps`）的单调下行通道（`2032H2` `50.30%` $\to$ `2037H2` `48.06%`）以及 `RC03` 美国 CBO 公众持有主权债比 $d_{B,\text{US}}(2026\text{H2}) = 100.6\%$（`10060 Bps`）在 $\mathcal{R}_E$ 模态下的欧拉—税基双楔加速压力（Pure $\mathcal{R}_E$ `2037H2` 升至 `128.08%` vs Pure $\mathcal{R}_S$ `92.88%`）。
2. **区域六板块到双极+摇摆场的空间细化（Bloc Refinement）**：
   - 将 [RegionalDivergence.lean](file:///home/antigravity/future-history/lean/FutureHistory/RegionalDivergence.lean) 中的**板块 ① 北美（`NorthAmerica`）**与**板块 ② 东亚（`EastAsia`）**精细解构为主权级的美国栈（`US`）与中国栈（`CN`），同时将**板块 ③ 欧洲、板块 ④ 印太东盟、板块 ⑤ 海湾与拉美非洲**关于数字基建站队的博弈聚合为**第三方摇摆市场三元单纯形**（美栈独享 / 中栈独享 / 双栈多归属 `Multi-Homing`）。
3. **十六条文明公理在双边产业博弈中的投影**：
   - 公理 $\mathcal{A}_1$（兰道尔热力学与杰文斯反弹 $\varepsilon_D > 1$）与 $\mathcal{A}_2$（三重时间常数失配：`60.8` 个月电网排队 $\tau_{\text{ind}}$ vs `10` 个月算力倍增）直接塑造**中美双死区十年竞速**；
   - 公理 $\mathcal{A}_3$（串联供应链单点脆弱性 $\text{HHI}_{\text{EUV}} = 10000$、台海晶圆占比 `>75%`、中国烧结钕铁硼占比 `9400 Bps`）塑造**出口管制 J-曲线悖论**、**重稀土对等反制**与**台海相互硅威慑（MSAD）**；
   - 公理 $\mathcal{A}_5\text{–}\mathcal{A}_7$（任务替代、资本逃逸与双楔财政）与 $\mathcal{A}_{14}$（硅基 `L–W–S` 生态分化）共同支配**中国开源 `W` 物种商品化挤压美国闭源 `L` 物种 API 毛利与五大云佩雷斯折旧现金流凹谷**。

### 1.2 跨层核心常数单一真值对齐账本（Global ↔ US-China SSOT Invariants）

| 锚点代号 | 物理/经济含义 | 主库全局真值 (`docs/01`, `lean/`) | 中美专项真值 (`us_china_2027_2037/`) | 形式化绑定位置 |
| :---: | :--- | :---: | :---: | :--- |
| **`SSOT-01`** | 2026 顶层三模态对数意见池先验 | `(2472, 4542, 2986) Bps` | `2026H2` 抽样均值 `(2473, 4538, 2989) Bps` | [`witness_regime_conditional_2027_2037`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L854-L862) |
| **`SSOT-02`** | `RC01` 全球在役算力与美中物理坐落 | 全球 `44.0M H100e`（`73.9% / 9.7%`） | 美 `32.52M` vs 中 `4.27M`（初始比 `7.65x`） | [`cert2026H2`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L316-L326) (`3253 / 427 / 76547`) |
| **`SSOT-03`** | 美国公网并网排队中位周期 $\tau_{\text{grid,US}}$ | `E09 = 60.8 mo` (`tauIndMonths_x10 = 608`) | `UC05` `[42, 56, 74] mo` vs 中 `UC06` `15 mo` | [`witness_dual_deadzone_2027_2035`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L564-L572) |
| **`SSOT-04`** | 烧结钕铁硼永磁份额与人形机 BOM 剪刀差 | 东亚 `9400 Bps` / 北美 `200 Bps` | 中 `94%` 磁体、BOM `$46k` vs 美去中化 `$131k` | [`witness_six_layer_2027_decoupling`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L141-L150) |
| **`SSOT-05`** | `M47` 美超大规模云商 2026 年化 CapEx | `$780B/yr` (`[$725B, $835B]`) | `UC41` `$780B` vs 中 `UC42` `$139B` + 国资基金 | [`perezOpenSqueeze2030`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L211-L223) |
| **`SSOT-06`** | `RC02 / RC03` 劳动份额与美公众持有债比 | `s_L = 5280 Bps`, `d_B = 10060 Bps` | `2026H2` `s_L = 5280 Bps`, `d_B = 10060 Bps` | [`cert2026H2`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L316-L318) |
| **`SSOT-07`** | 佩雷斯安装期全局唯一停滞瓶颈峰 | `2032` 年度唯一峰值 (`Regimes.lean`) | **`2032H2`** 半年度严格唯一全局最大值 `3627 Bps` | [`perez_2032h2_stagnation_peak_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L690-L704) |

### 1.3 专项子目录拓扑与四阶推理闭环流水线

```text
/home/antigravity/future-history/
├── lean/FutureHistory/                              # 【与全球 12 模块共享零 Mathlib 原生 Lean 4.37.1 内核】
│   ├── USChinaCompetition.lean          (994 行)    # 中美六层栈博弈、开源挤压、电光平价、J-曲线、双死区等八大演绎定理
│   └── USChinaChronicleProofs.lean      (867 行)    # 自动生成的 23 半年度证书、四相区划分、可靠性定理与七大演化主定理
└── us_china_2027_2037/                              # 【中美十年竞争专项工程主目录】
    ├── ARCHITECTURE_US_CHINA.md         [本总纲]     # 双尺度嵌入规范、六层数据流、证明树、130k 引擎规格与溯源总表
    ├── US_CHINA_AI_CHRONICLE_2027_2037_CN.md [总卷] # 由 parts/ 上下两卷无缝拼接的十年逐半年可读编年史总交付长卷
    ├── data/
    │   └── us_cn_2026_stack_baseline.md (599 行)    # 六层产业栈 2026 年底实证家底、UC01–UC48 先验表与 COR-01..16 矩阵
    ├── debates/
    │   └── us_cn_asymmetric_game_and_shocks.md(729行)# 非对称动态博弈 SPE 方程、GR-UC1..6 + BS-UC1..6 十二节点故障树
    ├── parts/
    │   ├── part1_2026_2031.md         [上卷分册]     # 序章、八大定理导读、三平行宇宙与 2027H1–2031H2 上半场编年史
    │   └── part2_2032_2037_endgame.md [下卷分册]     # 2032H1–2037H2 下半场编年史、六层终局复盘、四相区与战略剧本
    └── sim/
        ├── us_cn_model.py             (1,266 行)    # 48×48 马尔可夫森林高斯 Copula + 12 节点 Hawkes + 六层动力学内核
        ├── run_us_china_mc.py           (925 行)    # 130,000 轨运行器、守恒硬断言、分位数合成与 Markdown 报表生成器
        ├── export_us_cn_lean_certs.py   (930 行)    # JSON -> Hamilton 单纯形整数化 -> USChinaChronicleProofs.lean 生成器
        └── outputs/
            ├── us_cn_ci60_2027_2037.json(27,874 行) # 单一机读真值包：23 截面 × 42 指标五分位、12 冲击分布、4 相区矩阵
            ├── us_cn_semiannual_ci60.csv (3,865 行) # 扁平化半年度时间序列（含 mixture 与 pure R_S / R_L / R_E）
            └── us_cn_simulation_report.md  (527 行) # 半年度 60% 置信区间全景数值总表与四模态对照审计报告
```

```mermaid
flowchart TD
    subgraph G["全球五十年主框架 (FutureHistory 2027-2077)"]
        G1["docs/01-06 + calibrated_priors_2026.json (RC01-RC07 / 对数池 2472-4542-2986)"]
        G2["Basic.lean + Axioms.lean + Regimes.lean + StochasticCI.lean + RegionalDivergence.lean"]
    end

    subgraph E1["专项第一阶: 六层实证家底 (t0 = 2026-12-30)"]
        D1["us_cn_2026_stack_baseline.md (L1-L6 实证对账 + UC01..UC48 + COR-01..16)"]
    end

    subgraph E2["专项第二阶: 非对称博弈与双边冲击网络"]
        B1["us_cn_asymmetric_game_and_shocks.md (Open-W vs Compute Umbrella + GR-UC1..6 + BS-UC1..6)"]
    end

    subgraph E3["专项第三阶: Lean 4.37.1 演绎与半年度证书闭环"]
        L1["USChinaCompetition.lean (994行: 八大博弈动力学定理 + master_synthesis)"]
        L2["USChinaChronicleProofs.lean (867行: 23截面证书 + checkUSChinaCertValid_sound + 七大主定理)"]
    end

    subgraph E4["专项第四阶: 130,000 轨半年度随机动力学与编年史"]
        S1["us_cn_model.py + run_us_china_mc.py (SEED=20272037, Δt=0.5yr, 42指标)"]
        S2["us_cn_ci60_2027_2037.json + us_cn_simulation_report.md"]
        S3["export_us_cn_lean_certs.py (Hamilton 10000 Bps 守恒桥接)"]
        C1["part1_2026_2031.md + part2_2032_2037_endgame.md -> US_CHINA_AI_CHRONICLE_2027_2037_CN.md"]
    end

    G1 --> D1
    G1 --> B1
    G2 --> L1
    G2 --> L2
    D1 --> B1
    D1 --> S1
    B1 --> L1
    B1 --> S1
    S1 --> S2 --> S3 --> L2
    L1 --> L2
    S2 --> C1
    L1 --> C1
    L2 --> C1
```

### 1.4 专项集群席位分区所有权与并发门禁矩阵（Swarm Disjoint-Ownership Protocol）

延续主库第五章的并发零冲突规程，中美专项分两波由 7 个独立专家席位与总协调器（`coordinator`）按严格不交写路径推进：

| 专项波次 | 席位代号 | 唯一授权写入路径 | 上游只读依赖 | 交付质量门禁 |
| :---: | :--- | :--- | :--- | :--- |
| **UC-W1** | `us-cn-stack-data` | [us_cn_2026_stack_baseline.md](file:///home/antigravity/future-history/us_china_2027_2037/data/us_cn_2026_stack_baseline.md) | `docs/01`, `data/raw/d1..d5`, `rt2` | `599` 行、`UC01–UC48`、`COR-01..16`、`49` 真实来源 URL |
| **UC-W1** | `us-cn-game-redblue` | [us_cn_asymmetric_game_and_shocks.md](file:///home/antigravity/future-history/us_china_2027_2037/debates/us_cn_asymmetric_game_and_shocks.md) | `docs/02–04`, `rt2`, `us_cn_2026_stack_baseline` | `729` 行、SPE 三定理、12 节点 Hawkes 谱半径 `< 1.0` |
| **UC-W1** | `us-cn-lean-prover` | [USChinaCompetition.lean](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean) | `Basic`, `Axioms`, `Regimes`, `RegionalDivergence` | `994` 行、八大机器定理、`lake env lean` 零错零警零 `sorry` |
| **UC-W1.5** | `us-cn-sim-engine` | `us_china_2027_2037/sim/{us_cn_model,run_us_china_mc}.py` 及 `outputs/*` | `us_cn_2026_stack_baseline`, `us_cn_asymmetric_game` | `SEED=20272037`、`130k` 轨、`0 NaN/Inf`、双单纯形精确守恒 |
| **UC-W2** | `us-cn-lean-certs` | [export_us_cn_lean_certs.py](file:///home/antigravity/future-history/us_china_2027_2037/sim/export_us_cn_lean_certs.py), [USChinaChronicleProofs.lean](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean), 本总纲 | `us_cn_ci60_2027_2037.json`, `USChinaCompetition` | `867` 行纯 Lean 4.37.1、`23` 截面 `by decide` + 七大演化主定理 |
| **UC-W2** | `us-cn-chronicle-p1` / `p2` | `us_china_2027_2037/parts/part1_*.md` & `part2_*.md` | 上述全部实证、博弈、Lean 定理与 `130k` 仿真报告 | 完整覆盖 `2027H1–2037H2` 全部 22 个预测半年截面与四相区 |
| **UC-Gate** | `coordinator` | `FutureHistory.lean` 根导入、`US_CHINA_AI_CHRONICLE_2027_2037_CN.md` 合卷 | 全专项产物 | 集中执行 `lake build` 全库编译、原子 `git commit` 与云端同步 |

### 1.5 四类读者的专项定制化阅读路线图

| 读者画像 | 推荐阅读路径（按顺序） | 核心收获与审计重点 |
| :--- | :--- | :--- |
| **战略决策者 / 产业投资人** | `US_CHINA_AI_CHRONICLE_2027_2037_CN.md` → [us_cn_simulation_report.md](file:///home/antigravity/future-history/us_china_2027_2037/sim/outputs/us_cn_simulation_report.md) §0 & §10 → 本纲第五、六章 | 快速把握 11 个半年度产业拐点、`33.21%/27.93%/21.07%/17.79%` 四相区与 8 项高频预警哨兵 |
| **能源 / 半导体 / 具身硬件工程师** | [us_cn_2026_stack_baseline.md](file:///home/antigravity/future-history/us_china_2027_2037/data/us_cn_2026_stack_baseline.md) §1–§5 → 本纲第二章 → `us_cn_simulation_report.md` §2–§6 | 复核 `60.8 mo` 并网死区、`CM384 vs NVL72` 全光补偿、SMIC/CXMT 良率曲线与 9 子系统人形 BOM 拆解 |
| **博弈论与地缘战略学者** | [us_cn_asymmetric_game_and_shocks.md](file:///home/antigravity/future-history/us_china_2027_2037/debates/us_cn_asymmetric_game_and_shocks.md) → [USChinaCompetition.lean](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean) → `us_cn_simulation_report.md` §7–§9 | 审查 `Open-W` 互补品商品化 SPE、制裁催化 J-曲线、第三方双栈多归属与台海 MSAD 和平走廊边界 |
| **Lean 4 形式化与蒙特卡洛工程师** | 本纲第三、四章 → [us_cn_model.py](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py) → [export_us_cn_lean_certs.py](file:///home/antigravity/future-history/us_china_2027_2037/sim/export_us_cn_lean_certs.py) → [USChinaChronicleProofs.lean](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean) | 独立复现 `SEED=20272037` `130k` 轨仿真、马尔可夫森林 Copula 正定分解与 `#print axioms` 零公理证书 |

---

## 第二章：中美六层非对称产业栈（`L1–L6`）耦合数据流架构

### 2.1 正交镜像错配机理与跨层双向反馈拓扑

截至 `2026H2`，中美在六层垂直产业栈上呈现严格正交的禀赋结构：美国握有 **`L2` EUV/HBM 硅基霸权（`7.65:1` 在役算力）+ `L3` 闭源前沿模型 + `L4` 高 ARPU 企业 SaaS 现金流（\$84.9B ARR）**，却受困于 **`L1` `60.8` 个月电网排队死区**与 **`L5` 去中化 \$131k 人形机 BOM 高墙**；中国握有 **`L1` `10,880 TWh` 超级电网与 \$0.046/kWh 西部绿电 + `L3` `>60%` 全球开源权重生态 + `L5` `94%` 烧结钕铁硼磁体与 \$46k 人形机 BOM**，却受困于 **`L2` EUV 禁运下的 DUV 多重曝光良率/成本惩罚（`2.70×`）与 HBM 带宽代差（`3.20×`）**。六层状态向量在每个半年度步 $\Delta t = 0.5\text{ yr}$ 按如下有向耦合图演进：

```mermaid
flowchart LR
    COP["48维先验 UC01..48 + COR-01..16 高斯 Copula"] --> L1["L1 电力与有效算力: 美电网死区 vs 中绿电超节点"]
    COP --> L2["L2 半导体与自主可控: DUVi/EUV 突破 + 良率 J-曲线"]
    HAW["12节点双边 Hawkes (GR-UC1..6 / BS-UC1..6) + 模态 R_t"] --> L1
    HAW --> L2
    HAW --> L6["L6 地缘与摇摆市场: 三元多归属 + 台海/稀土断链 + 双口径国力"]

    L2 -->|"国产化率 / 晶圆惩罚 / HBM代差"| L1
    L1 -->|"在役算力 M H100e & 算力比"| L3["L3 模型与开源生态: 前沿 OOM / 滞后月数 / Open-W 毛利压缩"]
    L3 -->|"API 毛利率坍缩 (70%->18.3%)"| L4["L4 变现与渗透: 美 ARR & 五大云 FCF 凹谷 vs 中制造业嵌入"]
    L1 -->|"CapEx 4年折旧洪峰"| L4
    L3 -->|"开源底座 + VLA 世界模型"| L5["L5 具身与物理制造: 莱特曲线 BOM 剪刀差 + 千万台存量"]
    L4 -->|"制造业 AI 嵌入 + 老龄化机器换人"| L5
    L4 -->|"FCF 赤字触发 GR-UC1"| HAW
    L5 -->|"94% 稀土磁体筹码对冲 BS-UC3"| L6
    L3 -->|"开源权重消除地缘锁定税"| L6
    L1 -->|"算力底座"| L6
```

### 2.2 六层产业栈输入先验、追踪状态变量与跨层传递方程总表

`us_cn_model.py` 在每个半年度截面同步追踪 **42 项核心状态变量**（Global `6` 项 + `L1` `6` 项 + `L2` `6` 项 + `L3` `5` 项 + `L4` `4` 项 + `L5` `7` 项 + `L6` `8` 项）：

| 层级 | 上游先验锚点 (`UC01–UC48`) | 半年度追踪状态变量（精确 JSON 键名） | 核心动力学传递机制与跨层耦合冲击 |
| :---: | :--- | :--- | :--- |
| **`Global`** | 对数池 `(2472,4542,2986)` + 主库 V2 宏观漂移 | `regime_S_pct`, `regime_L_pct`, `regime_E_pct`, `global_gdp_growth_pct`, `global_labor_share_pct`, `us_sovereign_debt_ratio_pct` | 马尔可夫模态演化于 `2032H2` 触达 $\mathcal{R}_S = 36.27\%$ 唯一瓶颈峰；$\mathcal{R}_E$ 激活欧拉—税基双楔推高美债比 $d_{B,\text{US}}$ 并反向放大 `BS-UC4` 台海脉冲危险率 |
| **`L1` 电力与算力** | `UC01–UC10`（发电增速、到位电价、排队月数、新增风光核气、2026 算力存量） | `us_eff_compute_mh100e`, `cn_eff_compute_mh100e`, `ratio_compute_us_cn`, `us_ai_dc_power_twh`, `cn_ai_dc_power_twh`, `ratio_dc_power_price_us_cn` | **双死区 Leontief 包络**：美有效并网算力受 $\min(\text{晶圆供给}, \text{并网电力天花板})$ 钳制（`GR-UC2` 加剧排队）；中依托 `15` 个月特高压绿电与 `CloudMatrix 384` 全光超节点以电换硅 |
| **`L2` 半导体光刻** | `UC11–UC16`（SMIC 良率、晶圆成本与能耗惩罚、`DUVi`/`EUV` 量产年、CXMT HBM 份额） | `cn_new_compute_indigenization_pct`, `cn_adv_logic_equiv_yield_pct`, `cn_wafer_cost_penalty_x`, `cn_duvi_breakthrough_cum_pct`, `cn_euv_breakthrough_cum_pct`, `hbm_bandwidth_gap_ratio_us_cn` | **出口管制 J-曲线**：禁运清零外商合法倾销份额，内需跨过最小经济规模 $Q_{\min}$ 驱动良率从 `42.0%` 升至 `73.8%`、晶圆成本惩罚由 `2.70×` 敛至 `1.69×`（`BS-UC1` 加速） |
| **`L3` 模型与开源** | `UC17–UC24`（前沿滞后月数、算法效率乘子、中系开源份额、API 通缩率、美 RSI 乘子、数据墙） | `us_frontier_cap_oom`, `cn_frontier_cap_oom`, `lag_months_cn_us`, `cn_open_token_global_share_pct`, `foundation_api_gross_margin_pct` | **`Open-W` 互补品商品化**：中系开源占据全球第三方 Token `60.0% → 63.9%`，将基础模型标准 API 毛利率从 `70.0%` 持续压缩至 `2033H2` `24.4%`、`2037H2` `18.3%`（`GR-UC5`） |
| **`L4` 变现与渗透** | `UC25–UC30`, `UC32`, `UC41–UC43`（双边模型 ARR、企业/工业扩散常数 $\tau$、云 CapEx） | `us_ai_arr_usd_b`, `us_hyperscaler_fcf_roi_pct`, `cn_mfg_ai_embed_pct`, `cn_broad_ai_va_usd_b` | **佩雷斯折旧凹谷 vs 工业垂直嵌入**：4 年算力硬件折旧洪峰叠加 API 毛利压缩使美五大云 FCF 覆盖率于 `2029H1` 跌至 `50.15%` 谷底（`GR-UC1`），`2036H2` 方重返 `>100%`；中方制造业嵌入率于 `2032H2` 破半（`51.04%`） |
| **`L5` 具身与矿产** | `UC33–UC40`（钕铁硼份额、双边人形 BOM、莱特学习率、VLA 领先月数、劳动人口年降幅） | `cn_embodied_annual_ship_10k`, `cn_embodied_stock_10k`, `us_embodied_annual_ship_10k`, `us_embodied_stock_10k`, `cn_humanoid_bom_usd_k`, `us_humanoid_bom_usd_k`, `cn_global_embodied_supply_share_pct` | **老龄化 × 稀土永磁剪刀差**：`GR-UC4` 倒逼扩散叠加莱特学习率使中人形机 BOM 于 `2032H1` 击穿 `$20k`（`$19.13k`），`2037H2` 在役具身存量达 `1,182.6 万台 vs 美 109.3 万台`（`10.82×`）；`BS-UC3` 稀土断供直接冲击美 BOM |
| **`L6` 地缘与终局** | `UC31`, `UC44–UC48`（多归属先验、美利息/税收比、大基金耐心资本、人才留存、制裁与台海危险率） | `third_mkt_us_only_pct`, `third_mkt_cn_only_pct`, `third_mkt_multihoming_pct`, `sanction_taiwan_shock_cum_pct`, `us_ai_power_cognitive_idx`, `cn_ai_power_cognitive_idx`, `us_ai_power_physical_idx`, `cn_ai_power_physical_idx` | **双栈多归属与双口径国力**：摇摆国多归属份额稳定居 `>60%` 帕累托主航道（`GR-UC6`）；合成认知云权重（`L2/L3/L4` 主导）与物理具身权重（`L1/L4/L5` 主导）双指数裁决 `2037H2` 四大终局相区 |

### 2.3 跨层先验相关森林（`COR-01..16`）与十二节点双边冲击网络（`GR-UC1..6` + `BS-UC1..6`）

#### 表 2.1 `COR-01..16` 跨层高斯 Copula 先验相关结构与 100k 抽样审计汇总

| 相关簇 | 边编号与参数对 $(i, j)$ | 目标 $\rho_{ij}$ | 100k 实测 $|\Delta\rho|$ | 跨层产业与物理传导机理 |
| :--- | :--- | :---: | :---: | :--- |
| **L1 电网与电价簇** | `COR-01` (`UC04` 美电价, `UC05` 美排队)；`COR-02` (`UC03` 中电价, `UC07` 中风光核增量) | `+0.68` / `-0.55` | `0.0017` / `0.0015` | PJM/SPP 排队越长则稳态 PPA 容量溢价越高；中国风光核并网越快则西部枢纽绿电结算价越低 |
| **L2 光刻与封装簇** | `COR-03` (`UC11` 良率, `UC12` 成本惩罚)；`COR-04` (`UC14` DUVi, `UC15` EUV)；`COR-05` (`UC15` EUV, `UC13` 能耗惩罚)；`COR-06` (`UC16` HBM, `UC11` 良率)；`COR-16` (`UC45` 大基金, `UC15` EUV) | `-0.82` / `+0.52` / `+0.65` / `+0.48` / `-0.50` | `≤ 0.0032` | 先进逻辑良率直接反向决定完好裸片成本惩罚；耐心资本加速 EUV 攻关，EUV 延后则多重曝光能耗税高企 |
| **L3–L6 开源与折旧簇** | `COR-07` (`UC20` 开源份额, `UC21` API 通缩)；`COR-08` (`UC21` 通缩, `UC43` CapEx 回调)；`COR-09` (`UC22` RSI, `UC18` 2032 滞后)；`COR-10` (`UC22` RSI, `UC43` 回调) | `+0.74` / `+0.62` / `+0.78` / `-0.65` | `≤ 0.0028` | 中系开源权重扩张加速全球 API 价格通缩并放大华尔街 CapEx 折旧悬崖危险率；唯有美 RSI 突破可对冲回调并拉大代差 |
| **L4–L5 扩散与稀土簇** | `COR-11` (`UC29` 美制度摩擦, `UC27` ARR 增速)；`COR-12` (`UC39` 劳动力年降, `UC30` 制造扩散 $\tau$)；`COR-13` (`UC33` 磁体份额, `UC35` 美 BOM)；`COR-14` (`UC47` 稀土断供, `UC35` 美 BOM)；`COR-15` (`UC44` 美债息比, `UC48` 台海危险率) | `-0.60` / `-0.58` / `+0.64` / `+0.72` / `+0.45` | `≤ 0.0045` | 工会/法律摩擦抑制企业 ARR 兑现；中国劳动力萎缩越快则机器换人时间常数越短；重稀土集中与断供风险锁死美去中化 BOM；联邦债息挤出推升印太战略脉冲风险 |

#### 表 2.2 十二大双边冲击节点与主库 `shock_matrix_2027_2077.json` 对齐映射表

| 冲击 ID | 事件定义与极性 | 10y (`2036H2`) / 全期 (`2037H2`) 混合率 | Pure $\mathcal{R}_S$ / $\mathcal{R}_L$ / $\mathcal{R}_E$ (10y) | 首次触发中位年 `P50 [P20, P80]` | 主库对齐节点与复合级联归属 |
| :---: | :--- | :---: | :---: | :---: | :--- |
| **`GR-UC1`** | 华尔街 AI CapEx 折旧悬崖与估值回调 (`≥40%`, `US-/CN+`) | `72.5%` / `74.4%` | `76.7%` / `71.6%` / `69.9%` | `2031.25 [2029.25, 2032.75]` | `EV-01 / TR01`；`CC-UC1` 终节点 (`66.80%`) |
| **`GR-UC2`** | 美电网并网死锁与社区反数据中心电价/水耗反弹 (`US-`) | `55.8%` / `58.0%` | `37.8%` / `57.0%` / `70.7%` | `2030.75 [2028.25, 2033.25]` | `GR-1.1b / B3`；触发 `CC-UC1` |
| **`GR-UC3`** | 中 DUV 多重曝光良率经济墙与 HBM 带宽瓶颈 (`CN-`) | `55.2%` / `56.0%` | `49.2%` / `55.7%` / `62.5%` | `2029.25 [2027.75, 2031.75]` | `GR-1.1a / SR-02`（最早集中爆发灰犀牛） |
| **`GR-UC4`** | 东亚极度老龄化倒逼中国强制“机器换人”扩散 (`CN+`) | `81.9%` / `85.1%` | `81.6%` / `82.0%` / `81.3%` | `2031.25 [2028.75, 2034.25]` | `RT-2 §1.3`（跨模态刚性第一确定性趋势） |
| **`GR-UC5`** | 开源权重与推理通缩致基础模型纯 API 利润归零 (`US-/CN+`) | `76.5%` / `79.2%` | `85.0%` / `77.7%` / `62.9%` | `2030.75 [2028.75, 2033.75]` | `H5 §1.2 / A14`；触发 `CC-UC1` |
| **`GR-UC6`** | 第三方摇摆市场“双栈多归属”制度化 (`Multi-Polar`) | `80.1%` / `83.1%` | `84.4%` / `82.5%` / `71.0%` | `2031.25 [2028.75, 2034.25]` | `RT-2 ④⑤`；锁定全球南方双栈默认基线 |
| **`BS-UC1`** | 国产 EUV 光源或 3D 硅光晶圆级提前量产突破 (`CN++`) | `35.2%` / `38.4%` | `25.9%` / `35.4%` / `47.0%` | `2032.75 [2030.25, 2035.75]` | `EV-07 / TR06`；`CC-UC3` (`17.66%` 制裁逼出突破) |
| **`BS-UC2`** | 美实验室闭环可迁移 RSI (`m_rd>3x`) 触发曼哈顿 2.0 (`US++`) | `22.0%` / `24.0%` | `3.6%` / `18.3%` / `52.5%` | `2032.25 [2029.75, 2035.75]` | `EV-06 + BS-2.2a`；#1 Hawkes 传播源、`CC-UC2` |
| **`BS-UC3`** | 全面次级制裁升级 vs 中国重稀土与机器人部件断供 (`Hedge`) | `33.7%` / `36.4%` | `23.9%` / `32.1%` / `49.5%` | `2032.25 [2029.75, 2035.25]` | `GR-1.4 / A3`；桥接 `CC-UC2` (`6.67%`) 与 `CC-UC3` |
| **`BS-UC4`** | 2031–2036 美债挤出 × 台海晶圆灰区检疫 vs MSAD (`HighRisk`) | `33.1%` / `36.4%` | `21.2%` / `29.7%` / `52.6%` | `2033.25 [2030.25, 2035.75]` | `BS-4.1 / SR-03`；桥接 `CC-UC2` 与 `CC-UC4` |
| **`BS-UC5`** | 开源低成本新算法架构跳跃（算力需求骤降 `100–1000x`） | `15.6%` / `16.9%` | `10.9%` / `16.0%` / `22.9%` | `2032.25 [2029.25, 2035.75]` | `BS-1.1`；瞬间抹平单卡制程 HHI 护城河 |
| **`BS-UC6`** | 双边自主蜂群/网攻擦枪走火倒逼签署《AI-NC3 日内瓦协议》 | `28.0%` / `31.0%` | `13.9%` / `25.5%` / `49.6%` | `2033.25 [2030.25, 2035.75]` | `GR-4.2 / EV-05`；`CC-UC4` (`14.39%` 危机转护栏) |

---

## 第三章：Lean 4.37.1 形式化证明树与半年度机器证书桥接协议

### 3.1 十四模块零 Mathlib 形式化依赖拓扑（12 全局基础模块 + 2 中美专项模块）

中美专项严格恪守主库 [ARCHITECTURE.md](file:///home/antigravity/future-history/docs/ARCHITECTURE.md) §3.1 的**极小可信计算基（Minimal TCB）四大铁律**：零外部 Mathlib 依赖（`packages: []`）、零 `sorry`/`admit`、零自定义裸 `axiom`、零 `native_decide`/`unsafe`/`partial`。新增的两大专项模块在 `FutureHistory` 命名空间下构成“演绎博弈层 $\to$ 随机半年度证书闭环层”的二级延伸 DAG：

```mermaid
flowchart TD
    BASIC["FutureHistory.Basic (2,357行): Bps / QPos / Interval / iterateStep / HysteresisSystem / Simplex3"]
    AXIOMS["FutureHistory.Axioms (1,594行): A1-A16 公理簇 / earth2026CalibratedModel / DoubleWedge"]
    REG["FutureHistory.Regimes (3,649行): absorbedSeqQ / diffuseStepQ / perez_2032_unique_global_peak"]
    REGDIV["FutureHistory.RegionalDivergence (932行): RegionalBloc / magnetShare2026 / RobotDensityBloc"]
    STOCH["FutureHistory.StochasticCI (798行): QuantileBand5 / HawkesSpectralProfile / RawQuantile5 / RawSimplex3Box"]

    USCOMP["FutureHistory.USChinaCompetition (994行): 八大非对称产业博弈与动力学机器定理 + master_synthesis"]
    USCERT["FutureHistory.USChinaChronicleProofs (867行): 23半年度证书 usChinaAll23 + 四相区 + 七大跨截面主定理"]

    BASIC --> AXIOMS --> REG --> STOCH
    AXIOMS --> REGDIV
    BASIC --> USCOMP
    AXIOMS --> USCOMP
    REG --> USCOMP
    REGDIV --> USCOMP

    BASIC --> USCERT
    STOCH --> USCERT
    USCOMP --> USCERT
```

### 3.2 `USChinaCompetition.lean`（演绎层，994 行）八大核心定理与校准见证结构

[USChinaCompetition.lean](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean) 将双边六层产业博弈严格编码为可计算代数结构与离散动力系统，不含任何概率猜测，仅证明前提约束下的数学必然律：

1. **六层非对称互补与硬脱钩损失定理**（[`six_layer_asymmetric_complementarity`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L86-L136)，见证 [`witness_six_layer_2027_decoupling`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L141-L150)）：在 `SixLayerStack` 上证明美中硬脱钩必同步跌落至各自 Leontief 最短板（美受制电网/具身，中受制光刻/企业 SaaS），且满足李嘉图严格交叉不等式 $\text{Cogn}_{\text{CN}} \cdot \text{Phys}_{\text{US}} < \text{Cogn}_{\text{US}} \cdot \text{Phys}_{\text{CN}}$。
2. **开源“互补品商品化”挤压闭源租金定理**（[`open_weight_commoditizes_closed_rent`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L178-L210)，见证 [`witness_open_weight_perez_squeeze_2030`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L214-L223)）：在 `OpenWeightDuopolyModel` 上证明满足“90% 能力 × 10% 部署成本”的开源模型严格封顶闭源留客极限价 $p_{\text{lim}} < p_{\text{mono}}$，在 `QPos` 域压缩 API 毛利率并在佩雷斯高折旧期迫使闭源实验室自由现金流转负。
3. **电价—硅光超节点 TCO 平价充要判据与 HBM 带宽硬顶定理**（[`power_price_compensates_fab_penalty_iff`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L252-L287)，见证 [`witness_power_photonics_parity_and_hbm_wall_2030`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L292-L299)）：导出低电价 + 全光超节点扩展率对冲制程能耗惩罚 $\eta_{\text{pen}} > 1$ 的精确 `↔` 判据，同时证明对任意电网规模 `∀ gridPowerWatts nCards`，同步紧耦合训练步频无法突破单卡 HBM 带宽上界。
4. **出口管制漏出与国产替代 J-曲线跨槛定理**（[`export_control_indigenization_j_curve`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L348-L427)，见证 [`witness_j_curve_crossing_2027_2032`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L432-L446)）：证明无禁运倾销下国产芯片陷于 $Q < Q_{\min}$ 的 Allee 死亡谷，而全面禁运赋予本土垄断内需跨越最小经济规模，在显式有限步 $t_{\text{Cross}}$ 内实现良率与增量算力反超并进入 `HysteresisSystem` 不可逆生态锁死。
5. **美电网死区 vs 中光刻死区双瓶颈竞速定理**（[`dual_deadzone_race_theorem`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L509-L560)，见证 [`witness_dual_deadzone_2027_2035`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L564-L572)）：锚定 `tauIndMonths_x10 / 120 = 5` 年排队死区，证明 `t ≤ 5` 期间“美有芯缺电、中有电缺芯”镜像冗余边际产出为零，且死区解锁步 `(uUS, uCN)` 严格支配 `t = 8`（2035）部署算力比 `deployedRatioQ`。
6. **老龄化 × `94%` 稀土永磁驱动具身剪刀差定理**（[`embodied_scissors_crossover`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L590-L650)，见证 [`witness_embodied_scissors_2028_2035`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L652-L667)）：耦合 `RobotDensityBloc` 证明东亚 `PSR < 2.0` 与低 BOM 驱动装机增量及稳态密度全面主导，且稀土磁体反制限供（`withMagnetRestriction`）严格拉长西方具身产能倍增周期 `grossDoublingYearsQ`。
7. **三大模态双边差距制度敏感性定理**（[`regime_conditional_gap_theorem`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L714-L846)，见证 [`witness_regime_conditional_2027_2037`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L854-L862)）：证明 $\mathcal{R}_S$ 下有效认知差距按 $(1-\alpha)^k$ 几何收敛至零使中方综合国力反超；$\mathcal{R}_L$ 下认知/物理双极分治；$\mathcal{R}_E$ 下前沿差距无界放大但同步推高美 `doubleWedgeDebtRate` 与台海脉冲风险。
8. **摇摆市场双栈多归属与台海 MSAD 稳定走廊定理**（[`third_market_multihoming_and_msad_corridor`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L910-L950)，见证 [`witness_multihoming_and_msad_2027_2035`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L955-L964)）及总汇定理 [`us_china_2027_2037_master_synthesis`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L968-L993)：给出双栈多归属帕累托占优的次级制裁税临界充要条件（`↔`）以及台海先进晶圆占比 `>7500 Bps` 下双方动能断链净收益同为负值的相互硅威慑和平走廊。

### 3.3 `USChinaChronicleProofs.lean`（证书闭环层，867 行）与浮点→万分比桥接协议

由 [export_us_cn_lean_certs.py](file:///home/antigravity/future-history/us_china_2027_2037/sim/export_us_cn_lean_certs.py) 直接读取 [us_cn_ci60_2027_2037.json](file:///home/antigravity/future-history/us_china_2027_2037/sim/outputs/us_cn_ci60_2027_2037.json) 自动渲染生成 [USChinaChronicleProofs.lean](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean)，实现四重形式化闭环：

- **精确整数化与双单纯形 Hamilton 守恒量化**：将 `23` 个半年度截面（[`cert2026H2`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L316-L326) 至 [`cert2037H2`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L580-L590)，汇总为 [`usChinaAll23`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L593-L599)）及 `3` 组纯模态 `2037H2` 对照截面编码为 `36` 字段结构体 [`USChinaSemiAnnualCert`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L106-L143)。其中三模态权重 $(R_S, R_L, R_E)$ 与第三方市场三元均值份额采用 **Hamilton 最大余数法**严格保证加总恒等于 `10000 Bps`，第三方市场五分位采用外扩保守取整（`floor` 下分位、`ceil` 上分位）构造精确满足 `RawSimplex3Box.isFeasible` 的单纯形区间盒。
- **可判定校验器与可靠性提升定理**：布尔校验器 [`checkUSChinaCertValid`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L184-L185) 模块化串联四组子校验器，并由 [`checkUSChinaCertValid_sound`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L244-L298) 将 `by decide` 布尔求值一次性提升为 [`VerifiedUSChinaCert`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L188-L240) 语义命题。
- **机检证书对散文摘要的 SSOT 反向校准审计**：自动证书导出器对 JSON 单一真值源执行零篡改映射，精准捕获并隔离了两处早期文本近似表述与精确分位数的细微差异：① `2037H2` 美中有效算力比 `ratio_compute_us_cn` 混合 `P50` 精确值为 **`2.8108x`（`28108 Bps < 2.82x`，`P20 = 1.7788x`；相区 IV `P50 = 2.78x`，Pure $\mathcal{R}_S$ `P50 = 1.9116x`）**；② 中国 AI 数据中心年耗电在 **`2036H1` 率先实现 `P10/P20` 反超（`349.5 > 339.1 TWh`）及 `P50` 准平价交汇（`452.7 vs 454.4 TWh`，差 `< 1.8 TWh`；Pure $\mathcal{R}_S$ `371.8 > 319.3 TWh`），并于 `2036H2`（`483.3 > 477.7 TWh`）起实现混合 `P50` 严格反超并持续扩大至 `2037H2`（`550.1 > 529.2 TWh`）**。

#### 表 3.1 `USChinaSemiAnnualCert` 36 字段定点整数缩放比例与核验契约规格表

| 字段分组 | Lean 4 字段名 | JSON 源字段 | 整数缩放比例 | 内核布尔校验谓词 |
| :--- | :--- | :--- | :---: | :--- |
| **时间与单纯形** | `stepIdx`, `calendarYear`, `halfYear`, `regimeWeights`, `hawkesRhoBps` | `periods`, `regime_occupancy_*` | `1.0 = 10000 Bps` | `stepIdx ≤ 22`, `S+L+E = 10000`, `0 ≤ ρ < 10000` |
| **全局宏观层** | `globalLaborShareBps`, `usSovereignDebtBps` | `global_labor_share_pct`, `us_sovereign_debt_ratio_pct` | `1% = 100 Bps` | `isValidUnitBps` (`[0,10000]`), `isValidNonneg` |
| **L1 电力算力层** | `usEffCompute_x100`, `cnEffCompute_x100`, `computeRatioUsCnBps`, `usAiDcPowerTwh_x10`, `cnAiDcPowerTwh_x10`, `powerPriceRatioUsCnBps` | `*_eff_compute_mh100e`, `ratio_compute_us_cn`, `*_ai_dc_power_twh`, `ratio_dc_power_price_*` | `M H100e × 100`, `x × 10000`, `TWh × 10` | 全项 `isValidPosQ5` (`0 < p10`), 且 `10000 < powerPriceRatio.p10` |
| **L2 半导体层** | `cnComputeIndigenizationBps`, `cnAdvLogicYieldBps`, `cnWaferPenaltyBps`, `cnDuviCumMeanBps`, `cnEuvCumMeanBps` | `cn_new_compute_indigenization_pct`, `cn_adv_logic_equiv_yield_pct`, `cn_wafer_cost_penalty_x`, `cn_*_cum_pct` | `1% = 100 Bps`, `x × 10000` | `isValidUnitBps`, `10000 ≤ cnWaferPenaltyBps.p10`, 突破率 `∈ [0,10000]` |
| **L3 模型开源层** | `lagMonthsCnUs_x100`, `cnOpenTokenShareBps`, `apiGrossMarginBps` | `lag_months_cn_us`, `cn_open_token_global_share_pct`, `foundation_api_gross_margin_pct` | `mo × 100`, `1% = 100 Bps` | `isValidNonneg`, 两项份额/毛利率 `isValidUnitBps` |
| **L4 变现渗透层** | `usAiArrUsdB_x10`, `usHyperscalerFcfRoiBps`, `cnMfgAiEmbedBps`, `cnBroadAiVaUsdB_x10` | `us_ai_arr_usd_b`, `us_hyperscaler_fcf_roi_pct`, `cn_mfg_ai_embed_pct`, `cn_broad_ai_va_usd_b` | `$B × 10`, `1% = 100 Bps` | `isValidPosQ5` (`10000 = 100%` 盈亏线), `cnMfgAiEmbedBps` `isValidUnitBps` |
| **L5 具身制造层** | `cnEmbodiedStock_x100`, `usEmbodiedStock_x100`, `cnHumanoidBomUsd`, `usHumanoidBomUsd`, `cnEmbodiedSupplyShareBps` | `*_embodied_stock_10k`, `*_humanoid_bom_usd_k`, `cn_global_embodied_supply_share_pct` | `万台 × 100`, `$k × 1000` (`$1`), `1% = 100 Bps` | `isValidPosQ5`, `cnBom.p50 < usBom.p50`, `usStock.p50 < cnStock.p50` |
| **L6 摇摆场与国力** | `thirdMarketMean`, `thirdMarketBox`, `usCogPowerIdx_x10`, `cnCogPowerIdx_x10`, `usPhysPowerIdx_x10`, `cnPhysPowerIdx_x10` | `third_mkt_*_pct`, `*_ai_power_cognitive_idx`, `*_ai_power_physical_idx` | `1% = 100 Bps`, `Idx × 10` | `Simplex3` 均值和 `= 10000`, `Simplex3Box.isFeasible`, `usPhys.p50 < cnPhys.p50` |

```lean
def checkUSChinaCertValid (c : USChinaSemiAnnualCert) : Bool :=
  checkCoreSimplexes c && checkGlobalL1L2 c && checkL3L4 c && checkL5L6 c

theorem checkUSChinaCertValid_sound {c : USChinaSemiAnnualCert}
    (h : checkUSChinaCertValid c = true) : VerifiedUSChinaCert c
```

#### 表 3.2 `USChinaChronicleProofs.lean` 与 `USChinaCompetition.lean` 核心定理 `#print axioms` 实测审计表

| 模块 | 核心定理标识符 | 行号 | 证明策略 | `#print axioms` 内核实测依赖 |
| :--- | :--- | :---: | :---: | :--- |
| `USChinaChronicleProofs` | [`checkUSChinaCertValid_sound`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L244-L298) | `L244` | 结构归纳 + `simp` | `[propext]` *(纯构造性，零 `Classical.choice`)* |
| `USChinaChronicleProofs` | [`usChinaAll23_all_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L653-L656) | `L653` | `decide` + `List.all` | `[propext, Quot.sound]` *(零 `Classical.choice`)* |
| `USChinaChronicleProofs` | [`phase2037h2_four_phase_partition_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L670-L684) | `L670` | 纯内核 `decide` | **`does not depend on any axioms`（零公理！）** |
| `USChinaChronicleProofs` | [`perez_2032h2_stagnation_peak_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L690-L704) | `L690` | `decide` + 全称提取 | `[propext, Quot.sound]` *(零 `Classical.choice`)* |
| `USChinaChronicleProofs` | [`us_hyperscaler_fcf_2029h1_trough_and_2036h2_breakeven`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L711-L724) | `L711` | `decide` + 全称提取 | `[propext, Quot.sound]` *(零 `Classical.choice`)* |
| `USChinaChronicleProofs` | [`cn_compute_indigenization_crosses_90pct_2031h1`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L730-L745) | `L730` | `decide` + 全称提取 | `[propext, Quot.sound]` *(零 `Classical.choice`)* |
| `USChinaChronicleProofs` | [`compute_ratio_narrows_765_to_273`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L753-L763) | `L753` | 纯内核 `decide` | **`does not depend on any axioms`（零公理！）** |
| `USChinaChronicleProofs` | [`open_weight_compresses_api_margin_70_to_18`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L770-L779) | `L770` | 纯内核 `decide` | **`does not depend on any axioms`（零公理！）** |
| `USChinaChronicleProofs` | [`cn_humanoid_bom_pierces_20k_2032h1_and_10x_stock`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L786-L799) | `L786` | `decide` + 全称提取 | `[propext, Quot.sound]` *(零 `Classical.choice`)* |
| `USChinaChronicleProofs` | [`cn_ai_electricity_overtakes_us_2036h1`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L807-L816) | `L807` | 纯内核 `decide` | **`does not depend on any axioms`（零公理！）** |
| `USChinaChronicleProofs` | [`pure_regimes_2037h2_orthogonality_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L830-L846) | `L830` | `decide` + 全称提取 | `[propext, Quot.sound]` *(零 `Classical.choice`)* |
| `USChinaChronicleProofs` | [`us_china_decadal_deductive_stochastic_closure`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L852-L864) | `L852` | 演绎—随机总桥接 | `[propext, Classical.choice, Quot.sound]` |
| `USChinaCompetition` | [`us_china_2027_2037_master_synthesis`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L968-L993) | `L968` | 八定理合取见证 | `[propext, Classical.choice, Quot.sound]` |

---

## 第四章：130,000 轨半年度高斯 Copula + Hawkes–Markov 随机动力学引擎规格

### 4.1 确定性仿真网格与四组并行实验设计（`SEED = 20272037`）

引擎由 [us_cn_model.py](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py)（`1,266` 行）与 [run_us_china_mc.py](file:///home/antigravity/future-history/us_china_2027_2037/sim/run_us_china_mc.py)（`925` 行）构成，在 `28.32 s` 实机运行内完成 **`130,000` 条完整半年度耦合轨迹**：
- **时间网格**：`N_STEPS = 23`（索引 `0` 对应 `2026H2` 实证基线截面，索引 `1..22` 对应 `2027H1..2037H2` 共 `22` 个半年度演化步，$\Delta t = 0.5\text{ yr}$；期中年份 `2026.75, 2027.25, ..., 2037.75`）。
- **样本结构**：① **`100,000` 轨全局贝叶斯马尔可夫混合主模拟（`mixture`）**：外层按 `Dirichlet(6.724, 12.352, 8.120)` 抽取先验模态倾向并随半年度转移矩阵与冲击跳变动态演化，提取中心 60% 置信区间 `[P20, P80]`；② **`3 × 10,000` 轨纯模态锁定对照模拟（`Pure R_S / Pure R_L / Pure R_E`）**：剥离模态转移不确定性，严格检验 `USChinaCompetition.lean` 第七定理的模态—禀赋正交投影效应。

### 4.2 `48 × 48` 最大熵马尔可夫森林高斯 Copula 与非对称分位边缘变换

为忠实还原六层产业栈参数间的物理与商业共变，[`build_prior_copula_matrix`](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py#L129-L156) 采用无环马尔可夫森林最大熵构造法生成严格正定的 `48 × 48` 相关矩阵 $\Sigma_{\text{UC}}$：

1. **图路径乘积正定构造**：将 `COR-01..16` 定义为 `48` 个先验节点上的无环森林边集 $(i, j, \rho_{ij})$；对任意连通节点对 $(u, v)$，令传递相关系数 $\Sigma_{uv} = \prod_{e \in \text{Path}(u,v)} \rho_e$（非连通分量间为 `0`），从而在数学上保证 $\Sigma_{\text{UC}}$ 严格对称正定且精确保留全部 16 条目标边相关系数。经 Cholesky 分解 $L L^\top = \Sigma_{\text{UC}}$ 生成相关标准正态得分 $Z = U L^\top \sim \mathcal{N}(0, \Sigma_{\text{UC}})$；在 `100,000` 轨实测审计中，`COR-01..16` 的最大抽样绝对误差仅为 **`0.0045`**（[`us_cn_simulation_report.md` §10.2](file:///home/antigravity/future-history/us_china_2027_2037/sim/outputs/us_cn_simulation_report.md#L61-L80)）。
2. **三类非对称两段偏态边缘变换（[`transform_standard_normal_to_prior`](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py#L159-L180)）**：依据各参数物理域（实数域 `split_normal`、正实数右偏域 `log_split_normal`、`(0,1)` 份额域 `logit_split_normal`），先将 `[P20, P50, P80]` 映射至变换空间 $(a, m, b)$，再以正态 80% 分位常数 $z_{80} = 0.8416212335729143$ 计算左右半标准差 $\sigma_L = (m - a)/z_{80}$、$\sigma_R = (b - m)/z_{80}$，经分段线性映射 $m + \mathbb{I}(z<0) z \sigma_L + \mathbb{I}(z\ge 0) z \sigma_R$ 后逆变换回物理空间，精确保证边缘分布的 `P20 / P50 / P80` 与实证先验表零偏差吻合。

### 4.3 12 节点双边亚临界 Hawkes–Markov 冲击引擎

[`USChinaShockEngine`](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py#L334-L514) 在半年度网格上驱动六大灰犀牛（`GR-UC1..6`）与六大黑天鹅（`BS-UC1..6`）的耦合激发：

$$\lambda_i(t \mid \mathcal{R}_t, \mathbf{X}_t) = \mu_i(t \mid \mathcal{R}_t) \cdot \Gamma_i(\mathbf{X}_t) + s_{\text{exc}}(\mathcal{R}_t) \sum_{j=1}^{12} A_{ij} E_{ij}(t), \qquad p_i(t) = 1 - \exp\bigl(-\text{clip}(\lambda_i \Delta t, 0, 2.5)\bigr)$$

激发矩阵在三大模态下的谱半径严格满足 $\rho(A_{\mathcal{R}_S}) = 0.1873 < \rho(A_{\mathcal{R}_L}) = 0.2498 < \rho(A_{\mathcal{R}_E}) = 0.3122 < 1.0$（已在 [`usCnHawkes2027Calibrated`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L28-L39) 中形式化证明级联放大乘子 $(1-\rho)^{-1}$ 的严格单调序），既杜绝数值发散，又完整复现 `CC-UC1`（开源/电网死锁 $\to$ 华尔街 CapEx 悬崖，全期联合率 `69.46%`）与 `CC-UC2`（美 RSI 抢跑 $\to$ 次级制裁/稀土断供 $\to$ 台海危机风暴，Pure $\mathcal{R}_E$ 10y 飙升至 `19.76%` vs Pure $\mathcal{R}_S$ `0.51%`）的非线性共振。

### 4.4 双口径综合 AI 国力合成方程与 2037H2 四相区互斥判别树

为避免单一权重掩盖“认知云端霸权”与“物理具身制造霸权”的正交分化，[`USChinaCompetitionModel`](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py#L655-L701) 以 `2026H2` 美国均值 `= 100.0` 为锚点并行计算两套综合国力指数：

$$I_{\text{Cog}, k}(t) = 0.05 L_{1,k} + 0.30 L_{2,k} + 0.34 L_{3,k} + 0.22 L_{4,k} + 0.03 L_{5,k} + 0.06 L_{6,k}$$

$$I_{\text{Phys}, k}(t) = 0.24 L_{1,k} + 0.12 L_{2,k} + 0.12 L_{3,k} + 0.18 L_{4,k} + 0.28 L_{5,k} + 0.06 L_{6,k}$$

在终局截面 `2037H2`（`s = 22`），[`us_cn_model.py:1237-1254`](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py#L1237-L1254) 按严格互斥完备的四级优先级判定树将 `100,000` 条混合轨迹映射至四大战略相区，并由 [`phase2037h2_four_phase_partition_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L670-L684) 在零公理下核验其 `10,000 Bps` 守恒：

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Eval2037H2 : "2037H2 终局状态向量 X(22)"
    Eval2037H2 --> PhaseIV : "tw_severe_rupture ∨ (BS-UC3 ∧ BS-UC4 ∧ ¬BS-UC6) [1779 Bps]"
    Eval2037H2 --> PeacefulBranch : "未触发失控断链休克 [8221 Bps 和平竞合走廊]"
    PeacefulBranch --> PhaseI : "BS-UC2 ∨ (Ratio >= 4.45 ∧ Lag >= 11.5m) [2107 Bps 美认知霸权]"
    PeacefulBranch --> NonHegemon : "美未形成单极认知锁死"
    NonHegemon --> PhaseII : "Lag <= 1.75m ∨ (Ratio <= 1.88 ∧ Phys_CN >= 1.32 Phys_US) [2793 Bps 中综合反超]"
    NonHegemon --> PhaseIII : "其余中心主航道轨迹 [3321 Bps G2 硅脑/硅躯双轨分治]"
```

### 4.5 六层半年度核心递推动力学方程组与两级硬断言门禁

在每个半年度步 $s \in \{1, \dots, 22\}$（$\Delta t = 0.5\text{ yr}$），[`USChinaCompetitionModel.simulate`](file:///home/antigravity/future-history/us_china_2027_2037/sim/us_cn_model.py#L772-L1222) 依次推进以下四组经过无量纲守恒校准的核心差分方程：

1. **双死区 Leontief 有效算力与能效包络（`L1 × L2`）**：
   - 美国在役有效算力同时受先进晶圆累计配额 $K_{\text{wafer,US}}(s)$ 与公网+表后燃机通电算力上限 $K_{\text{grid,US}}(s)$ 的木桶短板钳制：$K_{\text{eff,US}}(s) = \min\bigl(K_{\text{wafer,US}}(s),\; K_{\text{grid,US}}(s)\bigr)$，其中 `2027H1–2031H2` 期间 `60.8` 个月并网排队与 `GR-UC2` 延期计时器直接压制 $K_{\text{grid,US}}$ 增速；
   - 中国在役算力拆解为海外存量加速卡折旧项与本土超节点扩产项：$K_{\text{eff,CN}}(s) = (1 - \delta_{\text{leg}}\Delta t)K_{\text{leg,CN}}(s-1) + K_{\text{dom,CN}}(s)$，其中新增本土算力受 `DUVi`（`t_duvi_eff`）与 `EUV/3D硅光`（`t_euv_eff`）里程碑解锁、良率爬坡 $Y_{\text{CN}}(s)$ 及晶圆成本惩罚指数衰减 $\eta_{\text{cost}}(s) = \eta_{\min} + (\eta_0 - \eta_{\min})e^{-\kappa \Delta t}$ 联合驱动。
2. **国产替代 J-曲线与完好裸片能耗收敛（`L2`）**：
   $$I_{\text{dom}}(s) = \text{clip}\Bigl(I_{\text{dom}}(s-1) + \nu_{\text{ind}}(s)\,\Delta t\,\bigl(I_{\infty}(s) - I_{\text{dom}}(s-1)\bigr),\; 0.55,\; 0.995\Bigr)$$
   当 `DUVi` 或 `EUV` 跨槛后，收敛速率 $\nu_{\text{ind}}$ 由 `0.23` 跃升至 `0.34/yr`（次级制裁 `BS-UC3` 进一步将渐近上限 $I_{\infty}$ 从 `0.972` 推高至 `0.992`），精确复现 `2031H1` 跨越 `90.15%` 的 J-曲线闭环。
3. **开源商品化毛利压缩与五大云 4 年折旧现金流凹谷（`L3 × L4`）**：
   - 标准基础模型 API 毛利率受中系开源 Token 占比 $S_{\text{open,CN}}(s)$、`Open-W` 年通缩率与 `GR-UC5` 冲击压制（仅在 $\mathcal{R}_E$ 叠加强 RSI `BS-UC2` 分支保留高溢价），混合中位数从 `70.01%` 单调收敛至 `18.28%`；
   - 美国五大云算力自由现金流折旧覆盖率（`100%` 为盈亏平衡）由内部广告/云协同增益 $\Pi_{\text{int}}(s)$ 加外部模型软件毛利除以活跃算力资本存量 $K_{\text{CapEx,US}}(s)$ 的刚性折旧资本成本（年化系数 `0.33`）给出：
     $$\text{FCF\_ROI}_{\text{US}}(s) = 100 \times \frac{\Pi_{\text{int}}(s) + \text{ARR}_{\text{US}}(s)\cdot m_{\text{API}}(s)}{0.33\,K_{\text{CapEx,US}}(s)}$$
     由于 `2026–2028` 累计万亿美元级 CapEx 先行计入分母而企业 Agent ARR 沿制度扩散常数 `UC29` 滞后释放，覆盖率必然在 **`2029H1` 砸出 `50.15%` 折旧凹谷**，直至 `2036H2` 重返 `105.73%`。
4. **莱特学习曲线具身 BOM 剪刀差（`L5`）**：
   $$\text{BOM}_k(s) = \text{BOM}_{k,0}\cdot \left(\frac{Q_{\text{cum},k}(s)}{Q_{\text{cum},k}(0)}\right)^{-b_{\text{Wright}}} \cdot \Psi_{\text{sanction},k}(s), \qquad b_{\text{Wright}} = -\log_2(1 - \text{LR}_{\text{hum}})$$
   依托东亚老龄化强制扩散（`GR-UC4`）带来的近十倍累计产量基数扩张，中方 BOM 于 `2032H1` 率先击穿 \$20k，而美方在 `BS-UC3` 重稀土永磁反制轨迹中承受 $\Psi_{\text{sanction,US}} > 1$ 的供应链休克溢价。

#### 表 4.1 Python 仿真期与 Lean 导出期两级十项硬断言护栏总览

| 校验阶段 | 断言编号与检查项 | 容差 / 硬边界规格 | 实机验证结果 (`130,000` 轨) |
| :---: | :--- | :---: | :--- |
| **Stage 1 (`run_us_china_mc.py`)** | `A01` 全张量有限性 (`42 × 23 × 130,000`) | `np.all(np.isfinite(arr))` | `100%` 通过 (`0 NaN / 0 Inf`) |
| **Stage 1 (`run_us_china_mc.py`)** | `A02` 五分位严格单调 (`P10 ≤ P20 ≤ P50 ≤ P80 ≤ P90`) | 逆序容差 `0` | 全 `42 × 23 × 4` 实验组零倒挂 |
| **Stage 1 (`run_us_china_mc.py`)** | `A03` 三模态占有率单纯形 (`R_S + R_L + R_E`) | `|sum - 100%| < 1e-9` | 最大实测偏差 `0.00e+00%` |
| **Stage 1 (`run_us_china_mc.py`)** | `A04` 第三方摇摆市场三元份额逐轨守恒 | `|sum - 100%| < 1e-7` | 最大实测偏差 `2.84e-14%` |
| **Stage 1 (`run_us_china_mc.py`)** | `A05` `COR-01..16` 高斯 Copula 抽样保真度 | `|ρ_emp - ρ_target| < 0.015` | 16 边最大绝对偏差 `0.0045` |
| **Stage 2 (`export_us_cn_lean_certs.py`)** | `A06` Hamilton 最大余数整数单纯形守恒 | `sum == 10000 Bps` | `23` 截面模态+摇摆场+四相区零偏差 |
| **Stage 2 (`export_us_cn_lean_certs.py`)** | `A07` `RawSimplex3Box` `60%/80%` 区间盒可行性 | `sum(P20) ≤ 10000 ≤ sum(P80)` | `23` 混合截面 + `3` 纯模态全通过 |
| **Stage 2 (`USChinaChronicleProofs.lean`)** | `A08` 双边 12 节点 Hawkes 有效谱半径严格亚临界 | `0 ≤ hawkesRhoBps < 10000` | 全截面 `1873 ≤ ρ_eff ≤ 3122` |
| **Stage 2 (`USChinaChronicleProofs.lean`)** | `A09` 全周期具身 BOM / 存量 / 物理国力不对称序 | `cnBom < usBom`, `cnStock > usStock` | 内核 `by decide` 全 `23` 截面核验为真 |
| **Stage 2 (`USChinaChronicleProofs.lean`)** | `A10` 七大十年跨截面结构演化主定理 | 纯内核 `decide` 零 `sorry` | `exit 0, 0 errors, 0 warnings` |

---

## 第五章：核心命题 → 形式化定理 → 半年度证书 → 实证数据全链路溯源映射表

下表建立专项全部核心战略论断横跨 **实证先验层 (`data/`) → 博弈冲击层 (`debates/`) → 演绎定理层 (`USChinaCompetition.lean`) → 机器证书层 (`USChinaChronicleProofs.lean`) → 130k 仿真与编年史层** 的双向可审计索引：

| # | 十年竞争核心战略命题 | 2026 实证与冲击源 (`UC` / `GR-UC` / `BS-UC`) | 演绎博弈定理 (`USChinaCompetition.lean`) | 半年度证书主定理 (`USChinaChronicleProofs.lean`) | 130,000 轨 `[P20, P80]` 实测锚点与编年史落点 |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **M1** | **六层正交错配与硬脱钩双输分化** | `UC03–12`, `UC25–26`, `UC33–35` (`RC01`, `94%` 磁体) | [`six_layer_asymmetric_complementarity`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L86-L136) | [`usChinaAll23_all_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L653-L656) (`l5_l6_asymmetry_ok`) | `2026H2` 认知云美:中 `99.8 vs 80.9`，物理具身中:美 `111.0 vs 99.9`；全 23 截面中物理国力恒超美国（序章、第一编） |
| **M2** | **2032H2 佩雷斯安装期全局唯一停滞峰** | 对数池 `2472/4542/2986` + `GR-UC1/2/3` 阻抗累积 | [`regime_conditional_gap_theorem`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L714-L846) | [`perez_2032h2_stagnation_peak_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L690-L704) | $\mathcal{R}_S$ 从 `24.73%` 严格单调升至 **`2032H2` `36.27%`（唯一最大值）**，后单调回落至 `2037H2` `33.09%`（下卷 `2032H2`） |
| **M3** | **美五大云 `2029H1` FCF 折旧谷底与 `2036H2` 盈亏重返** | `UC41` `$780B` CapEx, `UC43`, `GR-UC1` (`72.5%`), `CC-UC1` | [`open_weight_commoditizes_closed_rent`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L178-L210) | [`us_hyperscaler_fcf_2029h1_trough_and_2036h2_breakeven`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L711-L724) | 算力 FCF 折旧覆盖率 `P50` 于 **`2029H1` 触底 `50.15% [43.3%, 60.8%]`**，至 **`2036H2` 重返 `105.73%`**（上卷 `2029H1` / 下卷 `2036H2`） |
| **M4** | **开源 `Open-W` 将基础模型 API 毛利从 `70%` 压至 `18.3%`** | `UC17–21`, `GR-UC5` (`76.5%`), `COR-07/08` | [`open_weight_commoditizes_closed_rent`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L178-L210) | [`open_weight_compresses_api_margin_70_to_18`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L770-L779) | 中系开源 Token 稳居 `60.0%–64.2%`；标准 API 毛利率 `P50` 从 `70.01%` 严格单调跌破 **`2033H2` `24.41%`** 至 **`2037H2` `18.28%`**（下卷 `2033H2`） |
| **M5** | **制裁催化国产替代 J-曲线于 `2031H1` 跨越 `90%`** | `UC11–16`, `GR-UC3`, `BS-UC1` (`35.2%`), `CC-UC3` | [`export_control_indigenization_j_curve`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L348-L427) | [`cn_compute_indigenization_crosses_90pct_2031h1`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L730-L745) | 新增国产化率 `P50` 从 `66.00%` 严格单调升至 **`2031H1` `90.15%`**（`2028H2` DUVi 破半 `53.14%`，`2033H1` EUV 破半 `54.16%`）（上卷 `2031H1`） |
| **M6** | **双死区竞速驱动美中有效算力比从 `7.65x` 收敛至 `2.81x`** | `UC05–10` (`60.8 mo` vs `15 mo`), `GR-UC2` (`55.8%`) | [`dual_deadzone_race_theorem`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L509-L560) | [`compute_ratio_narrows_765_to_273`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L753-L763) | 美中有效算力比 `P50` 从 `2026H2` `7.65x`（`2028H1` 峰值 `8.57x`）单调收敛至 **`2033H1` `4.37x`**、**`2037H1` `2.91x`**、**`2037H2` `2.81x [1.78x, 4.76x]`** |
| **M7** | **绿电+全光超节点补偿制程惩罚与 2036 中国 AI 耗电反超** | `UC01–04`, `UC13` (`CM384` 以电换硅) | [`power_price_compensates_fab_penalty_iff`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L252-L287) | [`cn_ai_electricity_overtakes_us_2036h1`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L807-L816) | 美中度电成本比升至 `2.45x`；中 AI 年耗电从 `138 vs 215 TWh` 于 **`2036H1` 实现 `P20` 反超与 `P50` 准平价，并于 `2036H2–2037H2`（`550 vs 529 TWh`）全面反超** |
| **M8** | **`2032H1` 中方人形 BOM 破 \$20k 与 `2037H2` `>10×` 存量统治** | `UC33–39`, `GR-UC4` (`81.9%`), `BS-UC3` (`33.7%`) | [`embodied_scissors_crossover`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L590-L650) | [`cn_humanoid_bom_pierces_20k_2032h1_and_10x_stock`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L786-L799) | 中人形 BOM `P50` 于 **`2032H1` 跌至 `$19.13k`**（`2037H2` `$10.61k` vs 美 `$34.98k`）；在役存量 **`1,183 万台 vs 美 109 万台`（`10.82×`）** |
| **M9** | **第三方摇摆市场双栈多归属占优与台海 MSAD 和平走廊** | `UC31`, `UC44`, `UC48`, `GR-UC6` (`80.1%`), `BS-UC4/6` | [`third_market_multihoming_and_msad_corridor`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L910-L950) | [`pure_regimes_2037h2_orthogonality_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L830-L846) | 全 `23` 截面摇摆国双栈多归属均值恒 `> 54%`（`2033H2` 达 `65.1%`）；`82.21%` 轨迹驻留和平竞合三走廊（第四、五编） |
| **M10** | **三大模态胜负翻转与 2037H2 四相区（`3321/2793/2107/1779`）** | `BS-UC2` (`22.0%`), `CC-UC2` (`19.76%` in $\mathcal{R}_E$) | [`regime_conditional_gap_theorem`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L714-L846) | [`phase2037h2_four_phase_partition_verified`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L670-L684) | Pure $\mathcal{R}_S$ 相区 II 占 `80.20%`（中双口径反超）；Pure $\mathcal{R}_L$ 相区 III 占 `58.69%`；Pure $\mathcal{R}_E$ 相区 I 占 `53.68%` 且断链相区 IV 升至 `26.76%` |

---

## 第六章：一键复现核验规程与 2027–2035 双边预注册证伪哨兵

### 6.1 标准一键复现与形式化机器核验命令

```bash
# 1. 复现 130,000 轨半年度耦合蒙特卡洛模拟（SEED = 20272037，耗时约 28 秒）
cd /home/antigravity/future-history/us_china_2027_2037/sim
python3 run_us_china_mc.py
python3 -m json.tool outputs/us_cn_ci60_2027_2037.json > /dev/null

# 2. 从单一真值 JSON 自动导出 867 行 Lean 4 半年度编年史证书模块
python3 export_us_cn_lean_certs.py

# 3. Lean 4.37.1 演绎博弈库与半年度证书库机器核验（确保 0 errors, 0 warnings, 0 sorry）
cd /home/antigravity/future-history/lean
~/.elan/bin/lake env lean FutureHistory/USChinaCompetition.lean
~/.elan/bin/lake build   # 由 Coordinator 集中门禁统一构建全库并核验 USChinaChronicleProofs.lean

# 4. 静态零违规扫描（确认零 sorry / admit / 裸 axiom / native_decide / unsafe / partial）
rg -n '\b(sorry|admit|native_decide|unsafe|partial)\b|^axiom\s+' \
  FutureHistory/USChinaCompetition.lean FutureHistory/USChinaChronicleProofs.lean
```

### 6.2 2027–2035 中美双边竞争八大预注册可证伪哨兵（`UC-F01..UC-F08`）

延续主库 [ARCHITECTURE.md](file:///home/antigravity/future-history/docs/ARCHITECTURE.md) §1.5 的证伪主义科学仪器原则，本专项登记 8 项季度/半年度可观测硬阈值，任何一项被现实数据击穿即触发对应定理前提切换与重校准：

| 哨兵 ID | 靶向层级与关联定理 | 2027–2035 高频可核查观测量 | 触发专项模型改写的硬证伪阈值 | 预注册参数/分支切换动作 |
| :---: | :--- | :--- | :--- | :--- |
| **`UC-F01`** | `L1` [`dual_deadzone_race_theorem`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L509-L560) | LBNL 美国大型负荷并网中位周期与 LPT 交付期 | 2029 年底前美联邦特许改革将并网周期压至 `< 18 个月` | 下调 `uUS` 死区步数，上修 `2031–2035` 美有效算力比走廊 |
| **`UC-F02`** | `L2` [`export_control_indigenization_j_curve`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L348-L427) | 中国本土新增 AI 算力国产化率与 SMIC 等效良率 | 全面放松管制恢复外商芯片倾销且 2031 年国产化率 `< 55%` | 切回 `yieldTrajNoEmbargo` Allee 陷阱分支 |
| **`UC-F03`** | `L2` `BS-UC1` / `cnEuvCumMeanBps` | 国产 LDP/LPP/SSMB EUV 整机或 3D 硅光量产进度 | 2030H1 前实现 `≥ 80 WPH`、`≥ 65%` 良率商业量产 | 提前激活 `BS-UC1`，将 `2035` 算力比压向 Pure $\mathcal{R}_S$ 下沿 |
| **`UC-F04`** | `L3` [`open_weight_commoditizes_closed_rent`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L178-L210) | OpenRouter/企业路由中系开源占比与前沿滞后月数 | 中系前沿滞后连续 4 个半年拉大至 `> 18 个月` 且开源份额 `< 25%` | 解除闭源 `limitApiPrice` 毛利封顶，切向 Pure $\mathcal{R}_E$ 相区 I |
| **`UC-F05`** | `L4` [`us_hyperscaler_fcf_2029h1_trough_and_2036h2_breakeven`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaChronicleProofs.lean#L711-L724) | 美国五大云商 AI 算力分部自由现金流折旧覆盖率 | `2028–2031` 期间 FCF 覆盖率全程稳居 `> 95%` 无凹谷 | 下调 `GR-UC1` 危险率与企业制度扩散摩擦常数 `UC29` |
| **`UC-F06`** | `L5` [`embodied_scissors_crossover`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L590-L650) | 美欧无稀土磁体电机量产成本与中美全尺寸人形机 BOM | 2032 年前美去中化人形机 BOM 跌破 `$30k` 且装机反超中国 | 同步触发主库 `R-F01`，解除重稀土永磁供应链不对称筹码 |
| **`UC-F07`** | `L6` [`third_market_multihoming_and_msad_corridor`](file:///home/antigravity/future-history/lean/FutureHistory/USChinaCompetition.lean#L910-L950) | 海湾/东盟/欧洲主权云与工业基建采购合同结构 | 次级制裁迫使 `> 65%` 摇摆经济体彻底清零双栈多归属（`tau > tau*`） | 将第三方市场从 `Multi-Homing` 均衡切换至双阵营硬铁幕分支 |
| **`UC-F08`** | `L6` `BS-UC2` / `BS-UC4` | 前沿实验室自我改进乘子 $m_{\text{rd}}$ 与台海晶圆地理集中度 | 2032 年前台海先进逻辑晶圆全球占比降至 `< 45%` | 重算 `MSADCorridorModel` 和平走廊边界，上调地缘脱钩风险预警 |
