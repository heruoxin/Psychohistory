# D3 经验基线报告：宏观经济、劳动替代与资本分配（t₀ = 2026-12-29）

> **维度**：D3 经济与分配秩序 ｜ **作者**：data-macro（Swarm Domain 3）｜ **状态**：Wave-1 原始数据（raw）
> **用途**：为 Lean 4 演绎轨（`FutureHistory/*`）与 Python 蒙特卡洛概率轨（`sim/`）提供可溯源的初值、方程与先验。
> **证据分级**：`[A]` 官方统计/一手数据（本次直接检索或 API 拉取）；`[B]` 同行评议/NBER 工作论文；`[C]` 行业数据/二手汇编；`[E]` 本报告推导或估计（需红队核验）。
> **数据拉取说明**：IMF 数据通过 `https://www.imf.org/external/datamapper/api/v1/<INDICATOR>` 于 2026-12-29 直接拉取（WEO October 2026 vintage）。2026 年值为 IMF 估计/预测，非最终核算值。

---

## 0. 执行摘要（核心方程与临界点）

| # | 结论 | 数学表达 | 证据 |
|---|---|---|---|
| K1 | 美国非农企业劳动份额创 1947 年以来最低 | $s_L^{US}(2026Q2)=52.8\%$；1980Q4 = 63.4% | [A] BLS |
| K2 | 全球劳动收入份额缓慢下行 | $s_L^{W}$: 53.0%(2014) → 52.4%(2024)，斜率 ≈ −0.06 pp/yr | [A] ILO |
| K3 | 美国劳动份额斜率加速 | 1980–2026: −0.23 pp/yr；2000–2026: −0.39 pp/yr；2024Q4–2026Q2: −1.33 pp/yr | [A]+[E] |
| K4 | 工资-自动化竞赛条件 | $\dot w/w=\tfrac{1}{\sigma}\big[g_y-\tfrac{\dot\theta}{1-\theta}\big]+\tfrac{\sigma-1}{\sigma}g_{A_L}$ | [E]（Korinek–Suh 2024 精神） |
| K5 | 平均工资低于生存线临界 | $w<\bar w \iff s_L<\bar w/y$；美国 $s_L^\*\approx 8\%$，全球（含赡养）$\approx 4\%$；底部十分位工人美国 $s_L^\*\approx 27\%$ | [E] |
| K6 | 完全替代（σ→∞）工资上限 | $w(t)\le c_{AI}(t)=c_0\,e^{-(g_{hw}+g_{alg})t}$（算力平价工资天花板） | [B]+[E] |
| K7 | 后劳动税基 UBI 财政可行域 | $\varphi\le \tau^\*(\varepsilon)(1-s_L)+\tau_L s_L-g_0-(r-g)d$，$\tau^\*=1/(1+\varepsilon)$ | [E] |
| K8 | 可行 UBI 上限（GDP 份额） | ε=1, s_L=0.25 → φ_max ≈ 25%；ε=2 → φ_max ≈ 12.5% | [E] |
| K9 | 全球债务 | 世界政府总债务/GDP: 94.6%(2026) → 100.3%(2030)；美 126.8%、日 199.4%、中 104.4%（IMF 增广口径 ≈135%） | [A] IMF |
| K10 | 爆炸增长下 r−g 反转风险 | Euler: $r=\rho+\gamma g$ ⇒ $r-g=\rho+(\gamma-1)g$；γ>1 时高增长恶化债务动态 | [B]+[E] |

---

## 1. 全球宏观基线（1980–2026）

### 1.1 全球 GDP（名义、PPP、实际增长）[A]

数据：IMF WEO Oct-2026（API 拉取）。单位：十亿美元（名义）/十亿国际元（PPP，当期价）。

| 指标 | 1980 | 1990 | 2000 | 2010 | 2019 | 2024 | 2025 | 2026E | 2030P |
|---|---|---|---|---|---|---|---|---|---|
| 世界名义 GDP | 11,287 | 22,864 | 34,338 | 67,159 | 88,465 | 111,906 | 118,485 | **128,004** | 154,724 |
| 发达经济体名义 | 8,542 | 18,515 | 27,049 | 43,797 | 52,698 | 65,603 | 69,605 | 74,235 | 87,129 |
| 新兴/发展中名义 | 2,746 | 4,349 | 7,289 | 23,362 | 35,767 | 46,303 | 48,880 | 53,769 | 67,595 |
| 世界 PPP GDP | 13,227 | 27,444 | 50,194 | 88,250 | 140,623 | 198,532 | 210,790 | **224,262** | 278,107 |
| 美国 GDP（PPP=名义） | 2,857 | 5,963 | 10,251 | 15,049 | 21,540 | 29,381 | 30,861 | **32,642** | 38,605 |
| 中国 PPP | 273 | 998 | 3,347 | 11,256 | 24,778 | 38,290 | 41,261 | 44,555 | 56,424 |
| 中国名义 | 307 | 395 | 1,224 | 6,193 | 14,581 | 18,929 | 19,626 | 21,546 | 27,081 |
| 日本名义 | 1,155 | 3,259 | 5,042 | 5,812 | 5,246 | 4,208 | 4,453 | 4,342 | 4,879 |
| 印度 PPP | 361 | 934 | 1,971 | 4,661 | 9,741 | 15,680 | 17,351 | 19,193 | 27,399 |

**PPP 世界份额（%）**：美国 21.7(1990) → 14.6(2026)；中国 3.6(1990) → 19.9(2026)；印度 3.4 → 8.6；发达经济体合计 65.0 → 39.1。

**实际 GDP 几何平均增长率（%/yr，IMF NGDP_RPCH，本报告计算）**：

| 区域 | 1980s | 1990s | 2000s | 2010s | 2020–26 | 1980–2026 |
|---|---|---|---|---|---|---|
| 世界（PPP 权重） | 3.17 | 3.03 | 3.70 | 3.70 | 3.00 | **3.34** |
| 发达经济体 | 3.13 | 2.71 | 1.83 | 2.07 | 1.83 | 2.34 |
| 新兴/发展中 | 3.26 | 3.53 | 5.87 | 5.03 | 3.78 | 4.32 |
| 美国 | 3.10 | 3.22 | 1.90 | 2.40 | 2.42 | 2.62 |
| 中国 | 9.70 | 10.10 | 10.35 | 7.67 | 4.83 | 8.75 |
| 日本 | 4.34 | 1.41 | 0.45 | 1.29 | 0.46 | 1.65 |
| 欧元区 | — | 2.04 | 1.37 | 1.42 | 1.08 | 1.48（1991–） |
| 印度 | 5.68 | 5.75 | 6.27 | 6.64 | 5.71 | 6.03 |

**2026–2027 短期**：IMF（2026-10）预测全球增长 3.1%(2026) → 3.4%(2027)，全球通胀 4.7%(2026)；风险偏下行，明确列出“对 AI 预期的重新评估”为下行风险、“AI 投资与生产率超预期”为上行风险。[A]

> **基线事实 F1**：五十年来全球实际增长在 3.0–3.7%/yr 的窄带内运行（“Kaldor-稳定”）；任何 >5%/yr 的持续全球增长在 1980–2026 样本中从未出现。这是 $\mathcal R_E$ 模态必须克服的历史先验。

### 1.2 TFP 与索洛悖论实证 [A]/[B]

美国 BLS（私人非农企业部门，2026-03-19 发布，2026-11-20 修订）：

| 区间/年份 | TFP 增长 | 劳动生产率增长 | 产出增长 | 资本投入 |
|---|---|---|---|---|
| 2007–2019 周期 | 0.6%/yr | — | 2.1%/yr | — |
| 2019–2025 周期 | **1.0%/yr** | — | 2.7%/yr | 2.6%/yr (2019–24) |
| 2024 | 1.5% | 3.0% | — | 2.7% |
| 2025 | **0.8%** | 2.2% | 2.6% | 2.7% |
| 2026Q3（季调年化，劳动生产率） | — | **4.9%** | — | — |

