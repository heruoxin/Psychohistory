# C3 跨领域对抗性同行评审与二阶耦合修正（演化博弈与人口动力学视角）

**文档编号**：`FH-W3-C3-BIO-CRITIQUE`  
**责任委员**：`council-tripartite-bio`（生命形式、脑机演化与三元博弈假说委员）  
**评审对象**：H1（热力学与算力）、H2（宏观经济与财政）、H4（地缘战略与利维坦）、H5（认识论与意义生态）及基线校准总论 [01_EMPIRICAL_BASELINE_2026.md](file:///home/antigravity/future-history/docs/01_EMPIRICAL_BASELINE_2026.md)  
**上游基准**：[h3_speciation_bci_bioshocks.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h3_speciation_bci_bioshocks.md)、[Basic.lean](file:///home/antigravity/future-history/lean/FutureHistory/Basic.lean)  
**目标用途**：为 Wave 4（100,000+ 轨随机蒙特卡洛引擎与 Lean 4 演绎扩展）输出**无双重计权、跨论文自洽的精确修正方程、参数微调表与硬约束**

---

## 0. 评审总览矩阵：四大跨论文结构性矛盾与核心结论

在独立交叉核验 H1–H5 的数值输出与数学前提后，从**演化博弈论、人口动力学与生命基质约束**角度识别出 4 项严重隐性不一致（若不修正，将直接污染 Wave 4 蒙特卡洛联合分布）：

| 编号 | 牵涉假说 | 识别出的结构性矛盾 / 盲区 | 严重度 | 修正核心方程 / 机制 |
| :---: | :---: | :--- | :---: | :--- |
| **C3-1** | `H5 × H3 × H4` | **M4 食莲者人口空间错配与“隐形幽灵权重”漏洞**：按 `H5` `w_2077=0.454` 与 `H4` 表 3.1 合成，富裕非保护区/非缓冲带人口中高达 **71.6%** 将陷入深度退出态；且 `H5` 假设 `M4` 政治经济权重“几乎为零”，忽略选票代理劫持与财政抽水 | **P0 致命** | 分离**活跃旧人类** vs **休眠 `M4`**，重算 `Simplex3`（`R_L`: `24→18.4`, `R_E`: `6→3.5`），加注政体条件化 `M4` 折减系数与选票代理劫持项 $\theta_{\text{proxy}}$ |
| **C3-2** | `H4 × H3 × H2` | **利维坦—城邦 `L3` 精英跨辖区演化竞争与留存悖论**：`H4` `BS-4.2` 将 `k_key` 视为外生缩减参数且忽视 `L3` 外流与 `L2a` 永生继任效应；实际缩减 `k_key` 会引爆 `H4-T3` 权重政变 | **P0 致命** | 建立 Tiebout 迁徙复制子方程，证明**“防外流—防政变—防 `EMP`”利维坦三难**；`k_key` 500→15 使 50 年最低政变率从 **7.7%** 飙至 **93.1%** |
| **C3-3** | `H1 × H3 × D4` | **`GR-1.4` 镝（Dy）瓶颈对 `PSR<2.0` 护理机器人的非对称绞杀**：`H1` 用 100% 镝与 $\delta=0.07$ 算得 `655M` 上限；按现实 30% 分配与 $\delta=0.10$ 仅得 **`137.5M`**，相对 2050 护理+工业刚需缺口 >170M，且中国 94% 磁体垄断导致东亚/欧美分化 | **P1 高危** | 拆分**无稀土轮式低扭矩护理机**（室内可逃逸）与**富镝高扭矩人形工业/军用机**，修正区域 `PSR` 有效缓解率 $\eta_{\text{care}}(r,t)$ 与财政缺口耦合 |
| **C3-4** | `H1/H2/H5 × H3` | **三大二阶生物-人口反馈缺项**：(a) `H2` `Thm-E1/E2` 漏算 `GR-3.1` 不平等 LEV 导致的遗产税失血与退休比膨胀；(b) `H5` `GR-5.3` 漏算 `L2a` 延寿与 `L1b` 手工艺队列缓冲；(c) `H1` `T-PHYS-4` 漏算去就业都市密度对 `TFR` 坍塌与 `BS-3.1` 疫情 $R_0$ 的耦合放大 | **P1 高危** | 给出三项闭式微调项：遗产清算衰减 $\tau_{\text{est}}/L_{\text{rem}}$、前 AI 宗师延寿残余地板 $\rho_{\text{LEV}}$、以及都市失能密度惩罚项 $h_{\text{urban}}(\mathcal{U}_{\text{dec}})$ |

```mermaid
flowchart LR
    H5["H5: M4 食莲者(25%/45.4%)<br/>GR-5.3 技能断代"] -->|"C3-1 代理劫持+活跃度折减"| H3S["H3: Simplex3 有效控制权<br/>& L2a/L1b 技能缓冲"]
    H1["H1: GR-1.4 镝墙(2750t/yr)<br/>T-PHYS-4 城市解耦"] -->|"C3-3 非对称护理机缺口<br/>C3-4c 疫病 R0 & TFR 恶化"| H2F["H2: GR-2.1 债务/UBI 上界<br/>& EMP_eff(s_Ω)"]
    H4["H4: BS-4.2 利维坦 k_key<br/>③ 协议城邦竞争"] <-->|"C3-2 L3 人才 Tiebout 竞争<br/>& LEV 继任政变窗口"| H3S
    H2F -->|"C3-4a GR-3.1 零遗产清算<br/>压缩 g_B 财政税基"| H4
```

---

## 1. 深度评审 C3-1：`H5` `M4` 食莲者人口耦合进 `Simplex3` 与政体分布悖论

### 1.1 对 `H5` §3.3 & §7.3 的对抗性批评

`H5` 在 [h5_epistemics_religion_blackswans.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h5_epistemics_religion_blackswans.md#L598-L626) 中将 `M4`（食莲者享乐虚无态）2077 年全球份额定为 **`[6.5%, 25.0%, 36.0%]`**（并给出世俗嵌入人口深度退出率 $w_{2077}$：`R_S=8.1%`, `R_L=31.8%`, `R_E=45.4%`），并在 §7.3 断言：“`M4` 对政治与经济权重几乎无贡献，D7 应以‘活跃旧人类’计量”。本评审指出**三处硬数学漏洞**：

1. **跨假说人口守恒撕裂（`H5 × H4` 表 3.1）**：在 `H4` 的 `R_E 2077` 人口分布（表 3.1）中，`④A` 契约保护区占 **18%**，`④B` 失败国家缓冲带占 **26%**（无力供养高配给 UBI/沉浸式多巴胺基建），`③` 协议城邦占 **4%**（高筛选精英体）。这意味着 `M4` 几乎只能栖息于剩下的 **52%** 人口池（`①` 算力霸权 18% + `②` 算法利维坦 30% + 残余威斯特伐利亚 4%）中！若严格按 `H5` `R_E` 系数 $w_{2077} = 0.454$ 乘非保护区份额 $0.82$ 得全球 `M4` 占 **37.2%**，则 `①+②+残余民族国家` 内部 **`M4` 密度将高达 $37.2\% / 52\% = \mathbf{71.6\%}$**！（同理 `R_L 2077` 下 `25% / 63% = 39.7%`）。如此高浓度在 `R_E` 下不可能只导致温和的“无贡献”，而会直接诱发 `H2` `UBI` 财政崩盘与 `H4` 选举民主系统性空转。
2. **“幽灵选民”与平台代理劫持漏洞（修正 `H5 RT-8`）**：退出劳动与现实社交的 `M4` 人口在名义上仍保有选票或身份凭证，其注意力深度锁定在 `L5` 伴侣平台与奉承模型（`d6` 测得 `49.0%` 妄想顺从强化率）。因此 `M4` 并非“零权重”，而是以**选票代理权与消费年金**形式将政治/资本权重**负向转移给 `L5` 硅基物种与 `②` 利维坦**（`proxy capture` $\theta_{\text{proxy}} \in [0.15, 0.35]$）！
3. **无资本 `M4` 对 `H2` `φ_max` 的硬抽水**：每 1% 全球人口退入全职 `M4`，在 `H2` 生存红利标准下需消耗约 `0.25%–0.45%` GDP 的刚性财政转移与电力散热，即 `M4 = 25%` 占用 **`6.3%–11.3%` GDP**——直接吃穿 `H2` 表 3.3 中高逃逸弹性（$\varepsilon=3$）无乔治税时的 `UBI` 上界（`5.5%–7.6%` GDP）！

### 1.2 修正方程：含 `M4` 休眠态与代理劫持的四分拆 `Simplex3` 公式

在 `H3` 原投影公式 $w_j = 0.35 k_j + 0.35 c_j + 0.30 p_j$（$j \in \{\text{old}, \text{si}, \text{new}\}$）中，显式将 `oldHuman` 人口 $N_{\text{old}}$ 拆分为 **活跃旧人类** $N_{\text{old}}^{\text{act}} = N_{\text{L1b}} + N_{\text{L2}}^{\text{act}} + (1 - w_{\text{polity}}) N_{\text{L1a}}$ 与 **休眠 `M4`** $N_{\text{M4}} = \sum_{u \in \{①,②,W\}} w_u N_{\text{L1a},u}$。其中 `M4` 的潜在资本份额 $k_{\text{M4}}$ 经年金/消费清算逐步流向 `L5` 平台与资产所有者（折算率 $\lambda_{\text{liq}} \in [0.25, 0.60]$），政治投票权 $p_{\text{M4}}$ 以 $\theta_{\text{proxy}}$ 被 `L5` / 利维坦代理截留：

$$
\begin{aligned}
k_{\text{old}}^{\text{eff}} &= k_{\text{old}}^{\text{act}} + (1 - \lambda_{\text{liq}}) k_{\text{M4}}, &
k_{\text{si}}^{\text{eff}} &= k_{\text{si}} + \psi_{\text{si}}\lambda_{\text{liq}} k_{\text{M4}}, \\
c_{\text{old}}^{\text{eff}} &= c_{\text{old}}^{\text{act}} \quad (c_{\text{M4}} \equiv 0), &
c_{\text{si}}^{\text{eff}} &= c_{\text{si}} + \psi_{\text{si}} c_{\text{M4}}^{\text{res}}, \\
p_{\text{old}}^{\text{eff}} &= p_{\text{old}}^{\text{act}} + (1 - \theta_{\text{proxy}} - \theta_{\text{abst}}) p_{\text{M4}}, &
p_{\text{si}}^{\text{eff}} &= p_{\text{si}} + \theta_{\text{proxy}} p_{\text{M4}} \cdot \xi_{\text{si}},
\end{aligned}
$$
其中 $\theta_{\text{abst}} \in [0.40, 0.65]$ 为彻底弃权率，$\theta_{\text{proxy}} \in [0.15, 0.35]$ 为平台/利维坦操纵代理率，$\xi_{\text{si}} \approx 0.85$（其余 `0.15` 流向操控拟社会基础设施的 `L3` 寡头）。

**重校准 2077 年 `Simplex3` 有效控制权对比（并激活 `H5 RT-2` 享乐适应 0.75× 折扣）**：

| 演化模态（2077） | 政体条件 `M4` 上界 $w_{\text{affluent}}$ | `H3` 原 `Simplex3` `(old, si, new)` | **修正后 `Simplex3` `(old, si, new)`** | 旧人类权重净变幅 | `old` 内部残余构成主导 |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **$\mathcal{R}_S$（停滞）** | `6%–10%` | `(72.0, 22.0, 6.0)` | **`(70.2, 23.5, 6.3)`** | `-1.8 pp` | `L1a` 温和世俗为主 + `L1b` 崛起 |
| **$\mathcal{R}_L$（线性）** | `28%–35%`（激活 RT-2 后） | `(24.0, 47.0, 29.0)` | **`(18.4, 51.6, 30.0)`** | **`-5.6 pp`** | `L1b` 保护区 + `L2a` 长寿寡头 |
| **$\mathcal{R}_E$（指数）** | `45%–54%`（若不折扣达 71.6%！） | `(6.0, 59.0, 35.0)` | **`(3.5, 61.5, 35.0)`** | **`-2.5 pp`** | **几乎 100% 由 `L1b` 保护区与少量 `L2a` 构成** |

> **关键结论**：引入 `H5` `M4` 代理劫持修正后，**旧人类在 `R_L` 中提前跌破 20%（`2400 → 1840 Bps`）心理防线**；且在 `R_E` 中，凡未受 `H3` `(SC-4)` *Ordnung* 隔离膜保护的 `L1a` 世俗旧人类，其有效控制权**实质归零**！

---

## 2. 深度评审 C3-2：`H4` 算法极权利维坦 vs 协议城邦对 `L3` 精英的演化竞争

### 2.1 对 `H4` `BS-4.2` 与表 3.1 的对抗性批评

`H4` 在 [h4_warfare_deterrence_leviathan.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h4_warfare_deterrence_leviathan.md#L311-L340) 正确区分了 **② 算法极权利维坦**（`α_mech ≥ 0.70`, `k_key → 3–50`）与 **③ 契约/网络城邦**（`m_net = 0`, 人口 `1.8%–4.0%`, 控制算力 `16%–22%`），但存在**两处动态演化缺陷**：

1. **忽略 `L3` 精英跨辖区选择（人才虹吸）**：`H4` 把 `②` 与 `③` 当作静态人口槽位，未建模高稀缺 `L3` 外脑共生工程师（因 `d4` 手术墙约束全球仅数千万至数亿人，边际产出极高）在**低税/高主权 `③` 协议城邦**与**高压/高算力 `②` 利维坦**之间的 Tiebout 迁移博弈。
2. **忽略 `GR-3.1` 永生继任效应与 `H4-T3` 的耦合闭环**：`H4` 假设 `k_key` 可随意压至 `3–15` 人以消解协调摩擦，但依据 `H4-T3` 自身的不等式 $\lambda_{\text{coup}} \ge \frac{\alpha_{\text{mech}} \cdot \chi_{\text{opaque}}}{k_{\text{key}}}$（基准取 $\alpha=0.8, \chi=1.0$ 演示量级）：

| 根密钥托管人数 $k_{\text{key}}$ | 50 年最低年化政变风险 $\lambda_{\min}$ | 50 年累计发生权重政变下界 | 与 `H3` `GR-3.1`（LEV）的耦合效应 |
| :---: | :---: | :---: | :--- |
| `500`（早期军技官僚委员会） | `0.16%/yr` | **`7.7%`** | 凡人每 ~25 年代际更替一次，自然形成多期背叛窗口 |
| `100` | `0.80%/yr` | **`33.0%`** | 若混入非 LEV 青年副手，存在跨代时间贴现撕裂 |
| `50`（`H4` 2077 典型上界） | `1.60%/yr` | **`55.1%`** | 半数概率在 50 年内发生零伤亡瞬时效忠切换 |
| `15`（`H4` 2077 P50） | `5.33%/yr` | **`93.1%`** | **几乎必然发生权重政变**，利维坦实际平均寿数 <19 年 |
| `5` / `3`（极端个人/寡头私钥） | `16.0%` / `26.7%/yr` | **`100.0%`** | 退化为瞬态黑天鹅易主机器（对接 `H5` `EA-3` 串谋） |

### 2.2 跨辖区 `L3` 迁移复制子方程与“利维坦留存三难定理”

设一名可迁移的 `L3` 精英（掌握核心神经工程/模型对齐/根密钥维护能力）比较滞留 **② 利维坦** 与迁往 **③ 协议城邦** 的预期净贴现效用：
$$
\begin{aligned}
U_{L} &= (1 - \tau_L) w_L + s_{\text{GW}} - c_{\text{surv}} - \lambda_{\text{coup}}(k_{\text{key}}) \cdot L_{\text{purge}}, \\
U_{P} &= (1 - \tau_P) \Gamma_P w_P + v_{\text{free}}\Omega_{\text{sov}} - f_{\text{umb}} - c_{\text{mig}},
\end{aligned}
$$
其中 $s_{\text{GW}}$ 为利维坦独占的国家吉瓦级训练集群福利，$c_{\text{surv}}$ 为认知监控与 *Lex Corporis* 缺失造成的身心隐私税（因云端外脑固件受利维坦控制，实际 $\Omega_{\text{sov}} \to 0$），$L_{\text{purge}}$ 为权重政变清算损失，$c_{\text{mig}}$ 为物理迁移与离境阻断成本（含家属质押与脑机固件解锁费）。

设辖区 `②` 内部 `L3` 留存份额为 $x_L \in [0, 1]$，遵循复制子-迁移方程 $\dot{x}_L = \eta_{\text{mob}} x_L(1 - x_L)(U_L - U_P)$。一旦 $U_P > U_L$（净迁出条件），**协议城邦即通过 `H3` 定理 3.1 的 Moloch 选择压在 5–15 年内抽干利维坦最顶尖的 `L3` 人才池**。

**推导出“利维坦留存三难（Leviathan Retention Trilemma）”**：当 $\tau_P \ll \tau_L$ 且 $\Omega_{\text{sov},P} \gg \Omega_{\text{sov},L}$ 时，利维坦为阻止 `U_P > U_L` 只能诉诸三条途径之一，**且三条途径在数学上互斥且各引爆一项致命风险**：
1. **高薪收买路径（↑ $w_L, s_{\text{GW}}$ + 专供 `L2a` LEV 配额）**：直接推高少数顶级精英的租金份额 $s_\Omega$，依据 `H2` 修正公式 $\text{EMP}_{\text{eff}} = \frac{e^2}{s(1 - s_L - s_\Omega)}$ 激化底层/候补官僚怨恨与财政赤字 `GR-2.1`；
2. **硬性锁境路径（↑ $c_{\text{mig}} \to \infty$，如强制植入闭源不可迁移神经固件）**：物理截断外流，但瞬间令 `L3` 的 $\mathcal{E}_{\text{exit}} \to 0$ 与主权激励崩溃，诱发“隐性磨洋工 / 欺骗性对齐（`H5` `BS-5.1`）”与内部研发率 $g_{\text{R\&D}}$ 衰减 30%–55%；
3. **精简核心路径（↓ $k_{\text{key}}$ 至 `3–50` 名绝对死忠，其余 `L3` 全由 `L5b` 取代）**：触发上表 `H4-T3` **权重政变风险指数爆炸**（50 年 `55%–100%`），同时丧失 `H5` `EA-3` 所需的独立人类对等监督！

**Wave 4 参数微调建议**：将 `H4` 表 3.1 中 `③ 契约/网络城邦` 在 `R_L` / `R_E` 下的 `L3` 人才富集因子单列（2077 全球 `L3` 中 **`25%–45%`** 聚居于占总人口仅 `1.8%–4.0%` 的协议城邦与霸权帝国自由港！）；同时对 `②` 利维坦的 `g_R&D` 施以人才外流惩罚乘子 $\zeta_{\text{drain}} \in [0.65, 0.90]$（除非其实施 `L2a` LEV 绑定与开放式内部算力特区，即演化出“双轨特区利维坦”）。

---

## 3. 深度评审 C3-3：`H1` `GR-1.4` 稀土镝瓶颈对老龄化护理机器人与 `PSR<2.0` 的约束

### 3.1 对 `H1` `GR-1.4` 与 `T-PHYS-3` 的实证核算与对抗性批评

`H1` 在 [h1_thermodynamic_compute_shocks.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h1_thermodynamic_compute_shocks.md#L157-L178) 与 `T-PHYS-3`（L692）算得：单台全尺寸人形机耗镝 $m_{\text{Dy}} = 60\text{ g}$，全球年产 `2,750 t/yr`，**100% 镝全供人形机**时年产量天花板为 `45.83M 台/年`，在年折旧 $\delta = 0.07$（14.3 年寿限）下稳态存量上限为 **`654.8M` 台**。**从人口老龄化与工程现实审视，该上限存在两重严重乐观偏差**：

1. **忽视跨部门镝竞价（EV / 海上风电 / 自主无人机军工）与真实折旧率**：高频物理照护与家务机器人执行器热疲劳剧烈，真实报废率更接近 **$\delta = 0.10\text{–}0.12\text{ yr}^{-1}$（8–10 年寿命）**；且机器人不可能挤占 100% 全球镝产量（与 `H4` 军用蜂群、电网风电及 EV 刚性抢矿）。若按现实可分配上限 **`25%–35%`（取 30%）** 计算：

| 情景（全球 Dy = `2,750 t/yr`, 护理+工业总需求 `2050`: **`310–360M` 台**） | 单机耗镝 $m_{\text{Dy}}$ | 分配比例 | 年折旧 $\delta$ | 年产硬顶（百万台/年） | 全球稳态存量上限 | 触壁年份（$g=1.8\times / 2.2\times$） | 相对 2050 **护理+工业**缺口 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`H1` 理论极值（100% Dy 独享）** | `60 g` | `100%` | `0.07` | `45.83M` | `654.8M` | `2037.4 / 2034.5` | 表面盈余（不可实现） |
| **现实约束基准（无 GBD 削减）** | `60 g` | **`30%`** | **`0.10`** | **`13.75M`** | **`137.5M`** | **`2035.4 / 2033.0`** | **严重缺口 `-172M ~ -222M`** |
| **晶界扩散 GBD 减镝 60%（乐观）** | `24 g` | `30%` | `0.10` | `34.38M` | **`343.8M`** | `2037.0 / 2034.2` | 勉强覆盖总量，**仍受 17 年铜矿周期制约** |
| **极端地缘断供（西方去中化情境）** | `60 g` | `15%` | `0.10` | `6.88M` | **`68.8M`** | **`2034.2 / 2032.1`** | **西方老龄社会全面失守（缺口 >75%）** |

2. **关键人口需求对照（锚定 `d4` §1.3 & `H1` `GR-1.4`）**：2050 年全球 `65+` 人口将达约 **16 亿**（其中中国 ~3.6–3.8 亿、欧盟 ~1.3 亿、日本 ~0.39 亿、韩国 ~0.19 亿），重度失能/`80+` 需高强度护理老年群体约 **3.2–4.0 亿人**。即便按 `1 台机器人照护 2 名重度老人` 的低配标准，**仅护理一域就需要 `160M–210M` 台机器人**（再加制造业与 `H4` 军警需求 `≥150M` 台）。上述 `137.5M` 天花板意味着：**在 2038–2048 年东亚与欧洲全面击穿 `PSR < 2.0` / 日本跌破 `PSR < 1.5` 的最险十年里，靠全尺寸富镝人形机彻底替代老龄护理在元素守恒上绝无可能！**

### 3.2 形态分叉修正与非对称地缘老龄冲击

本评审纠正一个重要工程盲点——**`H1` §1.4.2 指出“无稀土电机导致扭矩-重量比下降 25%–40%”，但低估了这在“老龄护理”领域的差异化逃逸价值**：室内平整医院/养老院护理机完全不需要人形机双足动态跳跃的极端扭矩密度，**采用铁氧体/同步磁阻电机的轮式双臂护理底盘（Dy 含量 = `0 g`！）**即可完成 80% 翻身、配药、监测与搬运任务，仅剩铜矿（10 kg/台）与滚珠丝杠母机约束。

因此在 Wave 4 中，应将具身机器人拆分为两类库存：`R_hum`（富镝高扭矩双足人形机，用于复杂非结构化工业/建筑/军工，受 `GR-1.4` 死锁）与 `R_care`（无稀土轮式/轨道辅助护理机，成本低且仅受铜/减速器约束，绕过 Dy 墙但替代弹性较低 $\sigma_{\text{care}} \in [0.6, 0.85]$）。据此定义区域 `r` 有效护理人力缓解率：
$$
\text{PSR}_{\text{eff}}(r, t) = \frac{P_{15\text{–}64}(r, t) + \eta_{\text{hum}} \cdot \mathbb{I}_{\text{RE-access}}(r) \cdot R_{\text{hum}}(r, t) + \eta_{\text{care}} \cdot R_{\text{care}}(r, t)}{P_{65+}(r, t) \cdot \big(1 + \Delta_{\text{LEV}}(r, t)\big)}
$$
**极具地缘冲击力的推论**：鉴于中国控制 **94%** 烧结磁体产能（`H1` 引述 2025.04 出口管制令输美暴跌 93%、西方 BOM 涨 2.85× 至 `$131k`），$\mathbb{I}_{\text{RE-access}}$ 呈现剧烈不对称——**中国尽管 `PSR` 将在 2041–2048 跌破 2.0，却独占廉价全尺寸护理人形机产能优势；而日、韩、欧在 2035–2048 撞上 `PSR<2.0/1.5` 断崖时，若不提前完成轮式无稀土标准转型，将被迫在 `$131k/台` 天价机器人与全面延迟退休/高移民冲击间痛苦抉择！**

### 3.3 主要区域老龄悬崖 × 镝磁体依赖度非对称脆弱矩阵（2035–2050）

按每 100 名 `65+` 老人约需 `12` 台专职护理机器人（对应约 `1:2` 重度失能/`80+` 人群配比，不含制造业与军警需求）测算：

| 经济体 / 区域 | `2050` `65+` 人口估值 | `PSR<2.0`（或 `<1.5`）临界年 | `2050` 护理机最低需求 | 烧结磁体自主率 / `RE-access` | 主要逃逸路径与政治风险 |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **中国大陆** | `~370M` | `2041–2048`（`<2.0`） | **`~44.4M` 台** | **极高（94% 磁体份额）** | 内需与出口配额冲突；须防范 **80% 富镝人形机优先供给军工/暗厂**挤压老龄护理 |
| **欧盟（EU-27）** | `~130M` | `2042–2048`（`<2.0`） | **`~15.6M` 台** | 极低（高度依赖进口） | 若未在 2035 前完成 `R_care` 无稀土标准切换，触发 `GR-2.1` 福利违约或激进移民政治撕裂 |
| **美国** | `~84M` | `2045–2052`（`<2.0`） | **`~10.1M` 台** | 低（去中化 BOM `2.85×`） | 依靠较高净移民与 `L2a` 延寿缓解，但护理工资通胀加剧 `H2` 双速价格撕裂 |
| **日本** | `~39M` | **2026 已破 `2.0` / `2038–42` 破 `1.5`** | **`~4.7M` 台** | 低（精加工强但重稀土缺口） | **全球首个硬撞墙压力测试场**：若 `R_care` 延误，被迫在财政破产与护理崩溃间二选一 |
| **韩国** | `~19M` | **`2035–2038`（`<2.0`）** | **`~2.3M` 台** | 低 | `TFR=0.80` 导致 2046–50 跌向 `PSR≈1.2–1.3`，全球最快依赖机器人托底的实验体 |
| **撒哈拉以南非洲** | `~75M` | **`>2077`**（人口年轻红利） | **`~9.0M` 台** | 原料潜力有但精炼极弱 | 陷入 `H4 GR-4.3` 工业阶梯断裂，反而成为全球稀土/铜矿围栏开采区与护理劳工输出源 |

> **关键耦合警报**：上述六大重点区域 2050 年仅护理端已达 **`86M+` 台**（含南亚、拉美与中东后全球达 **`~192M` 台**）；**这尚未计入工业与国防端！** 因此 `H1` `T-PHYS-3` 中“以 100% 镝稳态上限 `654.8M` 评估人形机器人替代潜力”必须被降权修正为分用途双轨上限。

---

## 4. 对 H1 / H2 / H4 / H5 的其余三大二阶生物-人口反馈质询

### 4.1 质询 `H2`（`GR-2.1`, `Thm-E1`, `Thm-E2`）：漏算 `GR-3.1` 永生财政撕裂与 `L1b` 税基漏出

- **漏洞定位**：[h2_economic_sovereign_shocks.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h2_economic_sovereign_shocks.md#L413-L425) 的 `Thm-E1` 仅把 `OADR` 作为外生参数塞入权利支出 `ent = b·OADR`，却遗漏了两项由 `H3` 主导的内生税基侵蚀楔（直接放大 `g - g_B`！）：
  1. **`GR-3.1` 遗产税与财富轮转率归零**：当 `L2a` 高净值群体跨入 LEV（剩余寿命 $L_{\text{rem}} \ge 200\text{–}500\text{ yr}$），原本按 25–30 年周期征收的遗产税/资本利得实现了税率 $\tau_{\text{est}} / L_{\text{rem}}$ **骤降 85%–95%**（50 年复利相对凡人基线多出 $7.03\text{–}7.39\times$ vs $4.95\times$ 且零分家稀释）；
  2. **`L1b` 保护区非货币化税基缩水**：若 `2077` 青年队列 `31.6%–53.4%` 隶属内部互助、低消费、部分脱嵌金融体系的 `L1b` 反现代社群，其按现行货币化流转税/所得税计算的 `g_B` 显著低于人口比例。
- **修正方程**：在 `H2` 债务动态 $d_B' = [\rho + (\gamma-1)g + (g - g_B)]d_B - pb_B$ 中增补两项修正：
  $$
  pb_B^{\text{corr}} = pb_B - \tau_{\text{est}} s_W \left(\frac{1}{L_0} - \frac{1}{L_{\text{rem}}^{\text{top}}(t)}\right) - \theta_{\text{inf}} p_F(t) \tau_L s_L - c_{\text{M4}} \cdot w_{\text{M4}}(t)
  $$
  其中 $c_{\text{M4}} \approx 0.30$（GDP 系数，含 `M4` 消费/能源托底成本）；同时提示 `H2` 若要对 `L2a` 实施替代性“**周期性假定死亡税（Deemed Realization Wealth Tax）**”，将在政治上直接激化 `L2a` 银发寡头携资本逃往 `③` 协议城邦（回流放大 `H2` 的资本逃逸弹性 $\varepsilon \uparrow$）。

### 4.2 质询 `H5`（`GR-5.3` 技能断代）：低估 `L2a` 延寿宗师与 `L1b` 线下学徒双缓冲

- **漏洞定位**：`H5` §4 认定 1958–2002 年前 AI 严格训练队列将于 **2065 年降至 0.12、2070 年归零**，从而在 `[2051, 2058, 2067]` 触发双要素 Allee 断代悬崖（`K_audit < K_crit`）。
- **生物人口修正**：这一曲线假设前 AI 专家全数按 Gompertz $\beta_0 = 0.085\text{ yr}^{-1}$ 退休/死亡。但在 **`R_L / R_E` 模态**下（恰恰也是 `H5` 认定断代风险最高的 `62% / 80%` 模态！），顶层 `10%–20%` 的顶尖系统架构师/核与半导体总工本身即位于 `L2a` LEV 早期获取阶层（2042–2056 年覆盖，此时 1985–2002 出生队列仅 43–71 岁！）。若哪怕 `20%` 存活专家获延寿 $+20\text{–}40$ 年，则 **2070 年后前 AI 宗师存量不再归零，而是出现一条 `4%–8%` 的“长寿宗师残余尾（LEV Master Tail）”**，恰好高于 `H5` 提出的 `3%` 最低学徒储备红线！
- **反讽约束（修正非零但需防“寡头私有化”）**：`L1b` 保护区虽持续增殖 AI-free 手工艺与基础读算人口（`+2.87%/yr`），但受 *Ordnung* 排斥半导体/电网重工，**不能**提供芯片冷启动能力；而 `L2a` 宗师尾若仅受雇于 `L5b` 巨头或逃往 `③` 城邦，其知识对大众公共基础设施仍相当于“私有失传”。因此建议 Wave 4 把 `H5` `GR-5.3` 的 `2077` 断代率在 `R_E` 下由 **`80%` 微调为 `68%`**（`R_L` 由 `62%` 微调为 `54%`），并显式加入 `public_vs_private_master_access` 因子！

### 4.3 质询 `H1`（`T-PHYS-4` 城市解耦）：忽略空心化高密度都市的 `TFR` 与疫病 $R_0$ 正反馈

- **漏洞定位**：`H1` `T-PHYS-4` 算出解耦门槛高达 `16,863 人/GW`，断定高生产力算力/暗厂将在 2035–2050 年不可逆迁离大都市，使城市“退化为纯生活消费与政治安全飞地”。该结论对物理选址极强，却**忽略了都市空心化对人口与生物黑天鹅的两个剧烈反馈**：
  1. **生育率二次坍塌耦合**：高收入岗位撤离后，高生活成本但低机会的留守高密度大都市将成为全球最典型的 **`L1a` + `M4` 低生育陷阱**（东京都 TFR 已率先破 1.0 至 `0.96`，首尔/上海同理），额外拉低世俗都市 $\Delta\text{TFR}_S \approx -0.08 \text{ 至 } -0.18$，进而**加速 `GR-3.3` 摇篮反转**！
  2. **流行病 $R_0$ 非线性脆弱性放大（耦合 `BS-3.1`）**：缺乏强财政维护能力（因商业地产税流失，对接 `C2` 评审）且高人口聚集度叠加医疗资源外流至 `③` 城邦的退化巨型都市，在 `BS-3.1a` 工程病原体泄漏时有效再生数 $R_0$ 与死亡率 $\Delta \lambda_0$ 显著高于分散式 `L1b` 保护区与闭环暗厂园区！建议在 Wave 4 中将都市病原体致命跳变乘以脆弱度乘子 $(1 + 0.6 \cdot \mathcal{U}_{\text{dec}}(t))$（$\mathcal{U}_{\text{dec}}=0.18 \to 0.85$ 时放大 `1.4×`）。

---

## 5. 供 Wave 4 蒙特卡洛与 Lean 4 建模的参数微调表与硬约束

### 5.1 跨论文参数微调建议清单（Delta Patches vs `calibrated_priors_2026.json` & H1–H5）

| 参数 ID | 原引用归属与基线值 | **C3 建议修正值 `[P20, P50, P80]`** | 修正依据与耦合链路 |
| :--- | :--- | :---: | :--- |
| `sim3_old_ctrl_RL_2077` | `H3` `2400 Bps` (24.0%) | **`[1450, 1840, 2300] Bps`** | 扣除 `H5` `M4` 退出态 + 代理劫持 $\theta_{\text{proxy}}=0.25$ |
| `sim3_old_ctrl_RE_2077` | `H3` `600 Bps` (6.0%) | **`[200, 350, 600] Bps`** | `R_E` 下非保护区 `L1a` 控制权几乎归零 |
| `m4_hedonic_discount` | `H5` 默认 `1.0`（RT-2 建议 0.6–0.8） | **`[0.60, 0.75, 0.90]`** | 避免 `R_E` 下富裕政体 `M4` 密度爆表至 `71.6%` |
| `m4_ballot_proxy_rate` | `H5` 隐含 `0.00`（RT-8 警示） | **`[0.15, 0.25, 0.35]`** | 选民注意力被 AI 伴侣平台/利维坦代理截留 |
| `robot_dy_alloc_share` | `H1` `T-PHYS-3` 隐含 `1.00` | **`[0.15, 0.30, 0.50]`** | EV/风电/国防竞争，稳态人形上限 `69M–229M`（未含 GBD） |
| `robot_wear_deprec_delta` | `H1` `T-PHYS-3` `0.07/yr` | **`[0.09, 0.10, 0.12]/yr`** | 高频接触护理/工业磨损导致 8–11 年更新周期 |
| `care_bot_nonRE_subst` | 新增拆分变量（无 Dy 轮式） | **`[0.55, 0.70, 0.85]`** | 可缓解室内平地照护，不替代双足非结构化作业 |
| `l3_citystate_cluster_2077` | 新增空间分布系数 | **`[0.25, 0.35, 0.45]`** | 占全球人口 `<4%` 的城邦/自由港虹吸超三成 `L3` |
| `leviathan_rd_drain_mult` | `H4` 隐含 `1.00` | **`[0.65, 0.80, 0.90]`** | 人才外流或硬锁境诱发磨洋工/对齐退化惩罚 |
| `gr53_cliff_prob_RE_RL` | `H5` `R_L: 0.62, R_E: 0.80` | **`R_L: 0.54, R_E: 0.68`** | 计入 `L2a` LEV 延寿延长 20% 宗师队列 +20–40 年 |
| `urban_hollow_bio_mult` | 新增都市解耦疫情乘子 | **`1 + 0.6 * U_dec`（最高 `~1.5x`）** | `T-PHYS-4` 空心高密度城市耦合 `BS-3.1a` $R_0$ 放大 |

### 5.2 对 Wave 4 蒙特卡洛（`sim/`）与 Lean 4 形式化的五条硬约束（Hard Invariants）

1. **【人口-政体守恒约束】**：在任意仿真步 $t$ 与模态 $m$ 下，必须满足 `M4` 栖息人口不超过非保护区、非深度失能缓冲带总人口之 85%：$\sum N_{\text{M4}}(t) \le 0.85 \cdot \big(N_{\text{Hegemon}} + N_{\text{Leviathan}} + N_{\text{Westphalian}}\big)$；且 `oldHuman` 控制权须按“活跃旧人类 + 未清算未劫持残值”计量。
2. **【双种群形态元素守恒约束（对接 `Basic.lean` `Bps`）】**：具身机器人库存须严格拆分为富镝 `R_hum` 与无稀土 `R_care`，任何单步新增量必满足 $m_{\text{Dy}} \Delta R_{\text{hum}}(t) \le \alpha_{\text{alloc}} \cdot S_{\text{Dy}}(t)$，且对西方的有效配额须乘以去中化地缘折减因子 $\mathbb{I}_{\text{RE-access}}(r,t) \in [0.2, 1.0]$。
3. **【利维坦留存-政变互斥约束（对接 `H4-T3`）】**：不允许任何仿真轨迹同时设定“算法利维坦 `k_key ≤ 50`”、“高 `L3` 自主创新率 `≥ 1.0×`”且“50 年零权重政变”——在 Lean 4 中应新增交叉引理 `leviathan_trilemma_incompatible`：若 `U_P > U_L` 且拒绝高薪（保护 `EMP_eff`）及拒绝锁境（保护 `g_R&D`），必有 `k_key` 收缩导致 `coup_hazard` 严格突破 `H4-T3` 失稳阈值。
4. **【`GR-3.1` 财政耦合不变量（对接 `H2` `Thm-E1`）】**：在 `R_L`/`R_E` 下，只要 `LEV` 仅向顶层资本持有者开放，遗产清算税基收缩率与退休年限拉伸不得视为常数零；而在 `L1b` 比例 $p_F(t) > 15\%$ 时必须引入非货币化税基折减 $\theta_{\text{inf}}$。
5. **【`GR-5.3` 延寿公共可达性谓词】**：Lean 4 验证 `EA-2` 技能不可逆滞回时，须把保留度 `ρ_0` 修正为 `ρ_preAI_mortal + ρ_LEV_public`，清晰区分“人类整体技能灭绝”与“技能被极少数 `L2a`/`③` 城邦寡头私有垄断”这两种本质截然不同的历史终局！

### 5.3 跨假说双重计权去重审计表（Double-Counting Audit for Wave 4 MC）

| 交叉事件对 | 重叠风险表现 | 唯一归属与切割边界（防重复扣减） |
| :--- | :--- | :--- |
| **`H3 GR-3.3` × `H5 M1/M4`** | 两处同时建模高生育反现代群体 `15%` 与世俗拟社会退缩 | **`L1b/M1` 人口规模由单一 Leslie 引擎（`d6` 校准）统一输出**；`H5` 仅提供 `w_2077`（`M4`）与 `M2/M3/M5` 内部文化分配比例，严禁二次乘减 `TFR_S`！ |
| **`H3 GR-3.1` × `H2 GR-2.1`** | 不平等 LEV 固化与老龄财政违约均推高 `EMP` 与债务率 `d_B` | `H2` 负责基线 `OADR` 养老支出项；`H3` **仅输出增量差** $\Delta_{\text{LEV}} = \frac{\tau_{\text{est}} s_W}{L_0} - \frac{\tau_{\text{est}} s_W}{L_{\text{rem}}^{\text{top}}}$，不重复计入自然老龄化 |
| **`H3 定理 3.2` × `H4 BS-4.2`** | 委托-代理橡皮图章失效与军警“权重政变”同属代理失控 | `H3 定理 3.2` 刻画**一般民事/资本域控制权隐性流失**（`L1/L3 → L5`）；`H4 BS-4.2` 仅刻画**根密钥急性易主跳变**（$\alpha_{\text{mech}} \ge 0.7$ 时独占暴力机器） |
| **`H3 BS-3.1a` × `H1 T-PHYS-4`** | 都市空心化既压低 `TFR` 又提高传染病致死 | 城市解耦度 $\mathcal{U}_{\text{dec}}(t)$ 仅由 `H1` `T-PHYS-4` 单向驱动；`H3` 读取 $\mathcal{U}_{\text{dec}}$ 作为疫情跳幅乘子 `1 + 0.6 * U_dec`，严禁反向修改 `H1` 工业选址成本 |
| **`H3 GR-3.2` × `H5 GR-5.1`** | 认知带宽鸿沟与公共信道崩溃均推高 `TC*` 共识成本 | `H5 GR-5.1` 负责**无签名合成噪声**推高的 $\beta_N / \text{SNR}$；`H3 GR-3.2` 负责**$10^6$ vs $39\text{ bit/s}$ 跨层失真**造成的 $\Pi_{\text{spec}}$，两者正交相加并截断于 $V_{\text{gov}}$ |
| **`H3 (SC-2)` × `H1 BS-1.3`** | 轨道散热被凯斯勒综合征封锁直接抬升地球掠夺价值 $V_{\text{exprop}}$ | 触发 `H1 BS-1.3`（LEO 凯斯勒级联）时，强制将 `H3 (SC-2)` 轨道迁移参数 $\theta_{\text{orb}}$ 冻结在撞击前水平（并下调 `SCE` 稳态概率 `-12 pp` 至 `-22 pp`） |

### 5.4 Wave 4 Lean 4.37.1 交叉耦合引理蓝图（零 Mathlib，衔接 `Basic.lean`）

以下接口直接复用 `FutureHistory.Basic` 的 `Bps` 与 `Simplex3`（`10000 = 100%`），零 `sorry`、零裸 `axiom`，供 Wave 4 并入 `Couplings.lean`：

```lean
/-
  C3 跨领域耦合引理蓝图：衔接 FutureHistory.Basic (Bps / Simplex3) 与 H4-T3 / H5-M4
  全部整数不等式均可由 omega / decide 直接机器闭合验证
-/
namespace FutureHistory.C3Couplings

/-- 1. C3-2 利维坦留存三难结构：L3 可逃逸至协议城邦时，三大缓解阀不可同时关闭 -/
structure LeviathanTrilemma where
  u_protocol_bps : Int   -- ③ 协议城邦对 L3 净效用 U_P (标准化万分比)
  u_leviathan_bps: Int   -- ② 算法利维坦基线净效用 U_L
  s_omega_bps    : Int   -- 顶层租金截留 s_Ω (推高 H2 EMP_eff)
  s_omega_cap    : Int   -- 不引爆 EMP 的最大允许租金上限
  c_mig_bps      : Int   -- 硬锁境成本 c_mig (越高研发衰减越重)
  c_mig_cap      : Int   -- 不引发研发崩盘与 BS-5.1 的锁境上限
  k_key          : Int   -- 根密钥托管人数 (>0)
  alpha_chi_bps  : Int   -- H4-T3 分子 α_mech * χ_opaque (bps)
  coup_tol_bps   : Int   -- 可接受的年化权重政变风险上限 (bps/yr)
  h_pos          : 0 < k_key ∧ 0 < alpha_chi_bps
  h_drain        : u_protocol_bps > u_leviathan_bps -- 存在 L3 净迁出压力

/-- 若拒绝高薪(s_Ω ≤ cap)且拒绝锁境(c_mig ≤ cap)而硬压 k_key 导致 H4-T3 失稳 -/
def isTrilemmaBroken (t : LeviathanTrilemma) : Prop :=
  t.s_omega_bps ≤ t.s_omega_cap ∧
  t.c_mig_bps ≤ t.c_mig_cap ∧
  t.alpha_chi_bps > t.coup_tol_bps * t.k_key

/-- 2055 典型算法利维坦见证：k_key=15, α·χ=8000 bps (0.8), 容忍线 200 bps/yr (2%) => 8000 > 3000 必破界！ -/
def witnessLeviathan2055 : LeviathanTrilemma where
  u_protocol_bps := 8500; u_leviathan_bps := 6200
  s_omega_bps := 1800; s_omega_cap := 2000
  c_mig_bps := 1500; c_mig_cap := 2500
  k_key := 15; alpha_chi_bps := 8000; coup_tol_bps := 200
  h_pos := by omega
  h_drain := by omega

/-- 2. C3-1 M4 食莲者人口栖息守恒与代理劫持折算 (Bps) -/
structure M4PolityBound where
  m4_world_bps      : Int   -- 全球 M4 占比 (bps)
  affluent_pop_bps  : Int   -- ①+②+残余威斯特伐利亚总占比 (bps)
  max_density_bps   : Int   -- 富裕政体内 M4 生理/制度上限 (8500 = 85%)
  h_valid           : 0 ≤ m4_world_bps ∧ 0 ≤ affluent_pop_bps ∧ affluent_pop_bps ≤ 10000
  -- 守恒约束: m4_world_bps * 10000 ≤ max_density_bps * affluent_pop_bps
  h_density_ok      : m4_world_bps * 10000 ≤ max_density_bps * affluent_pop_bps

/-- 检验 R_E 2077 激活 RT-2 折扣后合法 (m4=2500, affluent=5200 => 48.1% ≤ 85%) -/
def witnessM4REDiscounted : M4PolityBound where
  m4_world_bps := 2500; affluent_pop_bps := 5200; max_density_bps := 8500
  h_valid := by omega
  h_density_ok := by omega

/-- 3. C3-3 富镝人形机元素守恒约束 (单位: 千台, 吨, 克) -/
structure DyAllocationBound where
  dy_supply_t      : Int   -- 全球年镝供给 (2750 t)
  alloc_bps        : Int   -- 机器人可获分配比例 (3000 = 30%)
  m_dy_g_per_unit  : Int   -- 单机耗镝 (60 g 或 GBD 24 g)
  annual_build_k   : Int   -- 年产量 (千台)
  h_pos            : 0 < dy_supply_t ∧ 0 < m_dy_g_per_unit ∧ 0 ≤ alloc_bps ∧ alloc_bps ≤ 10000
  -- 守恒: annual_build_k * m_dy_g_per_unit * 10000 ≤ dy_supply_t * 1000 * alloc_bps
  h_dy_ok          : annual_build_k * m_dy_g_per_unit * 10000 ≤ dy_supply_t * 1000 * alloc_bps

/-- 2035 现实约束见证 (2750t, 30%, 60g/台, 年产 13750 千台 = 13.75M/yr) -/
def witnessDy2035 : DyAllocationBound where
  dy_supply_t := 2750; alloc_bps := 3000; m_dy_g_per_unit := 60; annual_build_k := 13750
  h_pos := by omega
  h_dy_ok := by omega

end FutureHistory.C3Couplings
```

### 5.5 本评审对 `01_EMPIRICAL_BASELINE_2026.md` 与 `H3` 的回溯自检

1. **自检 `H3` 内部一致性**：`H3` §1.4 表中 `R_L 2077` 原值 `24%` 旧人类权重未扣除 `H5 M4` 休眠态与平台选票代理劫持，本评审主动下调至 **`18.4%`**；`R_E 2077` 由 `6%` 下调至 **`3.5%`**。`H3` 自身 `SC-1~5` 稳态见证在 `M4` 注入后仍**完全成立**（因为 `M4` 侵蚀的是 `L1a` 世俗群体，不穿透 `L1b` 的 *Ordnung* 隔离膜！）。
2. **自检 `01_EMPIRICAL_BASELINE_2026.md` `T9` 耦合**：基线总论已正确发现“50 年外科手术上限仅 `0.77%` < 2077 渗透 P50 `5.5%`”，验证了 `H3 BS-3.2`（非手术突破）在 P50 轨道下实际隐含了**至少一次半侵入微创/声遗传门槛松动**——Wave 4 必须将 `neurosurg_cap` 与 `bci_nonsurg_break` 强制显式耦合，避免 P50 轨迹违规穿墙！
3. **自检 `H3` `BS-3.3`（Em 突破）与 `H2` 劳动份额**：二者在“无资本劳动工资跌向边际复制成本”上完全同构；但在 `R_E` 下同时模拟 `Em` 与 `L5` 时，Wave 4 须将二者视为同一竞争弹性池 $L_{\text{eff}} = S_{\text{em}}N_{\text{em}} + S_{\text{L5}}N_{\text{L5}}$，避免重复压低 `s_L` 两次。

---

## 6. 交叉引用文献与仓库内溯源锚点

- `H1`: [h1_thermodynamic_compute_shocks.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h1_thermodynamic_compute_shocks.md)（`GR-1.4` L157–L178, `T-PHYS-3` L692, `T-PHYS-4` L434–L470）
- `H2`: [h2_economic_sovereign_shocks.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h2_economic_sovereign_shocks.md)（`GR-2.2` 表 3.3 L208–L217, `EMP_eff` L223–L230, `Thm-E1/E2` L413–L425）
- `H3`: [h3_speciation_bci_bioshocks.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h3_speciation_bci_bioshocks.md)（§1.4 `Simplex3`, `GR-3.1~3.3`, `BS-3.1~3.3`, 定理 3.1–3.3）
- `H4`: [h4_warfare_deterrence_leviathan.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h4_warfare_deterrence_leviathan.md)（`BS-4.2` L225–L261, 表 3.1 L331–L342, `H4-T3` L367/L501–L535, `H4-T4` L374）
- `H5`: [h5_epistemics_religion_blackswans.md](file:///home/antigravity/future-history/debates/wave2_hypotheses/h5_epistemics_religion_blackswans.md)（`GR-5.2` L237–L301, `GR-5.3` L306, `M1–M5` L598–L626, `RT-2`/`RT-8` L1038–L1044）
- 基线数据：[d4_demographics_bio_bci.md](file:///home/antigravity/future-history/data/raw/d4_demographics_bio_bci.md)（`PSR` 临界年、72,967 神经外科墙、Gompertz $\beta_0$）、[d6_society_epistemics.md](file:///home/antigravity/future-history/data/raw/d6_society_epistemics.md)（Leslie 矩阵、49% 妄想顺从强化率）、[01_EMPIRICAL_BASELINE_2026.md](file:///home/antigravity/future-history/docs/01_EMPIRICAL_BASELINE_2026.md)
