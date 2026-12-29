# D2 经验基线报告：能源系统、计算热力学与物理空间约束（2015–2026，外推锚点 2027–2077）

**报告编号**：`FH-D2-ENERGY-PHYSICS-2026`  
**所属维度**：Domain 2 — 能源供给、热力学极限、具身制造与地外物理空间（支撑全局研究维度 D4 / D6 / D7）  
**基准时间**：$t_0 = 2026\text{-}12\text{-}29$  
**方法论约束**：严格遵循 [CHARTER.md](file:///home/antigravity/future-history/CHARTER.md) 四阶证据链条；所有历史数值、物理常数与学习率均经检索与 Python 数值验算核实；严禁科幻文学式无锚点外推。  

---

## 执行摘要（Executive Summary）

截至 2026 年底，全球文明的物理基底处于**三重结构性相变的前夜**：

1. **电力—算力耦合进入硬约束区**：2025 年全球一次能源消费首次突破 **600 EJ**（约 **19.0 TW** 连续功率，Sagan–Kardashev 指数 $K \approx 0.728$），全球发电量达 **32,202 TWh**（约 **3.68 TW** 平均电功率），总装机容量约 **10.5 TW**（其中可再生能源达 **5,149 GW**，占比 **49%**）。数据中心耗电在 2024 年为 **415 TWh**（1.5%），2025 年飙升 17% 至 **485 TWh**（AI 专项数据中心同比 +50%），IEA 2025/2026 基准情境预计 2030 年翻倍至 **945–950 TWh**（~3%）。与此同时，单体前沿 AI 集群 IT 功率密度自 2024 年中以来以 **10 个月倍增（2.3×/年）** 的速率扩张，2026 年底已突破 **1 GW**（xAI Colossus 2 达 **1,246 MW**，Anthropic–Amazon New Carlisle 达 **1,037 MW**）；而美国电网并网排队中位周期已拉长至 **60.8 个月（~5.1 年）**，大型电力变压器（LPT）交付周期达 **128 周–4 年**，物理电网成为算力扩张的第一道短期硬墙。
2. **新能源曲线主导增量，但核聚变远未进入“工程可信期”**：2025 年全球新增光伏装机 **647 GW**（发电量 2,778 TWh，十年增长超 10 倍，约每 3 年倍增），风电+光伏首次覆盖了全球 99% 的新增电力需求。然而，受资本成本、关税与供应链重定价影响，Lazard 2026 LCOE+（v19.0）显示所有新建设施成本反弹，光伏仍为最便宜新建电源（**\$40–\$98/MWh**，均值 \$69）。SMR 核电 FOAK 实测成本高企（Darlington BWRX-300 约 **US\$12,500/kW**，Natrium **\$11,600/kW**，Vogtle 3/4 实际 **\$15,000–16,500/kW**），远高于 DOE 的 NOAK 目标（\$3,600/kW）。商业核聚变融资 2026 年创纪录达 **\$4.48B**（累计 \$14.24B），但 ITER 首次等离子体已官方推迟至 **2034 年**、氘氚运行推迟至 **2039 年**（预算升至 €22B），行业问卷虽有 71% 乐观预期“2030 年代并网”，但校准后的贝叶斯工程概率中位值仍在 **2040–2048 年**。
3. **热力学与行星散热极限给出地外迁移的解析判据**：当前前沿 GPU（NVIDIA H100 → B200 → Vera Rubin VR200）能效已推进至 **$4.6 \times 10^{-14}$–$3.5 \times 10^{-13}\text{ J/FLOP}$**（FP4/FP8 峰值密度），但距室温（300 K）**兰道尔极限** $k_B T \ln 2 = 2.871 \times 10^{-21}\text{ J/bit}$ 仍相差 **7.2–8.1 个数量级**（约 $1.6 \times 10^{7}$–$1.2 \times 10^{8}\times$，按单比特擦除计）。即使忽略温室效应、仅计**直接废热通量（AHF）**，地球平均吸收太阳辐射为 **$238.2\text{ W/m}^2$**（总功率 **121.5 PW**）：当全球人为废热达到 **$0.5\text{–}1.0\text{ W/m}^2$**（总功率 **255–510 TW**，等效无反馈增温 +0.13–0.27 K、含气候反馈平衡增温 +0.41–0.81 K）时，触发区域水文/生物圈热污染告警；达到 **$2.0\text{–}3.7\text{ W/m}^2$**（**1,020–1,887 TW**，相当于 $\text{CO}_2$ 翻倍辐射强迫 +1.6–3.0 K）时，人类必须在热力学意义上**强制将新增高耗能算力与重工业迁出地球大气圈**。而在轨道真空中，受斯特藩–玻尔兹曼辐射定律约束（ISS 散热器实测仅 ~215 W/m²，连单机柜 140 kW 的 GB200 NVL72 都无法散热），当前 1 MW 轨道数据中心质量密度高达 **34–59 kg/kW**，只有当发射+制造总成本降至 **\$250–\$1,000/kg**（远低于 Falcon 9 报价 \$3,364/kg）且 Starship 全复用兑现时，才具备通用算力经济可行性。
4. **具身智能与冯·诺依曼自复制存在刚性时间下界**：2025 年全球工业机器人运行存量首次突破 **507.9 万台**（年装机 **60.3 万台**），人形机器人 2026 年前三季度出货突破 **3.8 万台**（中国厂商占 ~85%）。虽然 BOM 成本已从西方式供应链的 **\$131k** 被中国供应链压低至 **\$46k**（低端教育机 Unitree R1 AIR 降至 \$4,900），但单台通用人形机器人需 **2–4.5 kg 高性能 NdFeB 永磁体（含 35–79 g 镝 Dy）**，中国控制着全球 69% 稀土开采、91% 精炼磁材及 **94%** 烧结永磁体产能。在宏观能量回收周期（Solar-electrified 经济 EPBT **~1.4 年**）与精密执行器/矿山开发周期（矿山审批均值 17 年）双重约束下，不含分子纳米技术的冯·诺依曼自复制机器人系统**倍增周期物理下界 $\tau_{\min}$** 在初期被锚定于 **1.0–2.5 年**量级，显著慢于纯数字智能的认知倍增速度。

---

## 1. 全球电力、一次能源与数据中心能耗基线（2015–2026）

### 1.1 全球一次能源、发电量与装机结构（2015–2025/2026）

根据 [Energy Institute《Statistical Review of World Energy 2026》](https://www.carbonbrief.org/six-charts-show-how-clean-power-was-worlds-largest-source-of-new-energy-in-2025)、[Ember《Global Electricity Review 2026》](https://ember-energy.org/latest-insights/global-electricity-review-2026/)、[IEA《Electricity 2026》](https://www.iea.org/reports/electricity-2026/executive-summary) 及 [IRENA《Renewable Capacity Statistics 2026》](https://www.irena.org/-/media/Files/IRENA/Agency/Publication/2026/Mar/IRENA_DAT_RE_capacity_highlights_2026.pdf?)，截至 2025 年全年已审计统计数据与 2026 年推估基线如下：

| 年份 | 全球发电量 (TWh) | 同比增速 | 全球平均电功率 (TW) | 光伏发电量 (TWh) | 清洁电力占比 | 全球总装机推估 (GW) | 可再生能源装机 (GW) | 备注 / 关键里程碑 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **2015** | ~24,670¹ | +2.0% | 2.82 | 256 | ~33.5% | ~6,400 | ~1,850 | 巴黎协定签署；煤电占比 39.0% |
| **2020** | ~26,800 | −0.1% | 3.06 | ~855 | ~37.5% | ~7,800 | ~2,800 | 疫情导致化石发电短暂回落 |
| **2021** | ~28,300 | +5.6% | 3.23 | 1,023 | ~38.0% | ~8,200 | ~3,060 | 光伏占全球发电 3.7%，风电 6.6% |
| **2022** | ~29,100 | +2.8% | 3.32 | 1,333 | ~38.7% | ~8,600 | ~3,380 | 光伏进入 ~3 年倍增轨道 |
| **2023** | ~29,900 | +2.7% | 3.41 | ~1,630 | 39.4% | ~9,100 | ~3,870 | 全球新增光伏 456 GW |
| **2024** | 30,850–31,260 | +4.3% | 3.52–3.57 | 2,130 | 40.9% | ~9,800 | ~4,450 | 清洁电力自 1940s 后首次突破 40%；新增光伏 582–593 GW |
| **2025** | **32,202** | **+2.8%–3.0%** | **3.68** | **2,778** | **43.0%** | **~10,508**² | **5,149** | 光伏首超风电（+636 TWh/+30%）；新增光伏 **647 GW**；化石发电 −38 TWh (−0.2%)；煤电跌破 33.0% |
| **2026 (E)** | ~33,150–33,300 | ~3.0%–3.4% | ~3.79 | ~3,450–3,600 | ~44.5% | ~11,300 | ~5,900 | 光伏与风电预计同年双双超过核电（~2,765 TWh） |

*注¹：2015–2023 年历史总发电量参考 Ember 十年均值 +2.7%/yr（2015–2024）与 2024–2025 实测回推锚点，2024 年煤电 10,587 TWh (34.4%)、天然气 6,796 TWh (22.1%)、水电 4,417 TWh (14.4%)、核电 2,765 TWh (9.0%)、风电 2,497 TWh (8.1%)、光伏 2,130 TWh (6.9%)。*  
*注²：由 IRENA 2026 报告“2025 年底全球可再生能源装机 5,149 GW，占全球总装机容量 49%”反推得到总装机约 10,508 GW。*

**一次能源与电力化率基线（2025）**：
- **全球一次能源总供给**：**>600 EJ/年**（同比 +10 EJ / +1.7%），折合连续平均热功率：
  $$P_{\text{primary}, 2025} = \frac{6.0 \times 10^{20}\text{ J}}{365.25 \times 86,400\text{ s}} \approx 19.01\text{ TW}$$
- **化石能源占比**：创历史新低 **86.2%**（一次能源热当量口径），但因化石燃烧热机转换损失约 2/3，在有效终端功（Useful Work）口径下清洁电力占比远高于 13.8%。
- **电力需求增速背离**：2025 年全球电力需求增速 **+3.0%**，显著高于一次能源整体增速 **+1.7%**，反映工业、交通、建筑热泵与 AI 算力驱动的全面电气化进程。
- **卡尔达肖夫指数锚点**（采用 Carl Sagan 连续定义 $K = (\log_{10} P_{\text{W}} - 6)/10$）：
  - 一次能源口径（19.0 TW）：$K_{2025} = \mathbf{0.728}$
  - 电力口径（3.68 TW）：$K_{\text{elec}, 2025} = \mathbf{0.657}$

### 1.2 全球数据中心与 AI 算力耗电基线及 2030/2035 情景

综合 [IEA《Energy and AI》（2025 年 4 月）](https://www.iea.org/reports/energy-and-ai/energy-demand-from-ai)、[IEA《Key Questions on Energy and AI》（2026 年 4 月）](https://www.iea.org/reports/key-questions-on-energy-and-ai/executive-summary)、[IEA《World Energy Outlook 2026》（2026 年 11 月）](https://www.aiposthub.com/en/will-data-center-electricity-use-double-iea-s-2026-outlook-reveals-ai-grid-bottlenecks-and-opportunities-for-taiwanese-firms-en-e1ca77/) 以及 [Energy Institute 2026](https://www.carbonbrief.org/six-charts-show-how-clean-power-was-worlds-largest-source-of-new-energy-in-2025)：

| 指标 / 情景 | 2024 实测 | 2025 实测/估计 | 2030 预测 | 2035 预测 | 全球发电占比 | 年化增速 / 关键假设 |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **IEA 基准情景 (Base Case)** | 415 TWh（发电端 460 TWh） | **485 TWh**（+17% YoY） | **945–950 TWh**（WEO 2026: ~1,000 TWh） | **~1,200 TWh**（发电端 >1,300 TWh） | 2024: 1.5%<br>2030: **~3.0%** | 2024–2030 年均 **~15%/yr**；加速服务器（AI）年增 **30%/yr**（传统服务器 9%/yr） |
| **AI 专项数据中心** | — | 同比 **+50%** | 较 2025 年 **×3** | — | 占新增数据中心负荷 **~75%** | WEO 2026 STEPS 口径 |
| **IEA 腾飞情景 (Lift-Off)** | 415 TWh | 485 TWh | **>1,260 TWh** | **>1,700–1,720 TWh** | 2035: **4.4%** | 供应链弹性高、积极消除电网瓶颈；气电增量为 Headwinds 的 4 倍 |
| **IEA 高能效情景 (High Eff.)** | 415 TWh | 485 TWh | **~800 TWh** | **~970 TWh** | 2035: **2.6%** | 硬件/模型/散热能效大幅跃升，较 Base 节省 >15–20% |
| **IEA 逆风情景 (Headwinds)** | 415 TWh | 485 TWh | **~670 TWh** | **~700 TWh** | 2035: **<2.0%** | AI 采纳放缓 + 局部电网与设备瓶颈导致装机停滞 |
| **EI Statistical Review 2026 口径** | — | 占全球用电 **~2.0%**（占 2025 增量 **15%**） | — | — | 2025: ~2.0% (~640 TWh 含网络边界差异) | 边界定义较 IEA 更宽 |

**区域集中度与电功率当量**：
- 2025 年全球数据中心 **485 TWh/yr** 折合连续平均电功率为 **$55.4\text{ GW} = 0.0554\text{ TW}$**。
- 美、中两国合计贡献 2024–2030 全球数据中心增量需求的 **~80%**：美国增加约 **+240 TWh（+130%）**，占美国至 2030 年全部电力需求增量的近一半（2030 年耗电超过美国铝、钢、水泥与化工等所有高耗能制造业之和）；中国增加约 **+175 TWh（+170%）**。
- 若数据中心用电维持高增长而无物理迁移，则从 2025 年 **0.0554 TW** 出发抵达各功率里程碑的纯外推时间如下（Python 验算）：

| 数据中心用电年增速 $g_{\text{DC}}$ | 达到 **1 TW**（8,760 TWh/yr） | 达到 **10 TW**（~2.7× 当前全球总电） | 达到 **50 TW**（0.10 W/m² 告警） | 达到 **122 TW**（0.24 W/m² / 0.1% 太阳吸收） |
| :---: | :---: | :---: | :---: | :---: |
| **15%/yr** (IEA Base) | 2045.7 (+20.7 yr) | 2062.2 (+37.2 yr) | 2073.7 (+48.7 yr) | 2080.1 (+55.1 yr) |
| **25%/yr** | 2038.0 (+13.0 yr) | 2048.3 (+23.3 yr) | 2055.5 (+30.5 yr) | 2059.5 (+34.5 yr) |
| **30%/yr** (IEA AI 服务器) | 2036.0 (+11.0 yr) | 2044.8 (+19.8 yr) | 2050.9 (+25.9 yr) | 2054.3 (+29.3 yr) |
| **50%/yr** (2025 AI 实测) | **2032.1 (+7.1 yr)** | **2037.8 (+12.8 yr)** | **2041.8 (+16.8 yr)** | **2044.0 (+19.0 yr)** |

*结论*：在指数模态 $\mathcal{R}_E$（维持 30–50%/yr 的 AI 负荷增长）下，**2032–2036 年就会撞上 1 TW 的地面新增电力极限，2042–2051 年则会撞上行星级散热告警线**。

### 1.3 电网并网排队周期、变压器与输电网硬瓶颈

电网物理基础设施的响应时间常数比芯片迭代周期（1–2 年）慢 **3–8 倍**，构成 2026–2035 年的核心“制度—物理阻抗墙”：

1. **美国并网排队周期（[LBNL《Queued Up: 2026 Edition》](https://commercialbuildersandcontractors.com/data-center-power-interconnection/)）**：
   - 从提交并网申请到商业运行（COD）的全美中位总耗时：2010 年 **33.5 个月** → 2015 年 **37.8 个月** → 2025 年 **60.8 个月（~5.1 年）**，十年拉长 +23.0 个月。
   - 仅等待签署并网协议（Interconnection Agreement）的中位耗时即达 **44.8 个月**（ERCOT 最快 22.1 个月，SPP 高达 66.0 个月）。
   - 协议签署后至正式投产中位还需 **30.7 个月**（PJM 2025 年小样本高达 68.1 个月）。
2. **大型电力变压器（LPT）与燃气轮机供应链危机（[Wood Mackenzie](https://carnegieendowment.org/research/2026/12/transformer-shortage-demand-electricity-power-renewable) / [PwC 2026](https://shopsolarkits.com/blogs/learning-center/transformer-shortage-power-outages) / [Lazard 2026](https://www.utilitydive.com/news/renewables-remain-cheapest-lcoe-rising-lazard/825443/)）**：
   - 2019–2025 年 LPT 需求激增 **+116%**；2025 年美国面临 **30% LPT 短缺**和 10% 配电变压器短缺，2026 年 8 月 Wood Mackenzie 仍估计 **100 MVA+ 电力变压器存在 15% 市场缺口**。
   - 平均交付周期：Q2 2025 达 **128 周（2.5 年）**，最大规格升压/枢纽变压器（GSU/EHV）长达 **144 周至 4 年（208 周）**。
   - 价格通胀：LPT 价格较 2019 年上涨 **+77% 至 +80%**（受取向电工钢 GOES 产能制约）；重型燃气轮机单价被 Wood Mackenzie 预测至 2027 年底升至 **\$600/kW**（较 2019 年暴涨 **+195%**）。
3. **机柜级电力与热密度跃迁**：
   - 传统企业机柜：5–15 kW；DGX H100 (8×H100)：~10.2 kW/节点（4 节点/柜 ≈ 41 kW）；GB200 NVL72：**120–140 kW/柜**（强制全液冷）；Vera Rubin NVL72：**>250 kW/柜**（引入 800V DC 配电与 45°C 进水液冷，NVL576 单大厅达 **1.1 MW**）；2027 年 Rubin Ultra 路线图直指 **600 kW–1 MW/柜**（较传统机柜提升 60–100 倍）。

### 1.4 单一前沿 AI 集群功率演进（100 MW → 1 GW → 5 GW）

根据 [Epoch AI《Frontier Data Centers Hub》（2026 年 9 月与 12 月更新）](https://epoch.ai/data-insights/frontier-data-center-power) 基于卫星遥感与施工许可的实测数据，自 2024 年中以来，全球最大单一 AI 数据中心的 IT 功率记录呈现**每 10 个月倍增（$2.3\times$/年）**的指数爬坡：

| 时间节点 | 状态 | 领先集群名称 | 业主 / 核心租户 | IT 功率 (MW) | 相对 2024-08 倍数 |
| :--- | :---: | :--- | :--- | :---: | :---: |
| 2021-01 | 历史基准 | Microsoft Project Osmium | Microsoft / OpenAI | 48 | 0.20× |
| 2024-08 | 实测前沿 | Google Papillion | Google DeepMind | 237 | 1.00× |
| 2025-02 | 实测前沿 | xAI Colossus 1 (Memphis) | xAI / Anthropic | 278 | 1.17× |
| 2025-06 | 实测前沿 | Anthropic–Amazon New Carlisle | Amazon / Anthropic | 398 | 1.68× |
| 2025-12 | 实测前沿 | Anthropic–Amazon New Carlisle | Amazon / Anthropic | 626 | 2.64× |
| 2026-03 | 实测前沿 | Anthropic–Amazon New Carlisle | Amazon / Anthropic | 910 | 3.84× |
| 2026-06 | 实测前沿 | xAI Colossus 2 | xAI / Anthropic / Cursor | 946 | 3.99× |
| **2026-10/12** | **实测前沿** | **Colossus 2 / New Carlisle** | xAI / Amazon–Anthropic | **1,246 / 1,037** | **5.26×** |
| 2026-11 | 实测排名第3 | OpenAI Stargate Abilene | Oracle / OpenAI | 824–843 | 3.56× |
| 2026-12 | 实测排名第4/5 | Meta Prometheus / MS Fairwater ATL | Meta / Microsoft | 676–785 / 636 | ~3.0× |
| 2027-02 | 在建规划 | xAI Colossus 2 | xAI | 1,531 | 6.46× |
| 2028-01 | 在建规划 | Meta Hyperion | Meta | 1,676（2030 Q1: **2,064**） | 7.07× |
| 2028-05 | 在建规划 | Microsoft Fairwater Wisconsin | Microsoft / OpenAI | **2,263** | 9.55× |
| 2030+ 远期 | 行业路线图 | 核电/气电直连超级园区（5 GW 级） | 超大规模云厂商 / 主权基金 | **~5,000（规划）** | ~21× |

*关键注记*：从 **100 MW → 1 GW** 实际仅用了约 2.5 年（绕开公网、依赖离网燃气轮机、表后核电合址与超大型工期压缩）；但从 **1 GW → 5 GW** 单体集群，必须解决等效 **4–5 座大型 AP1000 核电机组**（或 15–20 GW 光伏 + 40–60 GWh 储能）的稳态基荷供电、超高电压变电站及冷却水耗散问题。

---

## 2. 能源供给曲线、学习率与核能/聚变时间表

### 2.1 Lazard 2026 LCOE+ 与 LCOS 实证基准

根据 [Lazard《LCOE+ v19.0》（2026 年 7 月）](https://www.utilitydive.com/news/renewables-remain-cheapest-lcoe-rising-lazard/825443/) 及 [RTO Insider 摘要](https://www.rtoinsider.com/136488-new-build-generation-lcoe-sharply-higher-2026/)，美国**无补贴**新建电源平准化度电成本（LCOE）如下：

| 发电 / 储能技术 | 2026 LCOE/LCOS 区间 (\$/MWh) | 2026 均值 (\$/MWh) | 同比 2025 变化 | 较 2009 变化 | 补贴敏感性 / 全球对比 |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **公用事业级光伏 (Utility Solar)** | **\$40–\$98** | **\$69** | +18% | **−81%** | 含 PTC 低端可降至 \$16/MWh |
| **陆上风电 (Onshore Wind)** | **\$37–\$99** | **\$68** | +11% | **−50%** | IRENA 2026 全球均值更低（区域 \$26–\$54/MWh） |
| **海上风电 (Offshore Wind)** | **\$105–\$167** | ~\$136 | 上涨 | — | 含 PTC 低端 \$77/MWh |
| **联合循环气电 (Gas CCGT)** | **\$51–\$129** | **\$90** | +15% | +9% | 15 年新高（燃料与燃机 CAPEX 双涨） |
| **调峰气电 (Gas Peaking)** | **\$144–\$276** | **\$210** | +5% | −24% | 短期数据中心备用电源边际价格锚点 |
| **新建大型核电 (Nuclear)** | **\$175–\$255** | ~\$215 | 上涨 | — | 既有运行核电边际成本极低 |
| **公用事业 4h 独立储能 (LCOS)** | **\$210–\$292**（美国无补贴） | — | 反转上涨 | — | 关税推高进口电芯；**BNEF 全球基准仅 ~\$78/MWh**（2025–2026） |

**反直觉的 2026 宏观信号**：虽然制造业学习曲线仍在下行，但美国市场因**高利率、贸易关税（50% 光伏/电池壁垒与 FEOC 限制）、燃机与变压器瓶颈**导致新建项目全成本在 2026 年阶段性抬头，形成“**中国制造业边际成本极低 vs 欧美落地资本成本飙升**”的双轨定价撕裂。

### 2.2 斯旺森定律（Swanson's Law）与光伏+储能扩展学习曲线

赖特学习曲线（Wright's Law）的标准数学形式为：
$$C(Q) = C_0 \left(\frac{Q}{Q_0}\right)^{b}, \qquad b = \log_2(1 - \text{LR})$$
其中 $Q$ 为累计出货量，$\text{LR}$ 为每倍增累计产量对应的价格下降率（Learning Rate）。

| 技术品类 | 经验学习率 $\text{LR}$ | 幂指数 $b$ | 产量每增 10× 成本因子 | 2025–2026 现货基准价 | 关键物理/材料边界 |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **光伏组件（经典 Swanson）** | **20%** | $-0.3219$ | $0.477$ (−52.3%) | PERC **\$0.10–\$0.11/W**（大宗） | 2026 N-type 占比 >70%；量产效率 TOPCon 24.5–25.2%、HJT 24.8–25.5% |
| **光伏组件（2010–2025 加速段）** | **~24%** | $-0.3959$ | $0.402$ (−59.8%) | TOPCon **\$0.12–\$0.15/W**<br>HJT **\$0.16–\$0.18/W** | **白银消耗硬约束**：2025 年 706 GW 组件消耗 **7,244 吨银（占全球总供给 21.4%）**，倒逼铜电镀替代（ITRPV 2026） |
| **锂离子电池包（全球平均）** | **18%–19%** | $-0.2863$ ~ $-0.3040$ | $0.497\text{–}0.517$ (−48~50%) | 2023: \$139 → 2024: \$115 → 2025: **\$108/kWh** → 2026: **\$117/kWh**（+5%） | [BNEF 2026](https://about.bnef.com/insights/clean-transport/battery-pack-prices-rise-5-to-117-per-kilowatt-hour-as-storage-demand-and-policy-changes-push-up-costs-bloombergnef/) 录得 2010 年以来第二次上涨（固定储能机架 \$89/kWh +23%，北美 \$145/kWh） |
| **固定式 BESS 交钥匙系统** | ~18%（系统端） | $-0.2863$ | ~0.517 | 2026 全球均值 **\$109/kWh**（−9% YoY） | 2025 年全球新增储能 **~250 GWh**（+46% YoY），足以平移新增光伏发电量的 14% |

**BOS（系统平衡成本）下限效应**：在光伏组件价格跌破 **\$0.10–\$0.13/W** 后，组件仅占公用事业电站总 CAPEX 的 15–25%；土地、支架、逆变器、施工人工、并网与融资成本主导后续 LCOE 下降斜率，导致 **LCOE 总学习率明显低于组件本身的学习率**（除非由具身机器人自动化安装与高压直流直连架构解锁）。

### 2.3 小型模块化反应堆（SMR）：FOAK 现实与 NOAK 目标鸿沟

综合 [2026 SMR 造价基准汇编](https://www.irecruit.co/guides/smr-construction-cost-per-kw) 与 [World Nuclear News](https://world-nuclear-news.org/articles/what-is-the-budget-for-canadas-first-smr-project)：

| 项目 / 基准 | 堆型 / 功率 | 总预算 / 状态 | 单位造价 (\$/kW) | 建设/许可周期节点 |
| :--- | :--- | :--- | :---: | :--- |
| **Vogtle 3 & 4（美国实际）** | AP1000 大堆 (~2.2 GW) | ~\$35B（已投产） | **\$15,000–\$16,500** | 历时 >10 年，超支超 100% |
| **NuScale CFPP（已取消）** | 6×77 MW = 462 MW | \$9.3B（2023-11 取消） | **\$20,139** | 较初始 \$5.3B 暴涨 +75% |
| **OPG Darlington（加拿大）** | 4×300 MW BWRX-300 (1.2 GW) | C\$20.9B（全含融资通胀） | **C\$17,400 ≈ US\$12,500** | G7 首个获批 SMR，首堆预计 2029–2030 |
| **TerraPower Natrium（美国）** | 345 MW 钠冷快堆+熔盐储能 | ≤\$4B（DOE 资助约半） | **\$11,600** | NRC 施工许可 2026-03；核岛开工 2026-04 |
| **DOE FOAK 理想基准** | 先进核电首堆 (Overnight) | DOE Liftoff 测算 | **\$6,200** | 假设良好工程执行（实际大幅突破） |
| **DOE NOAK 商业目标** | 标准化批量部署 (10–20 座后) | DOE Liftoff 测算 | **\$3,600** | 对应 LCOE ~\$60–\$80/MWh（竞争门槛） |

**形式化建模启示**：截至 2026 年底，SMR 尚未展现出任何低于传统大堆的工程学习曲线实证。2027–2035 年间，SMR 的有效并网增量受**核监管审批周期（3–6 年）、高丰度低浓铀（HALEU）燃料链瓶颈与 FOAK→NOAK 资本跨越**三重制约，**2032 年前难以大规模解决吉瓦级 AI 集群的边际供电缺口**。

### 2.4 商业核聚变：融资热潮、ITER 延迟与校准概率分布

- **私营聚变产业现状（[FIA《2026 Global Fusion Industry Report》](https://www.fusionindustryassociation.org/fusion-industry-attracts-record-annual-funding-of-4-48bn-raising-total-to-14-24bn/)，2026 年 7 月）**：
  - 56 家活跃私营聚变公司，过去 12 个月融资创纪录达 **\$4.48B**（同比 **+69%**），行业累计融资达 **\$14.24B**。代表性进展包括 CFS Series B2（\$863M，2025-08）、Helion Energy Series G（\$465M，2026-06）、Inertia 激光聚变 Series A（\$450M，2026-02）以及 General Fusion 成为全球首家上市聚变公司。
  - 行业自报调查：**71%** 的受访公司预计“在 2030 年代实现聚变电厂向电网供电”。主要工程阻滞集中在：**耐中子辐照第一壁材料、整机功率增益效率、氚自持增殖循环（TBR > 1.05）**。
- **公共大科学基准（[ITER 2026 年 12 月理事会更新](https://www.fusionenergynews.com/story/iter-first-plasma-timeline-officially-shifted-to-2034-in-io-board-update)）**：
  - 首次等离子体正式推迟至 **2034 年**（原 2016 基线为 2025 年），首次氘氚（D–T）聚变运行推迟至 **2039 年**（原 2035 年），总成本升至 **€22B**（较 2001 设计翻超 4 倍）。
- **去乐观偏见校准后的商业核聚变时间表先验分布**（首次实现 LCOE ≤ \$100/MWh、稳态供电 ≥ 100 MW 且连续运行 > 1 年的商业示范堆）：

| 里程碑事件 | P20（乐观早期） | P50（中位预期） | P80（保守延迟） | 2077 前未达成尾部 |
| :--- | :---: | :---: | :---: | :---: |
| 首个工程净输出电（$Q_e > 1$）示范 | 2033 | **2039** | 2046 | ~3% |
| 首个商业级可竞价并网电厂（FOAK） | 2038 | **2046** | 2056 | ~8% |
| 聚变占全球总发电量 **≥ 1%** | 2048 | **2058** | 2072 | ~15% |
| 聚变占全球总发电量 **≥ 10%** | 2060 | **2074+** | >2085 | ~40% |

*注：从首座商业聚变堆投产到占据全球 10% 发电量（按 2060 年全球 70,000+ TWh 计需 ~800 GW 以上聚变装机），即便不受技术障碍限制，仍需受工业资本周转与供应链倍增制约耗时 15–25 年。*

---

## 3. 计算热力学、行星散热极限与轨道算力迁移阈值

### 3.1 基本物理常数与兰道尔极限（Landauer Limit）

采用 CODATA 2022 / 2019 SI 精确定义常数：
- 玻尔兹曼常数：$k_B = 1.380649 \times 10^{-23}\text{ J/K}$
- 斯特藩–玻尔兹曼常数：$\sigma_{\text{SB}} = 5.670374419 \times 10^{-8}\text{ W/(m}^2\text{·K}^4\text{)}$
- 地球平均半径与表面积：$R_\oplus = 6.371 \times 10^6\text{ m}$，$A_\oplus = 4\pi R_\oplus^2 = 5.1006 \times 10^{14}\text{ m}^2$（陆地面积 $A_{\text{land}} = 1.489 \times 10^{14}\text{ m}^2$）
- 大气层顶太阳常数与地表吸收辐射（反照率 $\alpha = 0.30$）：$S_0 = 1,361\text{ W/m}^2$，总吸收功率 $P_{\odot,\text{abs}} = \mathbf{121.485\text{ PW}}$（$121,485\text{ TW}$），全球平均吸收通量 **$F_{\odot,\text{abs}} = 238.18\text{ W/m}^2$**。

不可逆逻辑擦除 1 比特信息的最小热耗散（兰道尔极限）为 $E_L(T) = k_B T \ln 2$：
- 室温基准（$T = 300\text{ K}$）：**$E_L(300\text{ K}) = 2.8710 \times 10^{-21}\text{ J/bit}$**（等效理论上限 **$3.483 \times 10^{20}\text{ ops/J}$**）
- 液冷芯片结温基准（$T = 350\text{ K}$）：**$E_L(350\text{ K}) = 3.3495 \times 10^{-21}\text{ J/bit}$**
- 宇宙微波背景极限（$T = 2.725\text{ K}$）：**$E_L(2.725\text{ K}) = 2.6078 \times 10^{-23}\text{ J/bit}$**
- 多比特等效下界（300 K）：FP4（4 bit 擦除）$1.148 \times 10^{-20}\text{ J}$；FP8（8 bit）$2.297 \times 10^{-20}\text{ J}$；FP16（16 bit）$4.594 \times 10^{-20}\text{ J}$。

### 3.2 当代前沿 GPU 能效（J/FLOP）距兰道尔极限的差距

由 NVIDIA 数据手册与 GTC 2026 公开规格（[CUDO Compute](https://www.cudocompute.com/blog/nvidias-blackwell-architecture-breaking-down-the-b100-b200-and-gb200)、[Barrack AI GTC 2026](https://blog.barrack.ai/nvidia-rubin-specs-architecture-2026/)、[Labo-LLM Roadmap](https://labo-llm.fr/en/infrastructure/nvidia-roadmap-vera-rubin/)）经 Python 精确核验：

| 芯片平台（发布年） | 标称 TDP (W) | 精度 / 稠密吞吐 (TFLOPS) | 理论峰值能效 (J/FLOP) | 距 300K 兰道尔极限 (1 bit) 倍数 | 对数差距 ($\log_{10}$) |
| :--- | :---: | :--- | :---: | :---: | :---: |
| V100 SXM2 (2017) | 300 | FP16 Tensor (125) | $2.400 \times 10^{-12}$ | $8.36 \times 10^{8}\times$ | $10^{8.92}$ |
| A100 SXM4 (2020) | 400 | FP16 Tensor (312) | $1.282 \times 10^{-12}$ | $4.47 \times 10^{8}\times$ | $10^{8.65}$ |
| H100 SXM5 (2022) | 700 | FP16 Tensor (989) | $7.078 \times 10^{-13}$ | $2.47 \times 10^{8}\times$ | $10^{8.39}$ |
| H100 SXM5 (2022) | 700 | FP8 Tensor (1,979) | $3.537 \times 10^{-13}$ | $1.23 \times 10^{8}\times$ | $10^{8.09}$ |
| B200 HGX (2024) | 1,000 | FP16 Tensor (2,250) | $4.444 \times 10^{-13}$ | $1.55 \times 10^{8}\times$ | $10^{8.19}$ |
| B200 HGX (2024) | 1,000 | FP8 Tensor (4,500) | $2.222 \times 10^{-13}$ | $7.74 \times 10^{7}\times$ | $10^{7.89}$ |
| B200 HGX (2024) | 1,000 | FP4 Tensor (9,000) | $1.111 \times 10^{-13}$ | $3.87 \times 10^{7}\times$ | $10^{7.59}$ |
| VR200 Rubin Max-Q (2026) | 1,800 | FP4 估算稠密 (~25,000) | $7.200 \times 10^{-14}$ | $2.51 \times 10^{7}\times$ | $10^{7.40}$ |
| VR200 Rubin Max-P (2026) | 2,300 | FP4 训练 (35,000 厂商口径) | $6.571 \times 10^{-14}$ | $2.29 \times 10^{7}\times$ | $10^{7.36}$ |
| VR200 Rubin 峰值 (2026) | 2,300 | FP4 推理 (50,000 厂商口径) | $4.600 \times 10^{-14}$ | $1.60 \times 10^{7}\times$ | $10^{7.20}$ |

*注：以上为片上满载理论峰值（不含 HBM 搬运、网络互联与 PUE 1.1–1.3 开销）；考虑实际模型利用率 MFU ~35–50% 与系统 PUE，真实端到端能耗比上表高 **2.5–4×**（即距 1-bit 兰道尔极限仍相差 **~7.6–8.7 个数量级**）。*

**库米定律（Koomey's Law）减速与抵达兰道尔极限的时间跨度**：
- 1946–2000 年历史能效倍增周期为 **1.57 年**（每十年 100×）；Dennard 缩放终结后（2000 年以来），[Koomey & Naffziger](https://en.wikipedia.org/wiki/Koomey%27s_law) 与后续 GPU 分析（[arXiv:2312.08595](https://arxiv.org/html/2312.08595v1)）证实 FP32/固定精度 CMOS 能效倍增周期已放缓至 **2.6–2.7 年**（每十年仅 ~16×）。
- 按当前 **7.20–7.89 个数量级**差距（合 **23.9–26.2 次倍增**）纯外推（不含量子/可逆计算突破）：
  - 若维持高速（1.57 年/倍增，主要靠低精度量化红利，即将触底）：**37.6–41.1 年**（2064–2068 年）；
  - 若遵循后摩尔 CMOS 律（2.6 年/倍增）：**62.2–68.1 年**（2088–2094 年）；
  - 若遭遇热噪声与漏电流硬墙（4.0 年/倍增）：**95.7–104.8 年**；
  - **可逆计算（Reversible Computing）例外**：理论上逻辑可逆门可绕开 $k_B T \ln 2$ 耗散，但其绝热充电速度与面积成本折中决定 2045 年前极难在通用 AI 训练上替代不可逆 CMOS。

### 3.3 地球生物圈废热容忍上限与地外算力迁移临界功率阈值

即便人类在 2040 年前实现 100% 零碳能源（光伏/核能/聚变），热力学第二定律强制要求：**一切用于计算与做功的自由能最终 100% 退化为低品位废热（Anthropogenic Heat Flux, AHF）并排入大气与海洋**。

当前基线（2025）：全球 600 EJ/yr 一次能源（19.01 TW）均摊至地球总表面积为 **$F_{\text{AHF}, 2025} = 0.0373\text{ W/m}^2$**（陆地均摊 **$0.128\text{ W/m}^2$**，全球百大城市平均高达 **19.6 W/m²**，参见 [Flanner 2009 / 全球 AHF 评估](https://www.researchgate.net/publication/344420029_Assessing_the_spatiotemporal_variation_in_anthropogenic_heat_and_its_impact_on_the_surface_thermal_environment_over_global_land_areas)）。

取大气层顶无反馈黑体辐射灵敏度 $\lambda_0 = 4 F_{\odot,\text{abs}} / T_{\text{eff}} = 3.74\text{ W/(m}^2\text{·K)}$（$T_{\text{eff}} = 255\text{ K}$），含水汽/反照率正反馈的气候平衡灵敏度（ECS ≈ 3.0 K / 3.7 W/m²）$\lambda_{\text{ECS}} \approx 1.23\text{ W/(m}^2\text{·K)}$：

| 行星废热通量阈值 $F_{\text{AHF}}$ (W/m²) | 对应全球总连续功率 $P_{\text{crit}}$ (TW) | 无反馈温升 $\Delta T_0$ (K) | 含反馈平衡温升 $\Delta T_{\text{ECS}}$ (K) | 物理 / 生态 / 工程状态定义 | 19 TW 基线以 2.3%/yr 抵达 | 19 TW 基线以 10%/yr 抵达 |
| :---: | :---: | :---: | :---: | :--- | :---: | :---: |
| **0.037** | **19.0 TW** | 0.01 K | 0.03 K | **2025 现状锚点**（气候变暖目前仍 92% 由 $\text{CO}_2$ 辐射强迫主导） | 0 yr | 0 yr |
| **0.10** | **51.0 TW** | 0.03 K | 0.08 K | **区域气候微扰线**（密集工业带/算力走廊热岛突破 +3–5°C） | 43 yr | 10 yr |
| **0.24** | **122.4 TW** | 0.06 K | 0.19 K | 太阳吸收通量的 **0.1%**；废热开始可测地扰动全球季风环流 | 82 yr | 20 yr |
| **0.50** | **255.0 TW** | 0.13 K | **0.41 K** | **地外迁移经济预警阈值**（$K \approx 0.841$；淡水冷却容量枯竭） | 114 yr | 27 yr |
| **1.00** | **510.1 TW** | 0.27 K | **0.81 K** | **硬强制迁移临界阈值（推荐模型边界 $P_{\text{mig}}$）**（$K \approx 0.871$） | 145 yr | 35 yr |
| **2.00–2.40** | **1,020–1,224 TW** | 0.54–0.64 K | **1.62–1.95 K** | **太阳吸收的 1%**；零碳情境下单独触发《巴黎协定》级温升 | 175–183 yr | 42–44 yr |
| **3.70** | **1,887 TW** | 0.99 K | **3.00 K** | **等效 $\text{CO}_2$ 浓度翻倍**（纯废热造成不可逆生态崩溃） | 202 yr | 48 yr |
| **238.2** | **121,485 TW (121.5 PW)** | ~64 K | 失控温室 | **等于地球吸收太阳能总量**（[Tom Murphy 物理极限](https://pubs.aip.org/aapt/pte/article/61/6/512/2908242/The-Physics-of-Limits)） | 385 yr | 92 yr |
| **~700** | **~3.6×10⁵ TW** | — | — | **海洋沸腾极限**（地表 288 K → 373 K 黑体辐射增量） | 433 yr | 103 yr |

**关键导出定理（面向 Lean 4 形式化）**：  
在任意零碳、零泄漏假设下，只要地面计算功率需求呈正指数增长率 $g > 0$，则地球生物圈废热容忍上限 $P_{\text{crit}} \in [255, 1,224]\text{ TW}$（中位锚点 **$510\text{ TW}$**，$1.0\text{ W/m}^2$）必然在有限时间 $t_{\text{mig}} = \frac{1}{g}\ln(P_{\text{crit}}/P_0)$ 内被击穿。若指数模态 $\mathcal{R}_E$ 维持地面算力 25–30%/yr 扩张，即使不考虑电网阻塞，也将在 **2050–2056 年**强制触发大规模轨道/月球/地外算力迁移。

### 3.4 太空发射成本曲线（Starship）与轨道算力散热物理

**发射成本实证与 2026 年里程碑**：
- 历史锚点：航天飞机时代 **\$54,500/kg**；[FactsFigs 2026 汇总](https://factsfigs.com/projects/technology/cost-to-launch-per-kg-to-orbit)：非猎鹰系 30 款火箭中位报价 **\$12,719/kg**（2026 美元）。
- SpaceX Falcon 9（2026 报价表）：专发 \$74M / 22,000 kg = **\$3,364/kg**（2018 年折现 \$3,604/kg，几乎未降价）；拼车（Rideshare）2026 年 **\$7,000/kg**（2027 涨至 \$7,500/kg）。
- **SpaceX Starship（截至 2026 年 12 月 22 日）**：已在 Flight 14 首次入轨，并在 **[Flight 16（2026-12-21/22）](https://aeromorning.com/en/the-new-economics-of-access-to-low-earth-orbit-starships-full-recovery-milestone-challenges-the-traditional-launch-model/) 达成人类史上首次轨道级火箭完整双级回收**！但尚无商业付费客户发射记录（首家命名客户 Space Cargo 预计 2028 年）与公开定价表。马斯克给出的远期完全复用内部成本目标为 **\$20–\$100/kg**（基于 100 t 运力、单发成本 \$2M–\$10M），经验预测 2030 年代商业报价落在 **\$100–\$500/kg** 区间。

**真空辐射散热的斯特藩–玻尔兹曼严苛约束**：  
真空中无对流与传导，废热只能通过双面红外辐射板排散：$q_{\text{rad}} = 2 \varepsilon \sigma_{\text{SB}} T^4$（忽略地球红外反照与太阳直照寄生吸收的理想下界，$\varepsilon = 0.90$）：

| 散热器工作温度 $T$ (K / °C) | 单面辐射通量 (W/m²) | 双面理想通量 (W/m²) | 每 MW 热负荷需散热面积 (m²/MW) | 按 5 kg/m² 计单位质量 (kg/kW) |
| :---: | :---: | :---: | :---: | :---: |
| 300 K (27°C) | 413 | 827 | **1,210 m²** | 6.05 kg/kW |
| 330 K (57°C) | 605 | 1,210 | **826 m²** | 4.13 kg/kW |
| 350 K (77°C) | 766 | 1,532 | **653 m²** | 3.26 kg/kW |
| 373 K (100°C) | 988 | 1,976 | **506 m²** | 2.53 kg/kW |
| 400 K (127°C) | 1,306 | 2,613 | **383 m²** | 1.91 kg/kW |

*工程现实对比*：**国际空间站（ISS）**是人类已发射的最大主动热控系统，其散热板面积 **325 m²**，实际排热能力仅 **70 kW（~215 W/m²）**——**甚至不足以冷却地面上单个 140 kW 的 GB200 NVL72 机柜**！

**轨道数据中心系统经济性盈亏判据（[Turyshev, arXiv:2604.27197, 2026-04](https://arxiv.org/abs/2604.27197)）**：
- 2025–2026 年在轨验证里程碑：Starcloud（2025-11 发射 60 kg 卫星搭载 5 颗 GPU 含首颗在轨 H100）；中国“三体计算星座”（2025-05 12 颗卫星、5 PFLOPS、100 Gbps 星间激光链路）。
- **1 MW 级高光照轨道算力锚点物理核算**：期初光伏面积 $A_{\text{PV}}^{\text{BOL}} = 5.64 \times 10^3\text{ m}^2$，散热器面积 $A_{\text{rad}} = 2.50 \times 10^3\text{ m}^2$；光伏+储能+散热质量达 **29.4 kg/kW**，计入星体固定结构后总比质量 **$m_{\text{kW}} = 34\text{–}59\text{ kg/kW}$**（若计入可维护性冗余，[arXiv:2608.27499](https://arxiv.org/abs/2608.27499) 估算达 **50–75 kg/kW**）。
- **发射+建造成本硬阈值**：对照地面数据中心 CAPEX（\$10,000–\$40,000/kW），在 $m_{\text{kW}} \approx 40\text{ kg/kW}$ 时，**发射加卫星制造总成本必须低于 \$250–\$1,000/kg**（比当前 Falcon 9 仅发射费 \$3,364/kg 还低 **3.4–13.5 倍**），尚不含测控通信带宽成本与在轨抗辐射寿命折损。

---

## 4. 具身智能、关键矿产与自复制倍增周期下界

### 4.1 全球工业与人形机器人存量、出货与 BOM 成本曲线

1. **工业机器人基座（[IFR《World Robotics 2026》](https://ifr.org/ifr-press-releases/news/five-million-robots-now-operate-in-factories-globally)，2026 年 9 月）**：
   - 2025 年全球新增安装量：**603,307 台**（同比 **+11%**，历史上首次突破 60 万台；2024 年为 54.2 万台）。
   - 2025 年底全球在运存量：**5,079,078 台**（同比 **+9%**，历史上首次突破 500 万台）。
   - 历史经验倍增周期：全球工业机器人存量上一次翻倍耗时约 **6 年**（年均复合 ~12%）。
2. **人形机器人量产元年（2025–2026，[Counterpoint Research](https://humanoid.guide/humanoid-robot-shipments-top-38000-as-service-demand-grows/) / Omdia）**：
   - 2025 年全球安装量约 **16,000 台**（智元 AGIBOT >5,100 台，宇树 Unitree 5,500+ 台）。
   - 2026 年上半年出货量超 **22,000 台**（同比 **+272%–300%**），Q3 单季超 **16,000 台**，2026 年前 9 个月累计突破 **38,000 台**（中国前五大厂商占 **~85%**）。
3. **人形机器人价格与 BOM 分化曲线（2023–2026）**：
   - 公开标价区间（2026 年 11 月，[The Mimic](https://themimic.io/articles/humanoid-robot-price-2026)）：Unitree H1（2023: \$90,000）→ Unitree G1（2024–2026: **\$13,500–\$16,000**）→ Unitree R1 AIR（2025–2026: **\$4,900–\$5,900**）；1X NEO 家用机（\$20,000 买断或 \$499/月）。
   - 工业级全尺寸人形机 BOM（[StockCrock / Humanoid MegaHub 2026](https://www.humanoidmegahub.com/news/optimus-costs-usa-vs-china)）：使用成熟中国供应链约为 **\$46,000**（远期目标 \$17k–\$25k），若完全剔除中国供应链则飙升至 **\$131,000（2.85× 地缘溢价）**。
   - **执行器占 BOM 40%–60%**：每台工业人形机含 28–40 个机电执行器（Tesla Optimus Gen 2 约 28 个，Boston Dynamics Atlas 约 40 个）；行星滚柱丝杠（PRS）单台约 14 根、占总 BOM ~20%（当前单根 ~\$200–\$300，中国产线扩产后目标 2–3 年内降至 <\$50）；谐波减速器仍由日本 Harmonic Drive（全球份额 ~58%）垄断高端 >100 Nm 市场，中国绿的/来福等国产替代率已突破 35–60%。

### 4.2 关键矿产供给约束与指数扩张天花板

据 [USGS《Mineral Commodity Summaries 2026》](https://pubs.usgs.gov/publication/mcs2026)（2025 全球矿山产量）与行业物料清单实测（[Humanoid.guide](https://humanoid.guide/rare-earth-magnets-humanoid-robot-joints/) / [S&P Global 2026](https://www.spglobal.com/energy/en/news-research/latest-news/metals/021926-robot-rise-could-be-slowed-by-metals-shortage-analysts)）：

| 关键材料 | 2025 全球矿产年产量 | 地缘集中度 / 政策冲击 | 单台工业人形机典型消耗 | 占全球年产量 100% 时理论年产上限 | 占 10% 份额时现实年产上限 |
| :--- | :---: | :--- | :---: | :---: | :---: |
| **铜 (Copper)** | **2,300 万吨** | 2025 被美国列为关键矿产；矿山审批周期均值 **17 年** | ~8–15 kg（取 10 kg，电机+线束） | 23 亿台/年 | 2.3 亿台/年 |
| **锂 (Lithium)** | **290,000 吨**（金属当量） | 2020–2025 增 >3×；已探明资源 1.5 亿吨 | ~0.35 kg Li（3 kWh 电池包） | 8.29 亿台/年 | 8,286 万台/年 |
| **稀土氧化物 (REO)** | **390,000 吨** | 中国采矿 **69%**（27 万吨）、精炼磁材 **91%**、烧结磁体 **94%** | 2–4.5 kg NdFeB 磁体（~1.05 kg NdPr） | ~8,100 万台/年（NdPr 口径） | **~810 万台/年** |
| **重稀土镝 (Dy)** | ~2,000–3,500 吨/年 | 2025-04 中国管制出口，2025-05 输美磁体暴跌 **−93%** | **35–79 g/台**（防高温退磁，取 60 g） | ~3,333–5,833 万台/年 | **333–583 万台/年** |

*材料学结论*：在“千万台级”以前，矿产总量不会卡死人形机器人；但一旦向**“亿台级”（替代全球数亿制造业/服务业劳动力）**扩张，**重稀土镝/铽、高精度 NdFeB 烧结磁体产能、行星滚柱丝杠加工母机（螺纹磨床）与电力铜网**将成为刚性锁喉点，迫使技术路线转向铁氧体/励磁/磁阻无稀土电机（牺牲扭矩重量比）。

### 4.3 冯·诺依曼自复制机器人倍增周期下界（$\tau_{\min}$）

在纯物理与能量守恒框架下，评估“机器制造机器”的最小倍增周期 $\tau_{\text{dup}}$（参照 [LessWrong《The Industrial Explosion》](https://www.lesswrong.com/posts/Na2CBmNY7otypEmto/the-industrial-explosion) 与 [Defenses in Depth《The AI Industrial Explosion — Part 4: Cheap power》, 2026-06](https://defensesindepth.bio/the-ai-industrial-explosion-part-4-cheap-power/)）：

1. **当前物理基线倍增速度**：全球工业机器人存量每 **6 年**翻倍；历史需求爆发型标准化硬件（光伏组件、智能手机、EV）的规模倍增周期约为 **~2 年**。
2. **能量回收时间（EPBT）硬下界**：在电气化（光伏驱动）的全自动闭合工业系统中，电力生产本身成为最紧绑定部门，**能量回收时间下界约为 1.4 年**（最大指数系统增长率 $g_{\max} \approx 1.08\text{ yr}^{-1}$）；即使投入产出模型中把能源设为完全免费，受运输、建筑、炼冶与装配延迟约束，最大可持续增长率也仅升至 **$1.5\text{ yr}^{-1}$**。
3. **资本自复制比下界**：以当前先进工厂的“年增加值 / 物理资本存量”及人形机器人“等效人力年产出 / 造价”估计，在缺乏分子级原子精确制造（APM）条件下，**完全自治机器人集群的初始自复制倍增周期 $\tau_{\min}$ 处于 1.0–2.5 年区间**（而非数周或数月）。
4. **“认知爆炸”与“工业爆炸”的时滞解耦**：数字 AI 智能体可以在算力就绪后瞬间复制百万份并发执行；而物理自复制必须受物流延迟（每个供应链层级 1–10 天死区时间）、高纯金属冶炼焓变、晶圆厂洁净室建造（2–3 年）及矿山周期约束。因此，**即便在最激进的 $\mathcal{R}_E$ 指数模态下，具身物理扩张仍将显著滞后于数字认知扩张 5–15 年**。

---

## 5. 三大演化分支下的物理参数约束耦合

依据 [CHARTER.md](file:///home/antigravity/future-history/CHARTER.md) 定义的三大 AI 演化模态（2027–2077）：

```mermaid
flowchart LR
    A["2026 经验锚点<br/>总发电 32.2k TWh / AI DC 485 TWh<br/>GPU 5e-14 J/FLOP / 机器人 5.08M"] --> RS["R_S 停滞模态<br/>DC 负荷 2032 见顶 ~700-900 TWh<br/>电网/散热不触及行星墙<br/>地面清洁能源慢速替换"]
    A --> RL["R_L 线性模态<br/>DC 稳增 8-12%/yr → 2050 达 ~3-6k TWh<br/>SMR 2035+ 缓步补位<br/>轨道算力局限于边缘/军事"]
    A --> RE["R_E 指数模态<br/>DC 需求 25-40%/yr 撞击电网墙<br/>2035 达 1-2 TW / 2050 逼近 255-510 TW 行星热限<br/>强制触发 Starship + 轨道/月球工业外迁"]
```

- **模态 $\mathcal{R}_S$（停滞 / Plateau）**：算力资本开支放缓，数据中心能耗在 2030–2035 年落入 IEA Headwinds–High Efficiency 走廊（**700–970 TWh**）；光伏+储能继续以 18–24% 学习率替换化石能源；核聚变商业化大幅推迟至 2055 年后；行星废热保持在 $<0.1\text{ W/m}^2$；太空算力停留在小规模在轨预处理。
- **模态 $\mathcal{R}_L$（线性增长 / Linear）**：电力与变压器瓶颈通过表后燃气轮机、风光储微网与 2035 年后批量化 SMR 逐步缓解；数据中心用电占全球比例在 2050 年升至 **8%–15%**（约 3,500–8,000 TWh）；具身人形机器人以 3–4 年倍增周期扩张，2050 年存量达 **3,000 万–1.2 亿台**；轨道发射成本降至 \$200–\$600/kg，启动商业试点。
- **模态 $\mathcal{R}_E$（指数增长 / Physical Saturation）**：AI 驱动自动化光伏/变压器/晶圆厂建设及材料发现（无稀土高扭矩电机、高温散热材料），突破短期电网墙；但在 **2045–2060 年**间必然依次触及三大物理硬边界：**（1）重稀土/铜矿产开采率墙、（2）全球淡水与 255–510 TW（0.5–1.0 W/m²）生物圈废热墙、（3）$10^7\times$ 兰道尔极限逼近下的硅基能耗墙**，从而迫使文明向轨道太阳能源（戴森云前驱）、月球原位制造（ISRU）及可逆/超导低能耗计算范式跃迁。

---

## 6. 结构化先验参数表（供 Python 蒙特卡洛引擎与 Lean 4 定理直接引用）

> 置信区间口径：**中心 60% 置信区间 `[P20, P80]`**，中位值 `P50`；所有参数标注单位、数学类型（常数/初始值/速率/阈值）与真实文献来源 URL。

| 参数 ID | 物理/工程变量名称 | 符号 | 单位 | 均值 / 基准 | P20 | P50 | P80 | 适用模态 / 分布假设 | 权威出处 URL |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `PHYS_KB_T_LN2` | 室温 (300 K) 兰道尔极限 | $E_L(300)$ | J/bit | `2.871e-21` | `2.871e-21` | `2.871e-21` | `2.871e-21` | 精确物理常数 (CODATA) | [arXiv:2506.10876](https://arxiv.org/html/2506.10876v2) |
| `PHYS_SIGMA_SB` | 斯特藩–玻尔兹曼常数 | $\sigma_{\text{SB}}$ | W/(m²·K⁴) | `5.6704e-8` | `5.6704e-8` | `5.6704e-8` | `5.6704e-8` | 精确物理常数 (SI 2019) | [Turyshev 2026](https://arxiv.org/abs/2604.27197) |
| `PHYS_SOLAR_ABS` | 地球总吸收太阳辐射功率 | $P_{\odot,\text{abs}}$ | TW | `121,485` | `121,000` | `121,485` | `122,000` | 物理常数 ($\alpha=0.30$) | [AIP Physics of Limits](https://pubs.aip.org/aapt/pte/article/61/6/512/2908242/The-Physics-of-Limits) |
| `EN_PRIM_2025` | 2025 全球一次能源连续功率 | $P_{\text{prim},0}$ | TW | `19.01` | `18.8` | `19.0` | `19.8` | 经验基线 (>600 EJ) | [Carbon Brief / EI 2026](https://www.carbonbrief.org/six-charts-show-how-clean-power-was-worlds-largest-source-of-new-energy-in-2025) |
| `EN_ELEC_GEN_2025` | 2025 全球总发电量 | $E_{\text{tot},0}$ | TWh/yr | `32,202` | `31,800` | `32,202` | `32,600` | 经验基线 (+3.0% YoY) | [EI Stat Review 2026](https://assets.kpmg.com/content/dam/kpmgsites/au/pdf/2026/statistical-review-of-world-energy.pdf) |
| `EN_CAP_TOT_2025` | 2025 全球总装机功率 | $C_{\text{tot},0}$ | GW | `10,508` | `10,200` | `10,508` | `10,800` | 反推自 IRENA (RE=49%) | [IRENA 2026](https://www.irena.org/-/media/Files/IRENA/Agency/Publication/2026/Mar/IRENA_DAT_RE_capacity_highlights_2026.pdf?) |
| `EN_CAP_RE_2025` | 2025 全球可再生装机功率 | $C_{\text{RE},0}$ | GW | `5,149` | `5,050` | `5,149` | `5,250` | 经验基线 | [IRENA 2026](https://www.irena.org/-/media/Files/IRENA/Agency/Publication/2026/Mar/IRENA_DAT_RE_capacity_highlights_2026.pdf?) |
| `EN_SOLAR_ADD_2025` | 2025 全球新增光伏装机 | $\Delta C_{\text{PV},0}$ | GW/yr | `647` | `593` | `647` | `706` | 经验基线 (+11% YoY) | [Ember GER 2026](https://ember-energy.org/latest-insights/global-electricity-review-2026/2025-in-review/) |
| `EN_SOLAR_GEN_2025` | 2025 全球光伏发电量 | $E_{\text{PV},0}$ | TWh/yr | `2,778` | `2,720` | `2,778` | `2,830` | 经验基线 (+30% YoY) | [Ember GER 2026](https://ember-energy.org/latest-insights/global-electricity-review-2026/) |
| `DC_ELEC_2025` | 2025 全球数据中心耗电量 | $E_{\text{DC},0}$ | TWh/yr | `485` | `450` | `485` | `560` | 经验基线 (EI 口径更高) | [IEA Key Qs 2026](https://www.iea.org/reports/key-questions-on-energy-and-ai/executive-summary) |
| `DC_ELEC_2030` | 2030 全球数据中心耗电量 | $E_{\text{DC},2030}$ | TWh/yr | `950` | `720` | `950` | `1,260` | 对数正态 / IEA 情景包络 | [IEA Energy & AI 2025](https://www.iea.org/reports/energy-and-ai/energy-demand-from-ai) |
| `DC_CLUSTER_DOUBLING` | 单体前沿集群 IT 功率倍增周期 | $\tau_{\text{cluster}}$ | months | `10` | `9` | `10` | `16` | 2024–2026 实测 10 月倍增 | [Epoch AI 2026](https://epoch.ai/data-insights/frontier-data-center-power) |
| `GRID_QUEUE_US` | 美国并网排队中位周期 | $t_{\text{queue}}$ | months | `60.8` | `42` | `60.8` | `78` | 经验基线 (ERCOT 较快) | [LBNL Queued Up 2026](https://commercialbuildersandcontractors.com/data-center-power-interconnection/) |
| `GRID_LPT_LEAD` | 大型电力变压器交付周期 | $t_{\text{LPT}}$ | weeks | `128` | `96` | `128` | `208` | 经验基线 (特大型达 4 yr) | [Wood Mac / PwC 2026](https://shopsolarkits.com/blogs/learning-center/transformer-shortage-power-outages) |
| `LCOE_SOLAR_2026` | 2026 美国无补贴光伏 LCOE | $\text{LCOE}_{\text{PV}}$ | \$/MWh | `69` | `45` | `69` | `92` | Lazard v19.0 区间 | [Utility Dive / Lazard](https://www.utilitydive.com/news/renewables-remain-cheapest-lcoe-rising-lazard/825443/) |
| `LCOE_CCGT_2026` | 2026 美国新建气电 LCOE | $\text{LCOE}_{\text{CCGT}}$ | \$/MWh | `90` | `62` | `90` | `118` | Lazard v19.0 区间 | [RTO Insider / Lazard](https://www.rtoinsider.com/136488-new-build-generation-lcoe-sharply-higher-2026/) |
| `LCOE_NUC_2026` | 2026 美国新建核电 LCOE | $\text{LCOE}_{\text{Nuc}}$ | \$/MWh | `215` | `175` | `215` | `255` | Lazard v19.0 区间 | [Utility Dive / Lazard](https://www.utilitydive.com/news/renewables-remain-cheapest-lcoe-rising-lazard/825443/) |
| `LR_PV_MODULE` | 光伏组件赖特学习率 | $\text{LR}_{\text{PV}}$ | % / doubling | `22` | `19` | `22` | `25` | Swanson 扩展实证 | [Swanson's Law](https://en.wikipedia.org/wiki/Swanson%27s_law) |
| `LR_BESS_PACK` | 锂电储能包赖特学习率 | $\text{LR}_{\text{BESS}}$ | % / doubling | `18.5` | `15` | `18.5` | `22` | 历史经验曲线 (2026 扰动) | [BNEF 2026](https://about.bnef.com/insights/clean-transport/battery-pack-prices-rise-5-to-117-per-kilowatt-hour-as-storage-demand-and-policy-changes-push-up-costs-bloombergnef/) |
| `BESS_PACK_2026` | 2026 全球电池包均价 | $C_{\text{BESS},0}$ | \$/kWh | `117` | `89` | `117` | `145` | 2026 实测 (固定机架 \$89) | [BNEF Dec 2026](https://about.bnef.com/insights/clean-transport/battery-pack-prices-rise-5-to-117-per-kilowatt-hour-as-storage-demand-and-policy-changes-push-up-costs-bloombergnef/) |
| `SMR_CAPEX_FOAK` | SMR 首堆单位造价 | $K_{\text{SMR,FOAK}}$ | \$/kW | `12,500` | `8,500` | `12,500` | `16,500` | Darlington/Natrium 校准 | [iRecruit Benchmarks](https://www.irecruit.co/guides/smr-construction-cost-per-kw) |
| `SMR_CAPEX_NOAK` | SMR 第 N 堆稳态目标造价 | $K_{\text{SMR,NOAK}}$ | \$/kW | `4,800` | `3,600` | `4,800` | `6,800` | 2035–2045 先验 | [DOE Liftoff via iRecruit](https://www.irecruit.co/guides/smr-construction-cost-per-kw) |
| `FUSION_YR_FOAK` | 商业核聚变首座可竞价电厂年份 | $Y_{\text{fus,FOAK}}$ | year | `2047` | `2038` | `2046` | `2056` | 贝叶斯去偏 (ITER 2039 D-T) | [FIA 2026](https://www.fusionindustryassociation.org/fusion-industry-attracts-record-annual-funding-of-4-48bn-raising-total-to-14-24bn/) / [ITER](https://www.fusionenergynews.com/story/iter-first-plasma-timeline-officially-shifted-to-2034-in-io-board-update) |
| `GPU_J_PER_FLOP_2026` | 前沿 GPU 理论峰值能效 (FP4/FP8) | $\eta_{\text{GPU},0}$ | J/FLOP | `1.1e-13` | `4.6e-14` | `1.1e-13` | `3.5e-13` | Rubin→H100 全口径 | [Barrack GTC 2026](https://blog.barrack.ai/nvidia-rubin-specs-architecture-2026/) / [CUDO](https://www.cudocompute.com/blog/nvidias-blackwell-architecture-breaking-down-the-b100-b200-and-gb200) |
| `KOOMEY_DOUBLING` | 后摩尔硬件能效倍增周期 | $\tau_{\text{Koomey}}$ | years | `2.6` | `1.9` | `2.6` | `3.8` | 2000–2026 CMOS 经验律 | [arXiv:2312.08595](https://arxiv.org/html/2312.08595v1) |
| `BIO_HEAT_CRIT_FLUX` | 行星生物圈废热强制外迁通量 | $F_{\text{crit}}$ | W/m² | `1.0` | `0.50` | `1.00` | `2.40` | 气候反馈阈值 (0.2%–1% 太阳) | [Flanner / Murphy](https://pubs.aip.org/aapt/pte/article/61/6/512/2908242/The-Physics-of-Limits) |
| `BIO_HEAT_CRIT_PW` | 行星废热临界总功率 | $P_{\text{crit}}$ | TW | `510` | `255` | `510` | `1,224` | $F_{\text{crit}} \times A_\oplus$ | 推导常数（已 Python 验算） |
| `LAUNCH_COST_2026` | 2026 商业入轨报价 (Falcon 9) | $c_{\text{LEO},0}$ | \$/kg | `3,364` | `2,500` | `3,364` | `7,000` | 专发 vs 拼车实测 | [FactsFigs 2026](https://factsfigs.com/projects/technology/cost-to-launch-per-kg-to-orbit) |
| `LAUNCH_COST_2035` | 2035 Starship 商业入轨先验 | $c_{\text{LEO},35}$ | \$/kg | `280` | `100` | `250` | `600` | Flight 16 双级回收后校准 | [AeroMorning 2026](https://aeromorning.com/en/the-new-economics-of-access-to-low-earth-orbit-starships-full-recovery-milestone-challenges-the-traditional-launch-model/) |
| `ODC_SPECIFIC_MASS` | 轨道数据中心系统比质量 | $m_{\text{kW}}$ | kg/kW | `45` | `34` | `45` | `70` | 1 MW 锚点含结构/维护 | [Turyshev arXiv:2604.27197](https://arxiv.org/abs/2604.27197) / [arXiv:2608.27499](https://arxiv.org/abs/2608.27499) |
| `ODC_BREAKEVEN_COST` | 轨道算力发射+建造盈亏临界成本 | $c_{\text{ODC}^*}$ | \$/kg | `550` | `250` | `550` | `1,000` | 对标地面 \$10–40k/kW | [Turyshev arXiv:2604.27197](https://arxiv.org/abs/2604.27197) |
| `ROB_IND_STOCK_2025` | 2025 全球工业机器人运行存量 | $N_{\text{ind},0}$ | units | `5,079,078` | `5.0e6` | `5.08e6` | `5.2e6` | IFR 实测 (+9% YoY) | [IFR WR 2026](https://ifr.org/ifr-press-releases/news/five-million-robots-now-operate-in-factories-globally) |
| `ROB_HUM_SHIP_2026` | 2026 全球人形机器人年出货量 | $S_{\text{hum},0}$ | units/yr | `55,000` | `45,000` | `55,000` | `65,000` | Q1–Q3 实测 >38,000 外推 | [Humanoid.guide / Counterpoint](https://humanoid.guide/humanoid-robot-shipments-top-38000-as-service-demand-grows/) |
| `ROB_HUM_BOM_2026` | 全尺寸工业人形机 BOM (中/西) | $\text{BOM}_{\text{hum}}$ | \$/unit | `46,000` | `22,000` | `46,000` | `131,000` | 中国链 \$46k vs 西方链 \$131k | [Humanoid MegaHub 2026](https://www.humanoidmegahub.com/news/optimus-costs-usa-vs-china) |
| `ROB_NDFEB_UNIT` | 单台人形机器人 NdFeB 磁体用量 | $m_{\text{NdFeB}}$ | kg/unit | `3.5` | `2.0` | `3.5` | `4.5` | 含 35–79 g 重稀土镝 Dy | [Humanoid.guide 2026](https://humanoid.guide/rare-earth-magnets-humanoid-robot-joints/) |
| `MAT_CU_PROD_2025` | 2025 全球铜矿年产量 | $Q_{\text{Cu},0}$ | Mt/yr | `23.0` | `22.5` | `23.0` | `23.5` | USGS MCS 2026 | [USGS MCS 2026](https://pubs.usgs.gov/periodicals/mcs2026/mcs2026-copper.pdf) |
| `MAT_LI_PROD_2025` | 2025 全球锂矿年产量 | $Q_{\text{Li},0}$ | kt/yr | `290` | `280` | `290` | `310` | USGS MCS 2026 | [USGS MCS 2026](https://pubs.usgs.gov/publication/mcs2026) |
| `MAT_REO_PROD_2025` | 2025 全球稀土氧化物年产量 | $Q_{\text{REO},0}$ | kt/yr | `390` | `375` | `390` | `410` | USGS MCS 2026 (中国 69%) | [USGS Rare Earths 2026](https://pubs.usgs.gov/periodicals/mcs2026/mcs2026-rare-earths.pdf) |
| `VON_NEUMANN_TAU` | 机器人自复制倍增周期物理下界 | $\tau_{\min}$ | years | `1.5` | `1.0` | `1.4` | `2.5` | 电气化经济 EPBT ≈ 1.4 yr | [Defenses in Depth 2026](https://defensesindepth.bio/the-ai-industrial-explosion-part-4-cheap-power/) / [LessWrong](https://www.lesswrong.com/posts/Na2CBmNY7otypEmto/the-industrial-explosion) |

---

## 7. 权威文献索引（Verified Reference URLs）

1. IEA (2025), *Energy and AI* — https://www.iea.org/reports/energy-and-ai
2. IEA (2026), *Key Questions on Energy and AI* — https://www.iea.org/reports/key-questions-on-energy-and-ai/executive-summary
3. IEA (2026), *Electricity 2026* — https://www.iea.org/reports/electricity-2026/executive-summary
4. Ember (2026), *Global Electricity Review 2026* — https://ember-energy.org/latest-insights/global-electricity-review-2026/
5. Energy Institute (2026), *Statistical Review of World Energy 2026* (via Carbon Brief & KPMG) — https://www.carbonbrief.org/six-charts-show-how-clean-power-was-worlds-largest-source-of-new-energy-in-2025
6. IRENA (2026), *Renewable Capacity Highlights 2026* — https://www.irena.org/-/media/Files/IRENA/Agency/Publication/2026/Mar/IRENA_DAT_RE_capacity_highlights_2026.pdf?
7. LBNL (2026), *Queued Up: 2026 Edition* (via regional summary) — https://commercialbuildersandcontractors.com/data-center-power-interconnection/
8. Carnegie Endowment / Wood Mackenzie (2026), *A Transformer Shortage Threatens the Age of Electricity* — https://carnegieendowment.org/research/2026/12/transformer-shortage-demand-electricity-power-renewable
9. Epoch AI (2026), *Frontier Data Centers Hub* — https://epoch.ai/data-insights/frontier-data-center-power
10. Lazard (2026), *LCOE+ v19.0* (via Utility Dive & RTO Insider) — https://www.utilitydive.com/news/renewables-remain-cheapest-lcoe-rising-lazard/825443/
11. BloombergNEF (2026), *2026 Lithium-Ion Battery Price Survey* — https://about.bnef.com/insights/clean-transport/battery-pack-prices-rise-5-to-117-per-kilowatt-hour-as-storage-demand-and-policy-changes-push-up-costs-bloombergnef/
12. iRecruit / DOE / OPG / TerraPower (2026), *SMR Construction Cost per kW: 2026 Benchmarks* — https://www.irecruit.co/guides/smr-construction-cost-per-kw
13. Fusion Industry Association (2026), *Global Fusion Industry Report 2026* — https://www.fusionindustryassociation.org/fusion-industry-attracts-record-annual-funding-of-4-48bn-raising-total-to-14-24bn/
14. Fusion Energy News (Dec 2026), *ITER First Plasma Officially Shifted to 2034* — https://www.fusionenergynews.com/story/iter-first-plasma-timeline-officially-shifted-to-2034-in-io-board-update
15. Turyshev, S. G. (2026), *Orbital Data Centers: Spacecraft Constraints and Economic Viability* — https://arxiv.org/abs/2604.27197
16. arXiv:2608.27499 (2026), *Operations, Maintenance, and Industrial Scaling of MW-Class Orbital Data Centers* — https://arxiv.org/abs/2608.27499
17. AeroMorning (Dec 2026), *Starship Flight 16 Full Recovery Milestone* — https://aeromorning.com/en/the-new-economics-of-access-to-low-earth-orbit-starships-full-recovery-milestone-challenges-the-traditional-launch-model/
18. Murphy, T. W. (2023), *The Physics of Limits*, AIP — https://pubs.aip.org/aapt/pte/article/61/6/512/2908242/The-Physics-of-Limits
19. IFR (Sep 2026), *World Robotics 2026 Report* — https://ifr.org/ifr-press-releases/news/five-million-robots-now-operate-in-factories-globally
20. USGS (2026), *Mineral Commodity Summaries 2026* — https://pubs.usgs.gov/publication/mcs2026
21. Defenses in Depth (2026), *The AI Industrial Explosion — Part 4: Cheap Power* — https://defensesindepth.bio/the-ai-industrial-explosion-part-4-cheap-power/
22. LessWrong (2025), *The Industrial Explosion* — https://www.lesswrong.com/posts/Na2CBmNY7otypEmto/the-industrial-explosion