- 无形资本（IPP）对资本投入增长贡献 1.6 pp（2024，占 2.7% 的 >1/2），其中 R&D 0.7 pp、预装软件次之；信息处理设备贡献 0.3 pp 且连续两年减速。[A]
- **索洛悖论的 2026 版本**：AI 资本支出巨大（美国四大超大规模云厂商 capex 2025 ≈ \$416B，2026 计划 ≈ \$725–835B，约占美国 GDP 的 2.2–2.6%）[C]，但年度 TFP 仍处 0.8–1.5% 区间。2026Q3 劳动生产率 4.9% 是首个可能的拐点信号，单季数据噪声大。
- **微观时间节省**：St. Louis Fed 调查显示 GenAI 用户平均节省约 5.4% 工时（2025）[A]；若采用率 ~40%，宏观潜在劳动生产率水平效应 ≈ 1–2%（一次性），与 Acemoglu (2024) 十年 TFP +0.66%（≤0.53% 调整后）、GDP +0.93–1.16% 同量级 [B]。
- **历史参照（[B]，Fernald 系列，近似）**：美国 TFP 1995–2004 IT 繁荣期 ≈ 1.5%/yr，2004 后回落至 ≈ 0.5%/yr——通用目的技术（GPT）的 J 曲线滞后约 10–15 年（Brynjolfsson–Rock–Syverson “Productivity J-Curve”）。

**形式化（Hulten 定理 + Acemoglu 2024 任务加总）**：
$$
\Delta\ln \mathrm{TFP}\;=\;\sum_i \frac{p_i y_i}{Y}\,\Delta\ln A_i \;\approx\; \bar\pi\cdot \mathrm{GDPshare}(\text{AI-impacted tasks}),
$$
Acemoglu 校准：暴露任务 ≈ 20% × 可盈利自动化 ≈ 23% ⇒ ≈ 4.6% 任务；平均成本节省 $\bar\pi\approx 14.4\%$ ⇒ $\Delta\ln\mathrm{TFP}\approx 0.66\%$（10 年）。
**红队点**：该式为一阶近似，排除了（i）新任务创造，（ii）AI 加速 R&D（$\dot A$ 内生化），（iii）σ>1 下的再配置收益——三者正是 $\mathcal R_L/\mathcal R_E$ 与 Acemoglu 分歧所在。

### 1.3 劳动收入份额 $s_L$ 的长期下行斜率 [A]

**(a) 美国非农企业部门（BLS，季度，1947Q1–2026Q2）**

| 时点 | $s_L$ | 时点 | $s_L$ |
|---|---|---|---|
| 1960Q4（峰） | 66.2 | 2010Q1 | 56.2 |
| 1980Q4 | 63.4 | 2019Q4 | 56.3 |
| 1990Q4 | 63.1 | 2020Q2（疫情尖峰） | 58.9 |
| 2000Q4 | 62.8 | 2024Q4 | 54.8 |
| 2005Q4 | 58.8 | 2025Q4 | 54.1 |
| 2007Q4 | 59.0 | 2026Q1 | 53.6 |
| 2009Q4 | 57.1 | **2026Q2** | **52.8（历史最低）** |

线性斜率（[E] 端点法）：
- 1980Q4→2026Q2：$(52.8-63.4)/45.5\approx -0.23$ pp/yr
- 2000Q4→2026Q2：$(52.8-62.8)/25.5\approx -0.39$ pp/yr
- 2024Q4→2026Q2：$(52.8-54.8)/1.5\approx -1.33$ pp/yr（**与 GenAI 扩散时间吻合，但不足以识别因果**）

**(b) 全球（ILO 模型估计）**：53.0%(2014) → 52.4%(2024)。ILO WESO 2024 将其部分归因于自动化/AI 与资本深化。[A]
**(c) 跨国长期**：Karabarbounis & Neiman (QJE 2014)：1975–2012 全球企业部门劳动份额下降约 5 pp，约一半可由投资品相对价格下降 25% 在 σ≈1.25 下解释。[B] Karabarbounis (2023, NBER w31854)：美国 1929–2022 下降约 5 pp，二战后约 7 pp。[B]
**(d) 年轻劳动者“金丝雀”**：Brynjolfsson–Chandar–Chen（2026-08 修订，ADP 薪资数据）：22–25 岁高 AI 暴露职业就业较对照组低约 19%（2025-07 为 15%）；调整主要通过减少招聘而非裁员，且集中于“自动化型”而非“互补型”使用；尚无经济体层面的广泛替代。[B]

> **基线事实 F2**：$s_L$ 在 1980–2026 呈“台阶式下行”——每次衰退后下一台阶（2001、2008、2023–26）。蒙特卡洛建议采用带跳跃的漂移过程：$ds_L=\mu_s\,dt+\sigma_s\,dW-J\,dN_t$。

### 1.4 不平等与资本集中度 [A]/[B]

World Inequality Report 2026（WIL，2025-12 发布）：
- 全球收入：Top 10% 收入 > 其余 90% 之和；Bottom 50% < 10%。
- 全球财富：Top 10% ≈ 75%；Bottom 50% ≈ 2%。
- **Top 0.001%（< 6 万人）财富份额：≈ 4%(1995) → > 6%(2025)**，为 Bottom 50% 的约 3 倍。
- 亿万/亿级富豪财富 1990 年代以来年增 ≈ 8%，约为 Bottom 50% 增速的 2 倍。
- 对亿万富豪/亿级富豪征全球最低税可得 0.45–1.11% 世界 GDP。
- Top 1% 全球财富份额：≈ 38%（WIR 2022 口径，[B] 近似）；美国 Top 1% 财富份额 ≈ 31%、Top 0.1% ≈ 14%（Fed DFA 近期季度，[C] 近似，待核验）。
- Gini（近似，[C]）：全球个人间收入 Gini ≈ 0.67（WID）；美国家庭收入 Gini ≈ 0.48（Census）；中国 ≈ 0.46–0.47（NBS）。

**资本集中的动力学方程（Piketty r>g 机制的随机版本）** [E]：
个人财富 $a_i$ 遵循 $da_i=[(r_i-g)a_i+y_{L,i}-c_i]dt+\sigma_r a_i\,dW_i$。当 $r_i$ 随财富递增（规模收益/AI 资本超额回报）时，平稳分布为帕累托尾，尾指数
$$
\zeta \;=\; 1-\frac{2(\bar r-g-\bar c)}{\sigma_r^2}\quad(\text{Gabaix–Lasry–Lions–Moll 型}),
$$
$\zeta$ 下降 ⇒ Top 份额上升：Top-$p$ 份额 $S(p)=p^{1-1/\zeta}$。若 AI 资本回报 $r_{AI}-g$ 扩大 1 pp，$\zeta$ 从 1.5 降至 ≈1.3，Top 1% 份额 $0.01^{1-1/1.5}=21.5\%\to 0.01^{1-1/1.3}=34.6\%$（数值示意）。

### 1.5 主权债务与财政利息负担 [A]

**一般政府总债务/GDP（%，IMF WEO Oct-2026）**

| 经济体 | 2007 | 2019 | 2020 | 2024 | 2025 | **2026E** | 2030P | 2031P |
|---|---|---|---|---|---|---|---|---|
| 世界 | 59.8 | 82.2 | 97.5 | 91.9 | 94.0 | **94.6** | 100.3 | 101.5 |
| 发达经济体 | 70.1 | 100.9 | 119.3 | 107.4 | 108.2 | 107.8 | 113.5 | 115.2 |
| 新兴/发展中 | 35.0 | 54.5 | 64.7 | 69.9 | 73.7 | 76.2 | 83.3 | 84.2 |
| 美国 | 65.0 | 108.8 | 132.6 | 122.3 | 124.4 | **126.8** | 140.7 | 145.0 |
| 日本 | 150.4 | 206.3 | 228.8 | 213.6 | 204.8 | **199.4** | 190.1 | 188.9 |
| 中国（WEO 口径） | 28.8 | 59.9 | 70.6 | 90.5 | 98.6 | **104.4** | 119.5 | 122.1 |
| 意大利 | 103.5 | 133.9 | 154.4 | 134.7 | 137.1 | 137.9 | 135.8 | 135.6 |
| 法国 | 65.5 | 98.2 | 114.9 | 112.6 | 115.5 | 118.5 | 123.2 | 123.6 |
| 德国 | 63.7 | 58.3 | 67.5 | 61.4 | 62.7 | 64.6 | 73.6 | 75.6 |
| 英国 | 43.1 | 84.5 | 104.4 | 99.4 | 102.1 | 102.0 | 100.9 | 100.2 |
| 欧元区 | 65.8 | 83.1 | 95.9 | 86.3 | 87.3 | 88.0 | 89.9 | 90.4 |
| 印度 | 75.4 | 76.5 | 90.4 | 84.8 | 84.3 | 83.1 | 77.0 | 75.1 |
| 巴西 | 63.0 | 87.1 | 96.0 | 87.0 | 93.3 | 97.0 | 104.5 | 105.3 |

