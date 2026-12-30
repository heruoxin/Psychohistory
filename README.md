# Psychohistory · 地球文明五十年未来史学研究（2027–2077）

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0_(MIT_%2B_NO_CLAUDE)-crimson.svg)](LICENSE)
[![Lean 4.37.1](https://img.shields.io/badge/Lean-4.37.1_%7C_0_sorry_%7C_0_Mathlib-blue.svg)](lean/)
[![Monte Carlo](https://img.shields.io/badge/Simulation-150k_Global_%2B_130k_US--China-brightgreen.svg)](sim/)
[![Language](https://img.shields.io/badge/Docs-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-orange.svg)](#-%E6%8E%A8%E8%8D%90%E9%98%85%E8%AF%BB%E5%9B%9B%E4%BB%BD%E9%80%9A%E4%BF%97%E6%98%93%E8%AF%BB%E7%89%88%E8%A7%A3%E8%AF%BB)

> **用“2026 年底真实经验数据 × 耦合随机仿真 × Lean 4 数学证明”取代科幻拍脑袋，绘出一张可核验、可证伪、可迭代的未来五十年文明地形图。**

本项目（`FutureHistory-2027-2077`）以 **2026 年 12 月 29 日** 为经验起点，针对未来 50 年（2027–2077）地球文明在人工智能三种可能演进节奏——**停滞（$\mathcal{R}_S$）、线性稳步（$\mathcal{R}_L$）、指数狂飙（$\mathcal{R}_E$）**——下的演化轨迹，完成了 **150,000 轨全球六板块耦合蒙特卡洛模拟**、**130,000 轨中美十年半年度博弈模拟**、**8 个跨国普通家庭的 50 年微观账本投影**，以及 **15 个原生 Lean 4.37.1 形式化证明模块（16,935 行、765 条定理与引理、零 `sorry`、零外部依赖）**。

所有核心结论都附带可证伪的现实观测哨兵，欢迎人类读者阅读思辨，也欢迎后续 AI 代理按本页指南复现、编译与增量推演。

---

## 📖 推荐阅读：四份通俗易读版解读

原版三份长篇报告总计约 **60 万字**、包含大量跨学科数学公式与形式化代码锚点。为了方便大众读者、决策者与产业界快速吸收，我们将全套成果拆解并改写为**四份零门槛简体中文通俗读本**，建议按顺序阅读：

| 序号 | 通俗解读本（点击直接阅读） | 对应完整原卷（原字数） | 这篇讲什么？ | 推荐读者 |
| :-: | :--- | :--- | :--- | :--- |
| **00** | **[未来史学核心总览与导读](guides/00_未来史学核心总览与导读.md)** | 全库综合导读 | **10 分钟看懂全貌**：10 大最颠覆直觉的结论、50 年核心指标速查表、未来 3–5 年风向标、专业词“大白话词典” | **所有读者（首读）** |
| **01** | **[地球文明五十年通俗解读（2027–2077）](guides/01_全球五十年通俗解读_2027_2077.md)** | [全球五十年 V2 终版](CHRONICLE_2027_2077_CN.md)（21.8 万字） | **看大势**：四道宇宙硬墙、三条平行未来路线、四大时代演变、六大区域命运分流、2077 五大结局与五大无悔防线 | 战略、政策与长期趋势关注者 |
| **02** | **[中美 AI 十年竞争通俗解读（2027–2037）](guides/02_中美AI十年竞争通俗解读_2027_2037.md)** | [中美十年竞争长卷](US_CHINA_AI_CHRONICLE_2027_2037_CN.md)（21.0 万字） | **看当下**：六层产业栈“镜像错配”、中国开源阳谋、三大技术大势如何翻转胜负、上下半场拐点与投资/产业无悔剧本 | 科技从业者、管理者与投资者 |
| **03** | **[普通人五十年生活通俗解读（2027–2077）](guides/03_普通人五十年生活通俗解读_2027_2077.md)** | [八国普通人微观口述史](MICRO_HISTORY_ORDINARY_LIVES_2027_2077_CN.md)（17.4 万字） | **看自己**：8 个跨国普通家庭 50 年收支旧账、衣食住行医教老死巨变、**五条跨宇宙无悔生活策略**与七大家庭预警信号 | 职场人、家长与每一个普通家庭 |

```mermaid
flowchart LR
    G0["00 总览与导读\n10 分钟抓住核心全貌"] --> G1["01 全球五十年\n宏观文明与区域终局"]
    G0 --> G2["02 中美 AI 十年\n产业栈博弈与投资剧本"]
    G0 --> G3["03 普通人五十年\n家庭账本与生存策略"]
    G1 -.->|"决定宏观气候"| G2
    G2 -.->|"塑造首十年现实"| G3
```

---

## ⚡ 一分钟速览：本研究最核心的 6 组硬数据

以下均取自 **150,000 轨全球 V2 仿真** 与 **130,000 轨中美专项仿真** 的 60% 中心主流走廊中位数（`P50`）：

1. **2032“假寒冬”峰（`35.85%` 停滞权重峰）**：2028–2031 年 AI 会同时撞上美国 60.8 个月电网并网死区、早期 GPU 折旧悬崖（美五大云自由现金流折旧覆盖率于 2029 上半年探底 `50.15%`）与文本墙，美股回调 ≥40% 的概率高达 `78.2%`；但冰面之下，**2032 年中国全尺寸人形机 BOM 跌破 2 万美元**，**2033 年全球人类劳动收入占比跌破 50%**。
2. **2037 中美十年竞争四大终局**：最可能走向 **G2“美硅脑云端—中硅躯制造”双轨分治（`33.21%`）**，其次为 **中方开源—绿电—具身综合反超（`27.93%`，停滞宇宙中高达 `80.2%`）**、**美方认知算力单极霸权（`21.07%`，但背负 128.1% 双楔美债与电网高压）**、以及 **制裁—稀土—台海断链休克（`17.79%`）**。全球第三方约 **`64%–68%`** 锁定“双栈两边通吃”。
3. **2077 全球经济与分配大翻转**：全球实际产出放大至 2026 年的 **`14.23 倍`**，**`71.8%`** 工作自动化；人类劳动收入占比从 `52.8%` 跌至 **`31.3%`**，而不可复制的地段与冷源“位置租金”从 `10.0%` 飙至 **`24.8%`**；各国靠**“并网权换 25% 算力股权（SCWF）”与位置税**托起占 GDP **`15.1%`** 的全民分红。
4. **物理形态与区域大洗牌**：近七成（`67.5%`）算力与黑灯工厂撤离大城市；以极地冷源与协议城邦为代表的**非领土冷源飞地**仅凭 `5.7%` 人口承接全球 **`28.1%`** 算力、创下 **`3.69×`** 全球最高民生福祉；东亚以每万人 **`12,017 台`**（北美 `4.2 倍`）的机器人密度硬渡老龄化深谷。
5. **三元控制权与“摇篮反转”**：到 2077 年，纯硅基 AI 综合控制权首次过半（**`50.08%`**，但并非单一“天网”，而是主权 `L` / 开源 `W` / 个人外脑 `S` 三物种循环制衡，有效物种数 `2.65`），活跃旧人类退至 **`39.93%`**，脑机新人类 `5.17%`；与此同时，拒绝屏幕、土地信托化、零外部补贴的自然人保护区靠人口复利接管了全球 **`41.6%`** 的 `<25` 岁年轻人。
6. **生存率并非宿命（`78.79%` 存续 vs `21.21%` 不可逆崩溃尾）**：全局敏感性审计证明，超过九成的尾部灾难方差取决于人类能否切断灾难级联（核指挥人工硬复核、保留 `≥3%` 离线冷启动学徒、分层生物防火墙、备用大型变压器库与亚兰道尔可逆计算）。

---

## 📚 完整原卷、专题论著与仓库导航

若您希望深入查验每一条结论背后的数据来源、对抗辩论与数学证明，请按以下层级浏览本仓库：

```text
Psychohistory/
├── README.md                                  # 本页：人类易读中文门户 + AI 编译推演指令
├── LICENSE                                    # MIT + NO CLAUDE License (MITNC-1.0)
├── requirements.txt                           # Python 仿真唯一第三方依赖（numpy）
├── CHARTER.md                                 # 项目研究宪法：四阶反文学化铁律与七大维度
├── guides/                                    # 【推荐首读】4 份面向大众的通俗易读版解读
│   ├── 00_未来史学核心总览与导读.md
│   ├── 01_全球五十年通俗解读_2027_2077.md
│   ├── 02_中美AI十年竞争通俗解读_2027_2037.md
│   └── 03_普通人五十年生活通俗解读_2027_2077.md
├── CHRONICLE_2027_2077_CN.md                  # 完整原卷 1：全球五十年 V2 主编年史（约 21.8 万字）
├── US_CHINA_AI_CHRONICLE_2027_2037_CN.md      # 完整原卷 2：中美 AI 十年竞争长卷（约 21.0 万字）
├── MICRO_HISTORY_ORDINARY_LIVES_2027_2077_CN.md # 完整原卷 3：八国普通人微观史档案（约 17.4 万字）
├── CHRONICLE_2027_2077_V1_CN.md               # V1 基准对照存档（120k V1 仿真）
├── data/                                      # 2026 经验底稿 (d1..d7) + 249 先验 & 47 节点冲击 JSON
├── debates/                                   # Wave 2 假说 (h1-h5) + Wave 3 互审 (c1-c5) + 红队审计 (rt1-rt2)
├── docs/                                      # 架构总纲、原技术 README 与七卷专题论著 (01..07)
├── lean/                                      # Lean 4.37.1 零 Mathlib 形式化证明库（15 模块, 16,935 行）
├── sim/                                       # 全球 150,000 轨 V2 仿真引擎、敏感性审计与证书生成器
├── us_china_2027_2037/                        # 中美十年专项全栈（架构、数据、辩论、130k 仿真）
└── micro_lives_2027_2077/                     # 八国普通人微观账本投影引擎与数据真值包
```

- **原技术档案门户**（含完整 Git 里程碑表与详细定量表）：[docs/README_TECHNICAL.md](docs/README_TECHNICAL.md)
- **形式化与数值架构总纲**：[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) ｜ [us_china_2027_2037/ARCHITECTURE_US_CHINA.md](us_china_2027_2037/ARCHITECTURE_US_CHINA.md)
- **七卷专题理论与全库审计总账**：[01 经验基线](docs/01_EMPIRICAL_BASELINE_2026.md) · [02 冲击故障树](docs/02_SHOCK_TAXONOMY_BAYESIAN.md) · [03 十六条文明公理](docs/03_AXIOMATIC_SYSTEM.md) · [04 三模态轨迹](docs/04_REGIME_TRAJECTORIES.md) · [05 三元本体博弈](docs/05_TRIPARTITE_ONTOLOGY.md) · [06 会商演化史](docs/06_COUNCIL_SYNTHESIS.md) · [07 全库溯源审计](docs/07_GIT_PROVENANCE_AND_AUDIT.md)

---

## 🤖 后续 AI 编译、复现与迭代推演指令手册

本仓库是一套**活的形式化科学仪器**。所有数值与定理均可一键在本地复现；随着 2027–2035 年现实世界数据陆续出炉，后续 AI Agent 或研究者可以直接基于本仓库更新参数、重跑蒙特卡洛、重签 Lean 4 证明并生成新版本推演。

### 1. 环境初始化（Python 3.10+ & Lean 4.37.1，零 Mathlib）

> **轻量级设计**：Python 仿真层仅依赖 `numpy` 与标准库；Lean 4 证明库**零 Mathlib 依赖**（`packages: []`），冷编译仅需数十秒，不会拉取数 GB 数学库。

```bash
# 1. 克隆仓库
git clone https://github.com/heruoxin/Psychohistory.git
cd Psychohistory

# 2. 安装 Python 仿真依赖（仅需 numpy）
pip install -r requirements.txt

# 3. 安装 elan（自动识别 lean/lean-toolchain 中的 leanprover/lean4:v4.37.1）
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh -s -- -y
export PATH="$HOME/.elan/bin:$PATH"
```

### 2. 全链路一键复现与形式化编译指令

请在**仓库根目录**依次执行以下全部或部分步骤（固定确定性随机种子，结果可复现）：

```bash
# ─── Step 1：校验上游单真值 JSON 合法性 ───
python3 -m json.tool data/calibrated_priors_2026.json > /dev/null
python3 -m json.tool data/shock_matrix_2027_2077.json > /dev/null

# ─── Step 2：复现全球 50 年 150,000 轨 V2 仿真 + 导出 Lean 证书 + 25 旋钮敏感性审计 ───
# 注意：run_monte_carlo.py 使用包内导入，务必在仓库根目录以 -m 方式运行（SEED=20261229，约 3–4 分钟）
python3 -m sim.run_monte_carlo
python3 sim/export_lean_certificates.py      # 自动更新 lean/FutureHistory/ChronicleProofs.lean
python3 sim/sensitivity_audit.py             # 复现 25 旋钮 Sobol / CRN-Morris / PRCC 审计（约 2 分钟）

# ─── Step 3：复现中美 10 年 130,000 轨半年度仿真 + 导出 Lean 证书 ───
# SEED=20272037，约 30 秒
python3 us_china_2027_2037/sim/run_us_china_mc.py
python3 -m json.tool us_china_2027_2037/sim/outputs/us_cn_ci60_2027_2037.json > /dev/null
python3 us_china_2027_2037/sim/export_us_cn_lean_certs.py  # 自动更新 lean/FutureHistory/USChinaChronicleProofs.lean

# ─── Step 4：复现八国普通人家庭微观账本（依赖 Step 2 & Step 3 的输出 JSON） ───
python3 micro_lives_2027_2077/sim/project_micro_ledgers.py
python3 -m json.tool micro_lives_2027_2077/data/eight_personas_ledgers.json > /dev/null

# ─── Step 5：Lean 4.37.1 全库 15 模块（16,935 行 / 765 条定理与引理）编译与质量门禁 ───
cd lean
lake build                                   # 全库构建：必须 0 errors, 0 warnings

# （可选）单模块快速无锁核验，适合并行开发期：
# lake env lean FutureHistory/Axioms.lean
# lake env lean FutureHistory/USChinaCompetition.lean
# lake env lean FutureHistory/ChronicleProofs.lean
# lake env lean FutureHistory/MicroLivesProofs.lean

# 静态卫生门禁（仅匹配代码行，严禁任何 sorry / admit / native_decide / unsafe / partial 或裸 axiom）
python3 -c '
import pathlib, re, sys
pat = re.compile(r"(^\s*axiom\s+|\b(sorry|admit|native_decide|unsafe|partial)\b)")
hits = []
for p in sorted(pathlib.Path(".").rglob("*.lean")):
    in_block = False
    for i, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
        s = line.strip()
        if s.startswith("/-"): in_block = True
        if in_block:
            if "-/" in s: in_block = False
            continue
        code = line.split("--", 1)[0]
        if pat.search(code):
            hits.append(f"{p}:{i}: {line}")
if hits:
    print("\n".join(hits)); sys.exit(1)
print("PASS: 0 sorry / 0 admit / 0 bare axiom / 0 native_decide / 0 unsafe / 0 partial")
'

# 内核公理纯净度抽检（确认无任何隐藏公理污染）
printf 'import FutureHistory\n#print axioms FutureHistory.axiom_system_consistent\n#print axioms FutureHistory.ChronicleProofs.labor_share_50yr_collapse_gt_18pp\n#print axioms FutureHistory.USChinaCompetition.us_china_2027_2037_master_synthesis\n' \
  | lake env lean --stdin
```

### 3. 单真值修改地图（SSOT 入口索引）

后续 AI 或研究者若想调整假设、做反事实压力测试或录入新一年真实世界数据，请严格按单真值（Single Source of Truth）流向修改，切勿直接手改下游证书或报告数字：

| 你想做的推演任务 | 上游修改入口 | 必跑更新脚本 | 下游受检 Lean 4 模块 |
| :--- | :--- | :--- | :--- |
| 更新 2026+ 全球经验参数与三模态先验 | `data/calibrated_priors_2026.json` | `python3 -m sim.run_monte_carlo` → `sim/export_lean_certificates.py` | `ChronicleProofs.lean`、`Basic.lean` |
| 调整 47 节点灰犀牛/黑天鹅概率或 Hawkes 级联 | `data/shock_matrix_2027_2077.json`、`sim/shocks.py` | `python3 -m sim.run_monte_carlo` → `sim/sensitivity_audit.py` | `StochasticCI.lean`、`ChronicleProofs.lean` |
| 修改全球动力学方程或六板块参数 | `sim/model.py` | `python3 -m sim.run_monte_carlo` → `sim/export_lean_certificates.py` | `Regimes.lean`、`RegionalDivergence.lean`、`ChronicleProofs.lean` |
| 更新中美六层产业栈先验或双边冲击 | `us_china_2027_2037/sim/us_cn_model.py` | `us_china_2027_2037/sim/run_us_china_mc.py` → `export_us_cn_lean_certs.py` | `USChinaCompetition.lean`、`USChinaChronicleProofs.lean` |
| 重新投影八国普通人家庭微观收支账本 | 上游 JSON 或 `micro_lives_2027_2077/sim/project_micro_ledgers.py` | `python3 micro_lives_2027_2077/sim/project_micro_ledgers.py` | `MicroLivesProofs.lean` |
| 新增或证伪文明底层公理与定理 | `lean/FutureHistory/Axioms.lean` 及各专题 `.lean` | `cd lean && lake build` | 全部 15 个模块 |

### 4. 给后续 AI Agent 的标准续写 / 贝叶斯更新推演指令（Prompt 模板）

当你需要让一个编程/科研 AI Agent 接手本仓库进行**新年度贝叶斯更新（如录入 2027–2030 现实哨兵数据）**或**新专题/反事实推演**时，可以直接复制以下指令作为任务书：

```markdown
你正在接手开源形式化未来史学仓库 `Psychohistory`（基于 `MITNC-1.0` 许可，请先确认运行环境符合根目录 `LICENSE` 条款）。

### 一、必读规范（动手前先读）
1. 阅读 `CHARTER.md`（四阶反文学化铁律）与 `docs/ARCHITECTURE.md`（或中美专项 `us_china_2027_2037/ARCHITECTURE_US_CHINA.md`）。
2. 严禁脱离实证数据与数学模型进行科幻文学式臆测；所有新增预测必须锚定可溯源的真实数据、显式冲击概率、蒙特卡洛 60% 置信区间 `[P20, P80]` 与 Lean 4 机检定理。

### 二、本次推演任务（由用户填入具体目标）
- 任务类型：[贝叶斯哨兵校准 / 反事实分支实验 / 新增区域或行业专题]
- 新增实证观测或假设变更：[例如：2027Q4 观测到 O-01 研发加速倍率 = X、S-UC05 美国并网排队 = Y 个月……]

### 三、必须严格执行的五步闭环流水线
1. **单真值更新**：先记录新增实证来源，再修改上游 JSON（`data/calibrated_priors_2026.json`、`data/shock_matrix_2027_2077.json`）或仿真模型（`sim/model.py`、`us_china_2027_2037/sim/us_cn_model.py`），确保单真值守恒（概率单纯形 `= 10000 bps`、Hawkes 谱半径严格 `< 1`）。
2. **确定性仿真重跑**：在仓库根目录运行对应脚本（`python3 -m sim.run_monte_carlo`、`python3 us_china_2027_2037/sim/run_us_china_mc.py`、`python3 micro_lives_2027_2077/sim/project_micro_ledgers.py`），校验 `0 NaN/Inf` 与全部内置硬断言。
3. **自动导出与形式化编译**：运行 `sim/export_lean_certificates.py` 与 `us_china_2027_2037/sim/export_us_cn_lean_certs.py`；若新增或触发反模型分支，在 `lean/FutureHistory/` 中补充无外部依赖的 Lean 4.37.1 定理。
4. **硬门禁验收**：进入 `lean/` 执行 `lake build`，必须达成 **0 errors、0 warnings、0 `sorry`、0 `admit`、0 裸 `axiom`、0 `native_decide`**，并用 `#print axioms` 抽检新增定理仅依赖 Lean 标准公理。
5. **双层文档同步**：先更新对应学术长卷/专题文档并标明改动前后的 `P50 [P20, P80]` 对比，再同步刷新 `guides/` 下对应的通俗易读版，最后按语义化提交信息保留完整 Git 血缘。
```

---

## ⚖️ 许可协议（MITNC-1.0）

本项目采用 **[MIT + NO CLAUDE License (MITNC-1.0)](LICENSE)**（`SPDX-License-Identifier: LicenseRef-MITNC-1.0`）发布。

- **对绝大多数个人、研究机构与商业企业高度友好**：向除排除主体外的任何人或组织授予与标准 MIT 相同的免费权限——可自由使用、复制、修改、合并、发布、分发、再许可及**用于商业用途**（注：`MITNC` 中的 `NC` 代表 **No Claude**，**并非**非商业限制）。
- **明确排除条款与数据挖掘保留**：依据 [`LICENSE`](LICENSE) 第 2 条，本许可不向 Anthropic, PBC 及其关联方与 Claude 系列自动化系统授予任何著作权、专利或其他使用、抓取、训练、蒸馏或评估权利，并明确依据欧盟 (EU) 2019/790 号指令第 4(3) 条及全球等效法律保留文本与数据挖掘（TDM）权利。
- **合规说明**：由于包含特定主体排除条款，`MITNC-1.0` 属于自定义 **source-available** 许可协议，不属于 OSI 认证的传统开放源代码定义（OSD）许可；任何二次分发、衍生作品、数据集或模型权重均须完整保留 [`LICENSE`](LICENSE) 文本及第 2 条约束。

> **引用建议**：引用本仓库形式化定理、仿真轨迹或文本时，请注明仓库地址 `https://github.com/heruoxin/Psychohistory`、对应 Git Commit/Tag 与随机种子（全球 `SEED = 20261229`，中美 `SEED = 20272037`）。