**一般政府净借贷/GDP（%，2026E）**：美国 −8.5；中国 −8.0；印度 −7.5；巴西 −8.1；法国 −5.4；德国 −4.3；英国 −3.8；意大利 −2.9；日本 −1.4；世界 −5.5。

**补充口径**：
- 欧元区（EA21）Eurostat 2026Q2：88.8%。[A]
- 中国 IMF“增广债务”（含地方融资平台）：2025 Article IV 表列序列 97.5, 98.7, 104.2, 111.3, 117.0, 126.6, 135.3, 141.5, 146.2, 150.0, 153.7（本报告推断对应 2020–2030，即 2026 ≈ 135%、2030 ≈ 154%）；IMF 称仅在约 160% 处稳定。[A]（年份对齐为 [E]）
- IMF Fiscal Monitor（2026-04）：全球公共债务 2025 年略低于 94%，预计 2029 年达 100%（比前次预测早一年）；美国一般政府赤字 7–8% GDP，利息支出 2031 年逼近 5% GDP。[A]

**美国联邦财政（CBO 2026-02 基线）** [A]：
- 赤字 \$1.9T（5.8% GDP，FY2026）→ \$3.1T（6.7%，2036）；50 年均值 3.8%。
- 公众持有债务 101%(2026) → 120%(2036)，超过二战后 106% 纪录。
- 收入 17.5% GDP；支出 23.3% GDP。
- 净利息：FY2026 ≈ \$1.1T（CRFB）；CBO 预测 2036 年 4.6% GDP。
- **利息/收入比**：$\approx 1.1/(0.175\times 31.9)\approx 19.7\%$ [E]（联邦每 \$5 税收约 \$1 付息）。

**债务动力学基本方程** [E]：
$$
\dot d=(r-g)\,d-pb,\qquad d^\*_{\text{stable}}\iff pb=(r-g)d .
$$
美国 2026：$d\approx1.0$，$r-g\approx0\sim+0.5$ pp，初级赤字 ≈ 2.5% ⇒ $\dot d\approx +2.5$ pp/yr，与 CBO 101→120% 吻合。

> **基线事实 F3**：2026 年主要经济体（美、法、英、中、巴）均处于初级赤字 + r−g 不再显著为负的组合，**这是 AI 冲击前的财政初始条件**：任何依赖“劳动税基”的再分配扩张都从已透支的起点出发。

---

## 2. CES 与任务自动化生产函数校准

### 2.1 替代弹性 σ 的实证文献 [B]

| 来源 | 对象 | 估计 σ | 备注 |
|---|---|---|---|
| Karabarbounis & Neiman (2014 QJE) | 总资本–劳动 | **≈1.25** | 跨国投资品价格变动识别 |
| Piketty & Zucman (2014 QJE) | 财富–收入 | 1.2–1.6 | 由 β 上升 + α 上升推断 |
| Oberfield & Raval (2021 Ecta) | 总资本–劳动（微观加总） | **≈0.5–0.7** | 美国制造业工厂数据 |
| Gechert–Havranek–Irsova–Kolcunova (2022 RED) | 121 篇 3186 估计的元分析 | 均值 0.9 → **校正发表偏误后 ≈0.3** | 拒绝 Cobb-Douglas |
| DeCanio (2016, J. Macroecon.) | 机器人–劳动 | 工资下降需 σ ≳ 1.7–2.1 | 美国数据显示接近阈值 |
| Acemoglu & Restrepo (2020 JPE) | 工业机器人 | 每千名工人 +1 台机器人 ⇒ 就业/人口 −0.2 pp，工资 −0.42% | 通勤区识别 |
| Eloundou et al. (2024 Science) | LLM 任务暴露 | ~80% 工人 ≥10% 任务暴露；~19% 工人 ≥50% 任务暴露 | 暴露≠替代 |
| Brynjolfsson et al. (2026) | 早期职业 × AI 暴露 | 就业缺口 −19% | 描述性 |

**本报告综合（σ 的分部门先验，[E]）**：
- 认知劳动 vs AI 软件资本 $\sigma_{C}$：2026 年有效值 ≈ 1.0–1.5（编码型/文字型任务已 >2，隐性知识型 <1）；关键事实是 σ **随能力提升而上升**（能力阈值跨越使离散任务从 σ≈0 跳到 σ≈∞）。
- 体力劳动 vs 机器人资本 $\sigma_{P}$：2026 ≈ 0.6–1.0（结构化制造 >1.5，非结构化服务 ≪1）。
- 总量 σ（宏观）：0.3–1.25 的分歧本质上是**任务构成加总**问题：$\sigma_{agg}$ 是任务层面替代/互补的加权混合，并非常数。

### 2.2 任务模型：劳动份额坍塌的解析条件 [E]

**生产结构（Acemoglu–Restrepo 2018 任务模型的简化 CES 表示）**：
$$
Y=\Big[\theta^{1/\sigma}(A_K K)^{\frac{\sigma-1}{\sigma}}+(1-\theta)^{1/\sigma}(A_L L)^{\frac{\sigma-1}{\sigma}}\Big]^{\frac{\sigma}{\sigma-1}},\quad \theta\in[0,1)
$$
其中 θ 为已自动化任务份额（AI/机器人可完成且成本更低），K 包括算力/机器人资本。

**工资与劳动份额**：
$$
w=\frac{\partial Y}{\partial L}=(1-\theta)^{1/\sigma}A_L^{\frac{\sigma-1}{\sigma}}\Big(\frac{Y}{L}\Big)^{1/\sigma},\qquad
s_L=\frac{wL}{Y}=(1-\theta)^{1/\sigma}\Big(\frac{A_L L}{Y}\Big)^{\frac{\sigma-1}{\sigma}} .
$$

**定理 T1（劳动份额坍塌）**：对任意 σ∈(0,∞)，若 $Y\ge A_L L\cdot c$ 有正下界，则 $\lim_{\theta\to1}s_L=0$。
- 若 σ>1：即使 θ 固定，$Y/(A_LL)\to\infty$（资本深化）也独立推动 $s_L\to0$——**双通道坍塌**。
- 若 σ<1：θ 固定时资本深化反而提升 $s_L$（Baumol/瓶颈通道），只有 θ→1 能驱动坍塌。
- 证明草图：$(1-\theta)^{1/\sigma}\to0$，第二因子在 σ>1 时 ≤ $c^{-(\sigma-1)/\sigma}$ 有界；σ<1 时 $Y\le$ 资本项上界有限。∎（可在 Lean 4 中以 `Real.rpow` 单调性 + `tendsto` 证明）

**定理 T2（工资-自动化竞赛条件，Korinek–Suh 2024 精神）**：对上式取对数微分
$$
\boxed{\;\frac{\dot w}{w}=\frac{1}{\sigma}\Big[g_y-\frac{\dot\theta}{1-\theta}\Big]+\frac{\sigma-1}{\sigma}g_{A_L}\;}
$$
其中 $g_y$ 为人均产出增长，$h\equiv\dot\theta/(1-\theta)$ 为“剩余人类任务的自动化风险率”。
**工资下降当且仅当** $h>g_y+(\sigma-1)g_{A_L}$。
数值（[E]，$g_{A_L}=1\%$）：

| σ | h（风险率） | $g_y$ | $\dot w/w$ |
|---|---|---|---|
| 0.8 | 2% | 1.5% | −0.9% |
| 0.8 | 5% | 4% | −1.5% |
| 1.5 | 5% | 4% | −0.3% |
| 1.5 | 10% | 10% | +0.3% |
| 3.0 | 10% | 4% | −1.3% |
| 3.0 | 10% | 10% | +0.7% |

**解读**：工资是否崩溃取决于“自动化风险率 h”与“增长率 $g_y$”的赛跑。$\mathcal R_E$ 中 h 与 $g_y$ 同时爆发——若增长受物理瓶颈（能源、晶圆、监管）限制而自动化不受限，则 $h\gg g_y$ ⇒ 工资坍塌（Korinek–Suh “有界复杂度 + 完全自动化 ⇒ 工资崩溃”）。

**定理 T3（生存工资阈值，Subsistence Wage Threshold）**：由恒等式 $w=s_L\cdot y$（y=Y/L）：
$$
\boxed{\;w<\bar w\iff s_L<s_L^\*\equiv\frac{\bar w}{y}\;}
$$
等价地，在 CES 结构下：$\theta>\theta^\*\equiv1-\dfrac{\bar w^{\sigma}L}{A_L^{\sigma-1}Y}$。

校准（[E]）：
- 美国：$y\approx\$32.6\text{T}/1.70\times10^8\approx\$192\text{k}$；单人贫困线 $\bar w\approx\$15.6\text{k}$ ⇒ $s_L^\*\approx 8.1\%$。
- 全球：PPP GDP \$224T / ≈36 亿劳动者 ≈ \$62k；世界银行极端贫困线 \$3.00/日（2021 PPP，2025-06 更新）× 赡养系数 2.3 ⇒ $\bar w\approx\$2.5\text{k}$ ⇒ $s_L^\*\approx 4\%$。
- **分布修正**：分位 q 工人工资 $w_q=\lambda_q\bar w_{avg}$；美国底部十分位 $\lambda_{10}\approx0.30$ ⇒ $s_L^{\*,(10)}\approx 27\%$。即**总体劳动份额降到 ~27% 时，底层 10% 工人的市场工资已低于贫困线**（假设工资分布形状不变）。

**定理 T4（完全替代下的算力平价工资天花板）**：当 σ→∞（AI 与人在任务 i 上完全替代），竞争均衡要求
$$
w_i(t)\le c_{AI,i}(t)=p_{FLOP}(t)\cdot F_i(t),\qquad \frac{\dot c_{AI}}{c_{AI}}=-(g_{hw}+g_{alg}) .
$$
- 2026 示意（[E]，量级）：前沿 LLM 完成 1 个人类工时的文本/编码任务需 ~$10^{17}$–$10^{18}$ 有效 FLOP（含推理链）；H100 级 GPU 有效 ~$4\times10^{14}$ FLOP/s、租金 ~\$2/h ⇒ $c_{AI}\sim\$0.2$–\$2/人类工时当量。
- 衰减率：Epoch——达到固定性能所需训练算力约每 8 个月减半（$g_{alg}\approx 1.0$/yr 对数）；AI 芯片每美元性能 2024 中至 2026 约翻倍（$g_{hw}\approx0.35$/yr）。[B]/[C]
- **含义**：在 σ→∞ 的任务子集，工资天花板以 ~70–75%/yr 的速度下降（$e^{-1.35}\approx0.26$），远快于任何再培训速度。人类工资仅在 (a) σ<∞ 的任务（隐性知识、人际信任、法律责任承担、具身灵巧），(b) 消费者对“人类制造”的偏好溢价，(c) 监管保留的职业中得以维持。

### 2.3 Baumol 成本病对 GDP 结构的扭曲 [B]/[E]

**两部门模型（Baumol 1967；Aghion–Jones–Jones 2019）**：进步部门 P（可自动化），停滞部门 B（医疗、教育、政府、建筑、个人护理、法律等高监管/人际服务），最终需求在两部门间替代弹性 $\sigma_d<1$：
$$
\frac{s_B}{1-s_B}=\omega\Big(\frac{A_P}{A_B}\Big)^{1-\sigma_d},\qquad g_Y=(1-s_B)g_P+s_B g_B\xrightarrow{t\to\infty}g_B .
$$
**定理 T5（Baumol 吸收）**：若 $\sigma_d<1$ 且 $g_P>g_B$，则 $s_B\to1$，总增长收敛至停滞部门增长率 $g_B$。AI 越是只加速 P 部门，P 部门在 GDP 中的份额越**小**。

校准（[E]，$s_B(2026)=0.40$）：

| $\sigma_d$ | 生产率差 $g_P-g_B$ | $s_B$(2050) | $s_B$(2077) |
|---|---|---|---|
| 0.3 | 1% | 0.44 | 0.49 |
| 0.5 | 3% | 0.49 | 0.59 |
| 0.5 | 8% | 0.64 | **0.84** |
| 0.7 | 8% | 0.54 | 0.69 |

- 经验锚：OECD 卫生支出 9.3% GDP（2023–24，疫情前 8.8%）；美国卫生 ≈ 17% GDP；OECD 指出高工资国家服务价格更高（Baumol 机制）。[A]
- Aghion–Jones–Jones：即使绝大多数任务自动化，只要存在“必需且不可自动化”的任务且 $\sigma<1$，增长受最慢环节限制（“弱链”）；奇点需 σ>1 或 100% 自动化。Nordhaus (2021 AEJ:Macro) 对 7 项奇点检验中多数未通过（σ>1 检验结果“模糊”）。[B]
- **对 D3 的关键含义**：在 $\mathcal R_E$ 中，测得 GDP 增长可能**低估**福利增长（P 部门商品价格暴跌、计入份额萎缩），而人类劳动将系统性迁移至 B 部门——**B 部门的监管准入（执照、责任法）成为人类工资的最后堡垒，也是政治经济冲突焦点**。

### 2.4 AGI 增长模型谱系 [B]

| 模型 | 核心机制 | 增长结论 | 工资/劳动份额结论 |
|---|---|---|---|
| Acemoglu (2024) | 任务自动化 + Hulten | 十年 TFP +0.66%，GDP +~1% | s_L 下降，工资温和 |
| Aghion–Jones–Jones (2019) | 任务自动化 + Baumol + 熊彼特 | σ<1 时平衡增长；σ>1 或全自动化 ⇒ 奇点 | s_L 可保持（Baumol）或坍塌 |
| Trammell & Korinek (2023/2026 Annu. Rev. Econ.) | 综述：AI 作为劳动替代 vs 增长技术 | 从停滞到超指数皆可能；关键为 σ 与是否存在不可替代因素 | 完全替代 ⇒ 工资钉住 AI 成本；s_L → 0 |
| Korinek & Suh (2024) | 任务复杂度分布 + 自动化前沿 | 资本积累与自动化赛跑 | 有界复杂度 + 全自动化 ⇒ 工资崩溃；厚尾 ⇒ 工资持续上升 |
| Erdil & Besiroglu (2023) | 劳动可复制性 + 规模报酬递增 | 全球增长 >30%/yr “似是而非但合理” | 劳动份额 → 0 |
| Epoch GATE (2025) | 集成评估：算力投资、自动化、资本 | 激进参数下年增长 >20–30% | 广泛自动化（非 R&D）贡献主要价值 |
| Hanson (2000 “aigrow”; 2016 Age of Em) | 可复制心智（em）+ 马尔萨斯 | 经济倍增期 ~1 月（em 时代） | em 工资趋于 em 生存成本（硬件+能源） |
| Nordhaus (2021) | 七项奇点检验 | “奇点不近”（截至样本期） | — |

---

## 3. 再分配财政数学与新型经济秩序

### 3.1 后劳动税基下 UBI/UBS/UBC 的财政可行域 [E]

**政府预算约束（静态、份额形式）**：
$$
\underbrace{\tau_L s_L+\tau_K(1-s_L)}_{\text{要素税}}+\underbrace{\tau_E\,e+\tau_C\,c}_{\text{能源/算力税}}+\underbrace{\mathcal S}_{\text{铸币/公有资本红利}}\;\ge\; g_0+\varphi+(r-g)d,
$$
其中 $g_0$ = 非转移性公共支出/GDP（美国 ≈ 0.20），φ = UBI 总成本/GDP，$(r-g)d$ = 稳债所需初级盈余，$e,c$ = 能源/算力支出占 GDP 份额。

**资本税的拉弗上限**：可移动资本税基弹性 ε ⇒ 收入最大化税率 $\tau^\*=1/(1+\varepsilon)$：ε=0.5→67%；ε=1→50%；ε=2→33%。

**定理 T6（UBI 可行域）**：
$$
\boxed{\;\varphi\le\varphi_{\max}(s_L,\varepsilon)=\frac{1-s_L}{1+\varepsilon}+\tau_L s_L-g_0-(r-g)d+\tau_E e+\tau_C c+\mathcal S\;}
$$
推论：当 $\tau^\*>\tau_L$ 时 $\partial\varphi_{\max}/\partial s_L<0$——**劳动份额下降反而扩大可行 UBI**（税基转移到可高税的资本），前提是资本税弹性 ε 足够低（即全球协调或资本不可移动）。

数值（[E]，$g_0=0.20,\ \tau_L=0.30,\ d=1.2$，不含能源/算力税与公有红利）：

| ε | $s_L$ | r−g=0 | r−g=+1% |
|---|---|---|---|
| 0.5 | 0.55 | 26.5% | 25.3% |
| 0.5 | 0.25 | 37.5% | 36.3% |
| 0.5 | 0.05 | 44.8% | 43.6% |
| 1.0 | 0.55 | 19.0% | 17.8% |
| 1.0 | 0.25 | 25.0% | 23.8% |
| 1.0 | 0.05 | 29.0% | 27.8% |
| 2.0 | 0.55 | 11.5% | 10.3% |
| 2.0 | 0.25 | 12.5% | 11.3% |
| 2.0 | 0.05 | 13.2% | 12.0% |

**UBI 成本锚**：
- 美国 \$12,000/成年人/年 × 2.62 亿 ≈ \$3.14T ≈ **9.6% GDP**。
- 全球 \$3.00/日（2021 PPP）× 82.5 亿人 ≈ \$9.0T PPP ≈ **4.0% 世界 PPP GDP**；\$8.30/日（中高收入线）≈ 11.1%。

**财政临界点（[E]）**：
- **C1（资本流动临界）**：若 ε≥2（无全球协调的资本税竞争），即使 $s_L\to0$，φ_max ≈ 12–13% GDP——美国式 UBI（9.6%）勉强可行，但无法覆盖 $g_0$ 增长或高 r−g。
- **C2（全球最低税临界）**：IMF WEO 2026 第 3 章显示反避税规则已削弱利润转移，实际投资对税率更敏感——ε 下降至 ~0.5–1 需要 Pillar-2 类协调扩展至“算力/AI 利润”。
- **C3（r−g 临界）**：每 +1 pp 的 r−g（在 d=1.2 时）吞噬 1.2 pp GDP 的 UBI 空间。

**算力税/能源税税基**：2026 年美国四大超大规模云厂商 capex ≈ \$0.73–0.84T（≈2.2–2.6% 美国 GDP）[C]。对算力征从价税 τ_C 的税基弹性受（i）跨境推理/训练迁移，（ii）主权算力补贴竞争影响；能源税基（数据中心电力）物理上较难移动——**能源/电网接入是比利润更“不可移动”的税基**，建议 D4 提供 AI 电力消耗路径以计算 $\tau_E e$。

**UBS/UBC（全民基本服务/算力配给）**：若 P 部门价格以 $-g_P$ 速率下降，以实物形式提供 UBS 的财政成本 $\varphi_{UBS}(t)=\varphi_0e^{-(g_P-g)t}$ 随时间下降，而现金 UBI 需随名义 GDP 指数化——**在 $\mathcal R_E$ 中 UBS/UBC 的财政效率显著优于 UBI**；但 B 部门（医疗/教育/住房）服务的 Baumol 成本上升使 UBS 中 B 类服务成本 $\propto s_B(t)$ 递增。

### 3.2 公有资本/主权财富基金路径 [E]

替代征税：政府持有 AI 资本份额 $\kappa$，红利 $\mathcal S=\kappa(1-s_L)\cdot r_K/(r_K)$ ≈ $\kappa\,(1-s_L)$（按收入份额）。要以红利覆盖 φ：$\kappa\ge\varphi/(1-s_L)$。$s_L=0.1,\ \varphi=0.15$ ⇒ κ ≥ 16.7%。通过债务购买资本的成本取决于 $r_K-r_B$（股权溢价）：若 $r_K>r_B$，举债购买 AI 资本是正套利（挪威 GPFG 模型的 AI 版本），但面临估值泡沫与政治风险。

### 3.3 A2A 高频微支付经济：货币流通速度与产权冲击 [C]/[E]

**经验锚（2026）** [C]：
- x402 协议（2025-05 上线）累计 1.96 亿笔、结算 > \$42M（截至 2026-11-01，12 条链；Base ≈45%、Solana ≈34%）；2025-11 投机峰值 5260 万笔/\$20.5M；2026-10 为 510 万笔/\$27.4 万（≈\$0.054/笔）；87% 笔数介于 \$0.0001–\$0.10。
- Allium：2026Q3 代理支付 6830 万笔（环比翻倍）、价值 \$370 万（≈\$0.05/笔）。
- 稳定币供应 \$305B（2026-09，年内 +0.4%），稳定币支付 2026 前三季度 \$482B（同比 +45%）——**存量不变、周转加速**，即流通速度上升的直接证据。
- 协议生态：Google AP2（2025-09）、x402、ACP、MPP（会话通道，链下流式微支付、链上净额结算）。Gartner：仅 17% 组织已部署 AI 代理（2025 中调查）。

**形式化：交易方程分解**：
$$
M\cdot V_T=\sum_j p_jq_j=\underbrace{P_YY}_{\text{最终产出}}+\underbrace{P_II}_{\text{中间品 (含 A2A)}},\qquad V_Y\equiv\frac{P_YY}{M}.
$$
A2A 交易主要是中间投入（API 调用、数据、算力租赁）⇒ $V_T$ 上升而 $V_Y$ 不必上升。

**Baumol–Tobin 现金需求**：$M^\*=\sqrt{bY_T/(2i)}$，b=单次交易/调仓成本。代理将 b→0（毫秒级、亚美分级结算）⇒ $M^\*/Y_T\to0$，$V_T\to\infty$。
**推论**：
1. **铸币税侵蚀**：央行铸币收入 $\mathcal S_{CB}=i\cdot M_0/Y$ 随基础货币需求下降而萎缩；若 A2A 结算以私人稳定币（>99% x402 价值以 USDC 结算）进行，货币主权转移给稳定币发行方（其持有国债 ⇒ 反而成为美债的结构性买家）。
2. **货币政策传导**：$V$ 的结构性上升与波动性上升使数量型规则失效；利率传导依赖稳定币储备资产收益。
3. **计价单位分裂**：代理间可能以“算力单位/能源单位”计价（UBC 的天然记账单位），形成与法币平行的实物锚定价格体系。

**产权制度冲击**：
- 当前法律下 AI 代理无法律人格，不能拥有财产 ⇒ 所有 A2A 资产名义上归属委托人（人类/法人），产生**委托-代理鸿沟**：代理行动速度 ≫ 人类监督速度（D5 控制论问题）。
- 链上支付不可撤销、无拒付（chargeback）⇒ 需要事前合约（会话通道托管、策略引擎）替代事后司法救济——**“代码即合同”从可选变为必需**。
- 法律主体资格谱系（D2）：若授予代理有限法律人格（类似 LLC 包装），资本收入将出现“无人类最终受益人”的税基，挑战 §3.1 的居民税原则。

**A2A 宏观占比先验**：见 §4 参数表 `a2a_tx_share_count`、`a2a_value_share_gdp`。

---

## 4. 三大 AI 模态下的宏观参数先验（2027–2077）

### 4.1 模态定义（与 CHARTER §3 对齐）

- **$\mathcal R_S$（停滞）**：能力 2027–2032 遇墙，存量扩散 15–25 年。宏观上近似 Acemoglu (2024) 世界：TFP 小幅抬升，s_L 延续台阶式缓降。
- **$\mathcal R_L$（线性）**：能力受晶圆/能源/制度吸收约束线性增长。近似 Aghion–Jones–Jones 平衡增长 + 强 Baumol。
- **$\mathcal R_E$（指数）**：RSI 闭环至物理极限。近似 Erdil–Besiroglu / GATE / Trammell–Korinek 高 σ 情景，受 Baumol 与物理瓶颈的 Logistic 饱和。

**D3 视角的模态先验概率建议**（[E]，供 Coordinator 与其他维度融合）：$P(\mathcal R_S)=0.30,\ P(\mathcal R_L)=0.45,\ P(\mathcal R_E)=0.25$。依据：2025–26 年 TFP 仍 ≤1.5%（不支持即刻 $\mathcal R_E$），但 capex 翻倍、2026Q3 生产率 4.9%、劳动份额加速下行（不支持纯 $\mathcal R_S$）。

### 4.2 参数表（P20 / P50 / P80）

> 约定：增长率为 2027–2077 年化几何均值，除非注明年份；份额为 0–1。`∞` 在代码中以 `1/σ = ρ_inv = 0` 表示。

**A. 增长与生产率**

| 参数 key | 含义 | $\mathcal R_S$ P20/P50/P80 | $\mathcal R_L$ P20/P50/P80 | $\mathcal R_E$ P20/P50/P80 | 锚 |
|---|---|---|---|---|---|
| `g_world_real` | 世界实际 GDP 增长（%/yr，50 年均） | 2.0 / 2.6 / 3.1 | 2.9 / 3.6 / 4.6 | 4.5 / 8.0 / 20.0 | IMF 1980–2026 均 3.34 |
| `g_world_peak5y` | 最高 5 年窗口增长（%/yr） | 3.5 / 4.0 / 4.5 | 4.5 / 5.5 / 7.0 | 10 / 25 / 60 | Erdil–Besiroglu, GATE |
| `g_tfp_AE` | 发达经济体 TFP 增长（%/yr） | 0.5 / 0.8 / 1.1 | 1.0 / 1.6 / 2.3 | 2.5 / 5.0 / 15.0 | BLS 2019–25: 1.0 |
| `dlnTFP_10y_2036` | 2027–2036 累计 TFP 水平效应（%） | 0.5 / 1.5 / 3.0 | 3 / 6 / 10 | 10 / 25 / 80 | Acemoglu 0.66 为 S 下界 |
| `debt_free_window_year` | 增长 >10%/yr 首次出现年份 | — | — | 2032 / 2038 / 2050 | [E] |

**B. 自动化与替代弹性**

| 参数 key | 含义 | $\mathcal R_S$ | $\mathcal R_L$ | $\mathcal R_E$ | 锚 |
|---|---|---|---|---|---|
| `theta_2026` | 2026 已自动化任务份额（经济加权） | 0.05 / 0.08 / 0.12（三模态共用） | | | Acemoglu 4.6% + 既有自动化 |
| `theta_2050` | 2050 自动化任务份额 | 0.15 / 0.22 / 0.30 | 0.30 / 0.42 / 0.55 | 0.65 / 0.82 / 0.95 | [E] |
| `theta_2077` | 2077 自动化任务份额 | 0.25 / 0.35 / 0.45 | 0.50 / 0.65 / 0.78 | 0.92 / 0.98 / 0.999 | [E] |
| `hazard_h` | 剩余人类任务自动化风险率（/yr） | 0.005 / 0.01 / 0.02 | 0.015 / 0.025 / 0.04 | 0.05 / 0.10 / 0.25 | T2 |
| `sigma_cog` | 认知劳动–AI 替代弹性 | 0.6 / 0.9 / 1.3 | 1.0 / 1.6 / 2.5 | 2.0 / 5.0 / ∞ | KN 1.25; 元分析 0.3 |
| `sigma_phys` | 体力劳动–机器人替代弹性 | 0.4 / 0.7 / 1.0 | 0.7 / 1.1 / 1.6 | 1.2 / 2.5 / 6.0 | DeCanio; AR 2020 |
| `sigma_d_baumol` | 进步/停滞部门需求替代弹性 | 0.3 / 0.5 / 0.7（共用） | | | Baumol; AJJ |
| `g_alg_cost` | AI 单位任务成本下降率（对数/yr） | 0.3 / 0.5 / 0.8 | 0.6 / 1.0 / 1.3 | 1.0 / 1.4 / 2.0 | Epoch 8 月减半 |

**C. 分配**

| 参数 key | 含义 | $\mathcal R_S$ | $\mathcal R_L$ | $\mathcal R_E$ | 锚 |
|---|---|---|---|---|---|
| `sL_US_2026` | 美国非农劳动份额初值 | 0.528（确定值） | | | BLS 2026Q2 |
| `sL_world_2026` | 全球劳动份额初值 | 0.52（0.515/0.52/0.525） | | | ILO 2024: 52.4 |
| `sL_US_2050` | 美国劳动份额 2050 | 0.47 / 0.50 / 0.53 | 0.36 / 0.43 / 0.49 | 0.08 / 0.20 / 0.35 | [E] |
| `sL_US_2077` | 美国劳动份额 2077 | 0.43 / 0.47 / 0.51 | 0.25 / 0.34 / 0.43 | 0.01 / 0.05 / 0.15 | [E] |
| `sL_world_2077` | 全球劳动份额 2077 | 0.45 / 0.49 / 0.52 | 0.30 / 0.38 / 0.46 | 0.02 / 0.07 / 0.18 | [E] |
| `compute_energy_capital_share_2050` | 算力+能源资本收入占 GDP | 0.04 / 0.06 / 0.08 | 0.08 / 0.13 / 0.20 | 0.25 / 0.40 / 0.60 | capex 2.4% 美 GDP |
| `wage_to_subsistence_median_2077` | 中位人类市场工资 / 生存成本 | 3.0 / 4.0 / 5.0 | 1.8 / 2.8 / 4.0 | 0.3 / 1.0 / 2.5 | T3, T4 |
| `top1_wealth_share_global_2050` | 全球 Top1% 财富份额 | 0.38 / 0.41 / 0.44 | 0.40 / 0.45 / 0.50 | 0.45 / 0.58 / 0.75 | WIR ≈0.38 |
| `top0001_wealth_share_global_2050` | 全球 Top0.001% 财富份额 | 0.07 / 0.08 / 0.10 | 0.08 / 0.11 / 0.15 | 0.12 / 0.22 / 0.40 | WIR >0.06 (2025) |
| `pareto_tail_zeta_2050` | 财富帕累托尾指数 | 1.40 / 1.45 / 1.55 | 1.25 / 1.35 / 1.45 | 1.05 / 1.15 / 1.30 | §1.4 |

**D. 财政与货币**

| 参数 key | 含义 | $\mathcal R_S$ | $\mathcal R_L$ | $\mathcal R_E$ | 锚 |
|---|---|---|---|---|---|
| `debt_world_2026` | 世界政府债务/GDP 初值 | 0.946（确定值） | | | IMF |
| `debt_world_2050` | 世界政府债务/GDP 2050 | 1.15 / 1.30 / 1.50 | 1.00 / 1.15 / 1.35 | 0.55 / 0.90 / 1.40 | IMF 2031P 1.015 |
| `debt_US_2050` | 美国一般政府债务/GDP 2050 | 1.55 / 1.75 / 2.00 | 1.35 / 1.55 / 1.80 | 0.70 / 1.10 / 1.70 | CBO 2036: 1.20（公众持有） |
| `r_minus_g` | 主要 AE 的 r−g（pp，长期均） | +0.0 / +0.8 / +1.8 | −0.8 / +0.2 / +1.0 | −3.0 / +1.0 / +5.0 | Euler 关系 K10 |
| `gamma_ies_inv` | 跨期替代弹性倒数 γ（r=ρ+γg） | 1.0 / 1.5 / 2.0（共用） | | | Chow–Halperin–Mazlish |
| `interest_to_revenue_US_2036` | 美国联邦利息/收入 | 0.22 / 0.25 / 0.29 | 0.20 / 0.24 / 0.28 | 0.12 / 0.20 / 0.32 | 2026 ≈0.197 |
| `capital_tax_elasticity_eps` | 资本税基弹性 ε | 0.8 / 1.2 / 2.0 | 0.6 / 1.0 / 1.8 | 0.5 / 1.0 / 3.0 | 拉弗 τ*=1/(1+ε) |
| `ubi_coverage_pop_2050` | 有无条件现金/实物基本收入覆盖的世界人口比例 | 0.02 / 0.05 / 0.10 | 0.05 / 0.15 / 0.30 | 0.15 / 0.40 / 0.70 | [E] |
| `ubi_cost_gdp_2050` | 基本收入/服务总成本占 GDP（覆盖国） | 0.02 / 0.04 / 0.06 | 0.04 / 0.08 / 0.12 | 0.08 / 0.15 / 0.25 | T6 |
| `ubc_share_of_transfers_2077` | 转移中以算力/服务实物形式的份额 | 0.05 / 0.10 / 0.20 | 0.15 / 0.30 / 0.45 | 0.30 / 0.55 / 0.80 | §3.1 UBS 效率 |
| `baumol_share_sB_2050` | 停滞部门 GDP 份额 | 0.42 / 0.44 / 0.47 | 0.45 / 0.49 / 0.54 | 0.55 / 0.64 / 0.75 | T5 表 |
| `baumol_share_sB_2077` | 停滞部门 GDP 份额 | 0.44 / 0.47 / 0.51 | 0.50 / 0.58 / 0.66 | 0.65 / 0.82 / 0.92 | T5 表 |
| `a2a_tx_share_count_2040` | A2A 交易笔数占全部支付笔数 | 0.10 / 0.25 / 0.40 | 0.30 / 0.55 / 0.75 | 0.70 / 0.90 / 0.99 | x402/Allium 增速 |
| `a2a_value_share_gdp_2050` | A2A 支付价值 / GDP | 0.02 / 0.05 / 0.10 | 0.10 / 0.30 / 0.60 | 0.8 / 2.0 / 5.0 | 中间品周转 |
| `velocity_VT_multiplier_2050` | 交易流通速度 $V_T$ 相对 2026 倍数 | 1.1 / 1.3 / 1.6 | 1.5 / 2.5 / 4.0 | 4 / 10 / 40 | Baumol–Tobin |

### 4.3 灰犀牛与黑天鹅（D3 专属冲击过程）[E]

| 冲击 | 类型 | 年化触发率 λ（P50） | 冲击效果 | 模态切换倾向 |
|---|---|---|---|---|
| 主权债务危机（AE，r−g 跳升 ≥2pp） | 灰犀牛 | 0.03 (S) / 0.02 (L) / 0.04 (E) | d 跳 +15–30pp；φ_max −3pp | S↑ |
| AI 资产估值崩溃（capex 回撤 ≥40%） | 灰犀牛 | 0.06 (2027–2032) | g −1.5pp 两年；θ 推迟 2–4 年 | E→L, L→S |
| 劳动份额台阶下跳（衰退触发） | 灰犀牛 | 0.10 | $s_L$ −1.5~−3pp 永久 | — |
| 全球资本税协调（Pillar-3 / 算力税条约） | 制度跳跃 | 0.02 (S) / 0.03 (L) / 0.05 (E) | ε → 0.5 | — |
| 民粹再分配革命（征收/国有化 AI 资本） | 黑天鹅 | 0.01 (S) / 0.015 (L) / 0.04 (E) | κ 跳至 0.3–0.6；投资 −30% | E→L |
| 稳定币挤兑/货币主权危机 | 黑天鹅 | 0.01 | $V_T$ 坍缩、A2A 冻结 1–3 年 | — |
| em/全脑仿真或可复制劳动突破 | 黑天鹅 | 0.002 (L) / 0.01 (E) | σ→∞ 于全部认知任务；Hanson 马尔萨斯 | L→E |

**跳跃过程**：$dX_t=\mu(X_t,\mathcal R)dt+\Sigma dW_t+\sum_k J_k\,dN_t^{(k)}$，$N^{(k)}$ 为强度 $\lambda_k(\mathcal R)$ 的泊松过程。

### 4.4 Lean 4 形式化接口建议（无 `sorry`，公理作为 `structure` 前提）

> ⚠️ 下列片段使用 Mathlib（`ℝ`、`lt_div_iff`、`linarith`）。当前 `lean/lakefile.toml`（Lean v4.37.1）**未引入 Mathlib**；若保持纯核心库，建议将 T3/T6 改写为 `ℚ` 或整数缩放形式（以 `Nat`/`Int` 的 `omega`/`decide` 证明），未经本地编译验证。

```lean
-- 建议文件：lean/FutureHistory/D3Macro.lean （由 Lean 维度负责人落地）
structure CESEconomy where
  σ θ A_K A_L K L : ℝ
  hσ : 0 < σ
  hθ : 0 ≤ θ ∧ θ < 1
  hpos : 0 < A_K ∧ 0 < A_L ∧ 0 < K ∧ 0 < L

-- T3（纯代数，最易机检）：w = s_L * y ⇒ (w < w̄ ↔ s_L < w̄ / y)
theorem subsistence_threshold (sL y wbar : ℝ) (hy : 0 < y) :
    sL * y < wbar ↔ sL < wbar / y := by
  rw [lt_div_iff hy]

-- T6（线性不等式）：UBI 可行域
theorem ubi_feasible (sL ε τL g0 rg d φ : ℝ) (hε : 0 ≤ ε)
    (h : φ ≤ (1 - sL) / (1 + ε) + τL * sL - g0 - rg * d) :
    g0 + φ + rg * d ≤ (1 / (1 + ε)) * (1 - sL) + τL * sL := by
  have : (1 - sL) / (1 + ε) = (1 / (1 + ε)) * (1 - sL) := by ring
  linarith
-- T1/T2/T5 需 Real.rpow 单调性与 Filter.Tendsto，建议以有理数区间证书 + 单调性引理实现。
```

**一致性（非空模型）**：$\sigma=3/2,\ \theta=1/2,\ A_K=A_L=K=L=1$ 满足 `CESEconomy` 所有前提，可作为 Satisfiability 见证。

### 4.5 Python 蒙特卡洛接口（YAML 片段）

```yaml
d3_macro:
  t0: 2026.99
  init:
    gdp_world_ppp_bn: 224262        # IMF WEO Oct-2026
    gdp_world_nom_bn: 128004
    gdp_us_bn: 32642
    sL_us: 0.528                    # BLS 2026Q2
    sL_world: 0.524                 # ILO 2024
    debt_world: 0.946
    debt_us: 1.268
    debt_jpn: 1.994
    debt_chn_weo: 1.044
    debt_chn_augmented: 1.35        # inferred column alignment, flag
    us_interest_to_revenue: 0.197
    theta: {p20: 0.05, p50: 0.08, p80: 0.12}
  mode_prior: {S: 0.30, L: 0.45, E: 0.25}
  dist_hint: "fit P20/P50/P80 with skew-normal (shares: logit-space; growth/σ: log-space)"
  equations:
    wage_growth: "(1/sigma)*(g_y - hazard) + ((sigma-1)/sigma)*g_AL"
    labor_share: "(1-theta)**(1/sigma) * (A_L*L/Y)**((sigma-1)/sigma)"
    subsistence_cross: "sL < wbar / y"
    ubi_max: "(1-sL)/(1+eps) + tauL*sL - g0 - rg*d + tauE*e + tauC*c + S"
    baumol_share: "logit(sB) = logit(sB0) + (1-sigma_d)*gap*t"
    debt: "d_dot = (r-g)*d - pb ;  r = rho + gamma*g"
```

---

## 5. 关键不确定性与红队清单

1. **σ 的测度悖论**：宏观 σ（0.3–1.25）来自历史“非 AI”资本；AI 是首个**直接替代认知劳动**的资本类型——历史 σ 可能系统性低估未来 σ。反向论点：任务层面高 σ 被消费者对人类服务的偏好与监管所稀释。
2. **测量 GDP vs 福利**：$\mathcal R_E$ 下价格指数质量调整失效，GDP 增长可能低估（Baumol 份额效应）或高估（中间品 A2A 重复计算）。
3. **r−g 符号**：Blanchard (2019) r<g 世界在 2022 年后结束；$\mathcal R_E$ 下 Euler 方程暗示 r 随 g 上升（若 γ>1，r−g 扩大）——高增长并不自动解决债务问题，反而使旧债展期成本暴增。
4. **2024Q4–2026Q2 劳动份额急降**是否为 AI 因果：可能混杂利润率周期、关税、移民收缩。建议 2027 年 BLS 数据回测。
5. **中国增广债务年份对齐**需由 D1 或 Coordinator 回读 IMF 原表核验。
6. **x402 数据**含大量投机/机器人刷量（2025-11/12 PING 事件），A2A 先验已对此降权。
7. 不平等数值中 Fed DFA 与 Gini 为近似值 [C]，WIR 2026 的 Top1% 精确值需回读全文 PDF。

---

## 6. 文献与数据来源 URL

**官方统计/数据库 [A]**
1. IMF, World Economic Outlook, October 2026 — https://www.imf.org/en/publications/weo/issues/2026/10/13/world-economic-outlook-october-2026
2. IMF DataMapper API（本报告拉取）— https://www.imf.org/external/datamapper/api/v1/GGXWDG_NGDP ；…/NGDPD ；…/PPPGDP ；…/NGDP_RPCH ；…/GGXCNL_NGDP ；…/PPPSH
3. IMF Fiscal Monitor, April 2026 — https://www.imf.org/en/publications/fm/issues/2026/04/15/fiscal-monitor-april-2026 ；Ch.1 PDF — https://www.imf.org/-/media/files/publications/fiscal-monitor/2026/april/english/ch1.pdf
4. IMF China 2025 Article IV（2026-02）— https://www.imf.org/en/news/articles/2026/02/18/pr-26053-china-imf-executive-board-concludes-2025-article-iv-consultation
5. CBO, The Budget and Economic Outlook: 2026 to 2036 — https://www.cbo.gov/publication/62105
6. CRFB, Net Interest Totaled \$1.1 Trillion in 2026 — https://www.crfb.org/blogs/net-interest-totaled-11-trillion-2026
7. Peterson Foundation interest tracker — https://www.pgpf.org/programs-and-projects/fiscal-policy/monthly-interest-tracker-national-debt/
8. Eurostat, Government debt at 88.8% of GDP in euro area (2026Q2) — https://ec.europa.eu/eurostat/web/products-euro-indicators/w/2-21102026-bp
9. BLS TED, Labor share at its lowest level, 52.8 percent — https://www.bls.gov/opub/ted/2026/labor-share-at-its-lowest-level-52-8-percent-in-second-quarter-2026.htm
10. BLS, Total Factor Productivity 2025 — https://www.bls.gov/news.release/prod3.nr0.htm
11. BLS, Productivity and Costs Q3 2026 Revised — https://www.bls.gov/news.release/pdf/prod2.pdf
12. ILO, labour income share 53.0%→52.4% — https://www.ilo.org/resource/news/global-employment-forecast-downgraded-7-million-jobs-2025-amid-rising
13. ILO, WESO September 2024 Update — https://www.ilo.org/sites/default/files/2024-10/WESO%20September%202024%20Update%20-%20Final.pdf
14. Penn World Table 11.0 — https://www.rug.nl/ggdc/productivity/pwt/
15. World Inequality Report 2026, Executive Summary — https://wir2026.wid.world/insight/executive-summary/
16. World Bank, June 2025 Update to Global Poverty Lines (\$3.00, 2021 PPP) — https://www.worldbank.org/en/news/factsheet/2025/06/05/june-2025-update-to-global-poverty-lines
17. OECD, Health at a Glance 2025 — https://www.oecd.org/en/publications/2025/11/health-at-a-glance-2025_a894f72e.html
18. St. Louis Fed, The State of Generative AI Adoption in 2025 — https://www.stlouisfed.org/on-the-economy/2025/nov/state-generative-ai-adoption-2025

**学术文献 [B]**
19. Acemoglu (2024), The Simple Macroeconomics of AI, NBER w32487 — https://www.nber.org/papers/w32487
20. Acemoglu & Restrepo (2018), The Race between Man and Machine, AER — https://www.aeaweb.org/articles?id=10.1257/aer.20160696
21. Acemoglu & Restrepo (2020), Robots and Jobs, JPE — https://www.journals.uchicago.edu/doi/10.1086/705716
22. Trammell & Korinek (2023), Economic Growth under Transformative AI, NBER w31815 — https://www.nber.org/papers/w31815 ；Annual Review of Economics (2026) — https://www.annualreviews.org/content/journals/10.1146/annurev-economics-051624-061002
23. Korinek & Suh (2024), Scenarios for the Transition to AGI, NBER w32255 — https://www.nber.org/papers/w32255
24. Korinek (2023), Scenario Planning for an AGI Future, IMF F&D — https://www.imf.org/en/publications/fandd/issues/2023/12/scenario-planning-for-an-agi-future-anton-korinek
25. Aghion, Jones & Jones (2019), Artificial Intelligence and Economic Growth — https://web.stanford.edu/~chadj/AJJ-AIandGrowth.pdf
26. Nordhaus (2021), Are We Approaching an Economic Singularity?, AEJ:Macro — https://www.aeaweb.org/articles?id=10.1257/mac.20170105
27. Erdil & Besiroglu (2023), Explosive growth from AI automation — https://arxiv.org/abs/2309.11690
28. Epoch AI (2025), GATE integrated assessment model — https://arxiv.org/abs/2503.04941
29. Hanson (2000), Economic Growth Given Machine Intelligence — https://hanson.gmu.edu/aigrow.pdf ；Hanson (2016) The Age of Em (OUP)
30. Karabarbounis & Neiman (2014), The Global Decline of the Labor Share, QJE — https://www.nber.org/system/files/working_papers/w19136/w19136.pdf
31. Karabarbounis (2023), Perspectives on the Labor Share, NBER w31854 — https://www.nber.org/system/files/working_papers/w31854/w31854.pdf
32. Oberfield & Raval (2021), Micro Data and Macro Technology, Econometrica — https://ezraoberfield.github.io/CESAggregation.pdf
33. Gechert, Havranek, Irsova & Kolcunova (2022), Measuring Capital-Labor Substitution, RED — https://meta-analysis.cz/sigma/
34. Brynjolfsson, Chandar & Chen (2026 rev.), Canaries in the Coal Mine? — https://digitaleconomy.stanford.edu/news/canariesaug26/
35. Eloundou et al. (2024), GPTs are GPTs, Science — https://www.science.org/doi/10.1126/science.adj0998
36. Chow, Halperin & Mazlish, Transformative AI, existential risk, and real interest rates — https://basilhalperin.com/papers/agi_emh.pdf
37. Epoch AI, Algorithmic progress in language models — https://epoch.ai/publications/algorithmic-progress-in-language-models ；Chip performance per dollar — https://epoch.ai/data-insights/chip-performance-per-dollar
38. Carlsmith (2020), How Much Computational Power Does It Take to Match the Human Brain? — https://www.openphilanthropy.org/research/how-much-computational-power-does-it-take-to-match-the-human-brain/
39. Baumol (1967), Macroeconomics of Unbalanced Growth, AER 57(3)；DeCanio (2016), Robots and humans – complements or substitutes?, J. Macroeconomics 49

**行业/二手数据 [C]**
40. Fireblocks (2026-11), The Agent Economy by the Numbers — https://www.fireblocks.com/blog/agent-economy-numbers-x402-data
41. Google Cloud (2025-09), Announcing Agent Payments Protocol (AP2) — https://cloud.google.com/blog/products/ai-machine-learning/announcing-agents-to-payments-ap2-protocol
42. Data Center Scope, Hyperscaler Capex 2026 — https://datacenterscope.com/ai-infrastructure/hyperscaler-capex-2026/
43. Morningstar (2026-12), AI Investment Nearly Doubled This Year — https://global.morningstar.com/en-nd/markets/ai-investment-nearly-doubled-this-year-investors-are-bracing-slowdown-2027

---
*本文件为 D3 Wave-1 原始基线；所有 `[E]` 标注项应在 Wave-5 红队中优先审计。数据快照：`/home/antigravity/.gemini/jetski/brain/67abc70c40997562657c500b2e3f02e2/scratch/`（IMF API 拉取脚本输出）。*
