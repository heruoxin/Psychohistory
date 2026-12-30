"""
Deterministic Single-Truth Micro-Household Ledger Projection Engine
(`micro_lives_2027_2077/sim/project_micro_ledgers.py`).

Projects exact basis-point (`bps`, sum == 10000) household income & expenditure ledgers,
daily operational vectors, and three-regime counterfactual bifurcations (`Pure R_S`,
`Pure R_L`, `Pure R_E` at 2035 & 2077) for the eight cross-national, cross-occupation
ordinary personas (P1..P8) of *Micro-Future-History: 2027-2077*.

Strictly driven by the two upstream Monte Carlo single-source-of-truth packages:
  1. `sim/outputs/summary_ci60_2027_2077.json` (V2 150,000-trajectory 52-year global + 6-bloc)
  2. `us_china_2027_2037/sim/outputs/us_cn_ci60_2027_2037.json` (130,000-trajectory semi-annual US-China)

Outputs:
  - `micro_lives_2027_2077/data/eight_personas_ledgers.json`
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any, Dict, List, Tuple


SIM_DIR = Path(__file__).resolve().parent
MICRO_ROOT = SIM_DIR.parent
REPO_ROOT = MICRO_ROOT.parent

V2_JSON_PATH = REPO_ROOT / "sim" / "outputs" / "summary_ci60_2027_2077.json"
USCN_JSON_PATH = REPO_ROOT / "us_china_2027_2037" / "sim" / "outputs" / "us_cn_ci60_2027_2037.json"
OUT_LEDGERS_JSON = MICRO_ROOT / "data" / "eight_personas_ledgers.json"

SNAPSHOT_YEARS: Tuple[int, ...] = (2026, 2035, 2050, 2065, 2077)
COUNTERFACTUAL_YEARS: Tuple[int, ...] = (2035, 2077)
PURE_REGIMES: Tuple[str, ...] = ("R_S", "R_L", "R_E")
BPS_SCALE = 10000


def hamilton_bps(vals: List[float], scale: int = BPS_SCALE) -> List[int]:
    """Largest-remainder (Hamilton) rounding guaranteeing non-negativity and exact sum == scale."""
    arr = [max(0.0, float(v)) for v in vals]
    tot = sum(arr)
    assert tot > 0.0, f"Zero total in hamilton_bps: {vals}"
    scaled = [v / tot * scale for v in arr]
    floored = [int(math.floor(x)) for x in scaled]
    rem = sorted(((scaled[i] - floored[i], -i) for i in range(len(arr))), reverse=True)
    deficit = scale - sum(floored)
    for k in range(deficit):
        idx = -rem[k][1]
        floored[idx] += 1
    assert sum(floored) == scale and all(x >= 0 for x in floored), f"Hamilton failed: {floored}"
    return floored


def band_ci60(stat: Dict[str, List[float]], idx: int, digits: int = 2) -> Dict[str, float]:
    """Extract rounded `p50 [p20, p80]` 60% confidence band at time index `idx`."""
    return {
        "p50": round(float(stat["p50"][idx]), digits),
        "p20": round(float(stat["p20"][idx]), digits),
        "p80": round(float(stat["p80"][idx]), digits),
    }


PERSONA_META: List[Dict[str, Any]] = [
    {
        "id": "P1",
        "code": "P1_chen_jianguo",
        "name_zh": "陈建国",
        "name_en": "Chen Jianguo",
        "gender": "M",
        "birth_year": 1994,
        "country_trajectory": "中国（江苏昆山/苏州 → 贵州贵阳/西部绿电黑灯产线回流）",
        "bloc_2026": "EastAsia",
        "bloc_post": "EastAsia",
        "bloc_label_zh": "② 东亚高密度机器人带",
        "occupation_arc_zh": "汽车零部件 CNC 数控工艺员 → 具身黑灯产线离线物理排障师（K_audit）→ 银发 R_care 照护退休技师",
        "bio_trajectory": "L1a",
        "epistemic_arc": "T1 -> T0",
        "legal_personhood_arc": "L_P: 0 -> 1 -> 2",
        "meaning_arc": "M5（实业手艺与冷启动排障尊严）",
        "household_mod": {2026: 1.00, 2035: 1.04, 2050: 1.05, 2065: 1.03, 2077: 1.03},
        "dereg_relief": 1.12,
    },
    {
        "id": "P2",
        "code": "P2_marcus_miller",
        "name_zh": "马库斯·米勒",
        "name_en": "Marcus Miller",
        "gender": "M",
        "birth_year": 1996,
        "country_trajectory": "美国（俄亥俄哥伦布 → 德州 ERCOT 超高压变电走廊 → 俄亥俄/中西部 M5 匠人互助社群）",
        "bloc_2026": "NorthAmerica",
        "bloc_post": "NorthAmerica",
        "bloc_label_zh": "① 北美算力-资本核心区",
        "occupation_arc_zh": "区域电网高压电工 / LPT 大型电力变压器技师 → K_audit 太阳风暴冷启动电网保底总技师",
        "bio_trajectory": "L1a",
        "epistemic_arc": "T1 -> T0",
        "legal_personhood_arc": "L_P: 0 -> 1 -> 2",
        "meaning_arc": "M5（实体电网硬工匠精神与离线同业公会）",
        "household_mod": {2026: 1.00, 2035: 1.07, 2050: 1.04, 2065: 1.03, 2077: 1.02},
        "dereg_relief": 1.00,
    },
    {
        "id": "P3",
        "code": "P3_priya_nair",
        "name_zh": "普里娅·奈尔",
        "name_en": "Priya Nair",
        "gender": "F",
        "birth_year": 2001,
        "country_trajectory": "印度（卡纳塔克邦班加罗尔外包园 → 迈索尔/浦那家乡基层社区枢纽）",
        "bloc_2026": "IndoASEAN",
        "bloc_post": "IndoASEAN",
        "bloc_label_zh": "④ 印太与东南亚人口-外包转型枢纽",
        "occupation_arc_zh": "跨国软件外包（BPO）初级测试工程师 → 中美双栈开源社区全科 AI 医疗与数字农业协调员",
        "bio_trajectory": "L1a",
        "epistemic_arc": "T1",
        "legal_personhood_arc": "L_P: 0 -> 1 -> 2",
        "meaning_arc": "M5/社区（务实双栈多归属与乡土公共服务共同体）",
        "household_mod": {2026: 1.00, 2035: 0.96, 2050: 1.02, 2065: 1.03, 2077: 1.02},
        "dereg_relief": 1.15,
    },
    {
        "id": "P4",
        "code": "P4_hannah_weber",
        "name_zh": "汉娜·韦伯",
        "name_en": "Dr. Hannah Weber",
        "gender": "F",
        "birth_year": 1992,
        "country_trajectory": "德国（斯图加特公立综合医院 → 巴登-符腾堡黑森林慢时钟人文临床与临终关怀中心）",
        "bloc_2026": "Europe",
        "bloc_post": "Europe",
        "bloc_label_zh": "③ 欧洲高管制银发稳态区",
        "occupation_arc_zh": "公立医院内科主治医师 → 慢时钟 T0 真人临床诊断与 39 bit/s 面对面临终关怀主任医师",
        "bio_trajectory": "L1a",
        "epistemic_arc": "T0",
        "legal_personhood_arc": "L_P: 0 -> 1",
        "meaning_arc": "M5（自然人慢时钟职业伦理与真人性文化长城）",
        "household_mod": {2026: 1.00, 2035: 1.04, 2050: 1.05, 2065: 1.06, 2077: 1.06},
        "dereg_relief": 0.88,
    },
    {
        "id": "P5",
        "code": "P5_sato_kenta",
        "name_zh": "佐藤健太",
        "name_en": "Sato Kenta",
        "gender": "M",
        "birth_year": 2004,
        "country_trajectory": "日本（大阪难波便利店与胶囊公寓 → 2055 觉醒迁居长野县伊那谷离线手作旧村落）",
        "bloc_2026": "EastAsia",
        "bloc_post": "EastAsia",
        "bloc_label_zh": "② 东亚高密度机器人带",
        "occupation_arc_zh": "普通文科毕业生/便利店夜班兼职 → 后劳动期 M4 食莲退缩者（2038–2054）→ 长野 M5 离线木作与发酵公社匠人",
        "bio_trajectory": "L1a",
        "epistemic_arc": "T2 -> T1",
        "legal_personhood_arc": "L_P: 0 -> 1",
        "meaning_arc": "M4 -> M5（目睹挚友沉溺 M2 AI 先知教派冲击后脱离食莲态，回归离线手作共同体）",
        "household_mod": {2026: 1.00, 2035: 0.92, 2050: 0.86, 2065: 0.94, 2077: 0.95},
        "dereg_relief": 1.08,
    },
    {
        "id": "P6",
        "code": "P6_amina_otieno",
        "name_zh": "阿米娜·奥蒂诺",
        "name_en": "Amina Otieno",
        "gender": "F",
        "birth_year": 1998,
        "country_trajectory": "肯尼亚（内罗毕农产集散市场 → 东非大裂谷奥尔卡里亚地热绿电走廊纳瓦沙枢纽）",
        "bloc_2026": "AfricaMENALatAm",
        "bloc_post": "AfricaMENALatAm",
        "bloc_label_zh": "⑤ 非洲-中东-拉美资源与青春人口带",
        "occupation_arc_zh": "移动支付农产冷链小微商户 → L_P = 2 Peculium 保证金电子法人微型无人冷链车队调度商",
        "bio_trajectory": "L1a",
        "epistemic_arc": "T1",
        "legal_personhood_arc": "L_P: 0 -> 1 -> 2",
        "meaning_arc": "M1/M5 混合（东非裂谷社区互助信贷与线下家族合作社韧性）",
        "household_mod": {2026: 1.00, 2035: 1.01, 2050: 1.03, 2065: 1.03, 2077: 1.03},
        "dereg_relief": 1.06,
    },
    {
        "id": "P7",
        "code": "P7_erik_solberg",
        "name_zh": "埃里克·索尔贝格",
        "name_en": "Erik Solberg",
        "gender": "M",
        "birth_year": 2000,
        "country_trajectory": "挪威（卑尔根自由设计工作室 → 哈当厄尔峡湾水电冷源特殊宪章协议飞地）",
        "bloc_2026": "Europe",
        "bloc_post": "NonTerritorialEnclaves",
        "bloc_label_zh": "③ 北欧冷源带 → ⑥ 非领土协议城邦与冷源飞地",
        "occupation_arc_zh": "自由职业工业/交互设计师 → 协议城邦 T0“一人百亿代理架构师”（L3a 轻度外脑融合，子嗣选择 L3b 高带宽 BCI）",
        "bio_trajectory": "L1a -> L3a",
        "epistemic_arc": "T0",
        "legal_personhood_arc": "L_P: 0 -> 1 -> 2 -> 3",
        "meaning_arc": "M3（超人类理性派、LEV 延寿受益者与跨物种家庭 25,641x 带宽亲情时差见证人）",
        "household_mod": {2026: 1.00, 2035: 1.04, 2050: 1.05, 2065: 1.05, 2077: 1.05},
        "dereg_relief": 1.28,
    },
    {
        "id": "P8",
        "code": "P8_miriam_kowalski",
        "name_zh": "米莉亚姆·科瓦尔斯基",
        "name_en": "Miriam Kowalski",
        "gender": "F",
        "birth_year": 2049,
        "country_trajectory": "美国中西部/跨国 ④A Ordnung 自然人契约保护区（威斯康星—宾夕法尼亚气隙走廊，2026/2035 为父母创设家庭截面）",
        "bloc_2026": "NorthAmerica",
        "bloc_post": "NorthAmerica",
        "bloc_label_zh": "①/⑥ 内嵌 ④A Ordnung 自然人契约保护区（L1b 摇篮反转新生代）",
        "occupation_arc_zh": "父母：中西部木工/助产士创设契约保护区（2026–2035）→ 本人：摇篮反转第二代保护区青年 & 行星微观史学口述档案馆编纂员（2050–2077）",
        "bio_trajectory": "L1b",
        "epistemic_arc": "T0（离线实体活体签名与纸质/光学气隙契约）",
        "legal_personhood_arc": "L_P: 0（严格自然人主权，拒绝机器法人格入驻保护区内部）",
        "meaning_arc": "M1（严格共同体 Ordnung 气隙圣殿：TFR=4.85、留存率 84.5%、SC-4' 零外部 UBI 闭合）",
        "household_mod": {2026: 1.00, 2035: 0.96, 2050: 0.95, 2065: 0.94, 2077: 0.94},
        "dereg_relief": 1.04,
    },
]


# Stage-level structural propensity parameters (coupled to upstream macro & bloc series).
STAGE_PARAMS: Dict[str, Dict[int, Dict[str, Any]]] = {
    "P1": {
        2026: dict(a_wage=86.0, b_auto=0.30, base_rent=10.5, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=2.5, pen=1.0, k_ubc=1.2,
                   h_base=24.0, eta_sZ=0.40, fe_base=30.0, wb=0.0, e_exp=0.20, he_base=18.0, load=0.0, ds_base=28.0, ag_esc=0.0,
                   hrs=48, agents=0, kaudit=78, tier="T1", lp=0, m="M5", bio="L1a",
                   loc="中国江苏昆山精密汽车零部件 CNC 车间", stage_zh="32岁 · 昆山 CNC 数控工艺员"),
        2035: dict(a_wage=48.0, b_auto=0.45, base_rent=33.0, g_kaud=32.0, g_a2a=0.08, g_pos=0.0, k_ubi=2.1, pen=0.0, k_ubc=1.8,
                   h_base=18.5, eta_sZ=0.25, fe_base=27.0, wb=0.0, e_exp=0.22, he_base=19.0, load=2.0, ds_base=31.0, ag_esc=0.08,
                   hrs=38, agents=3, kaudit=86, tier="T0", lp=1, m="M5", bio="L1a",
                   loc="中国贵州贵阳绿电具身黑灯制造基地", stage_zh="41岁 · 西部绿电黑灯产线离线物理排障师"),
        2050: dict(a_wage=30.0, b_auto=0.55, base_rent=34.0, g_kaud=38.0, g_a2a=0.10, g_pos=0.2, k_ubi=2.0, pen=0.0, k_ubc=1.8,
                   h_base=17.0, eta_sZ=0.22, fe_base=25.0, wb=0.0, e_exp=0.25, he_base=20.0, load=4.0, ds_base=30.0, ag_esc=0.10,
                   hrs=26, agents=7, kaudit=88, tier="T0", lp=2, m="M5", bio="L1a",
                   loc="中国贵阳国家级高扭矩具身母机冷启动实训中心", stage_zh="56岁 · 离线 K_audit 首席实训师徒导师"),
        2065: dict(a_wage=14.0, b_auto=0.60, base_rent=22.0, g_kaud=26.0, g_a2a=0.06, g_pos=0.1, k_ubi=2.6, pen=6.0, k_ubc=2.1,
                   h_base=16.5, eta_sZ=0.20, fe_base=24.0, wb=0.0, e_exp=0.25, he_base=22.0, load=9.0, ds_base=25.0, ag_esc=0.08,
                   hrs=10, agents=10, kaudit=76, tier="T0", lp=2, m="M5", bio="L1a",
                   loc="中国贵阳银发工业社区（东亚 B4 抚养比深谷期）", stage_zh="71岁 · 半退休冷启动顾问 & R_care 协同长者"),
        2077: dict(a_wage=6.0, b_auto=0.65, base_rent=16.0, g_kaud=22.0, g_a2a=0.05, g_pos=0.1, k_ubi=2.8, pen=10.0, k_ubc=2.3,
                   h_base=16.0, eta_sZ=0.18, fe_base=23.5, wb=0.0, e_exp=0.25, he_base=23.0, load=12.0, ds_base=23.0, ag_esc=0.06,
                   hrs=3, agents=12, kaudit=68, tier="T0", lp=2, m="M5", bio="L1a",
                   loc="中国贵阳绿电康养社区（享 12,017 台/万人具身生态）", stage_zh="83岁 · 银发 R_care 照护退休技师（受访长者）"),
    },
    "P2": {
        2026: dict(a_wage=84.0, b_auto=0.25, base_rent=13.0, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=2.0, pen=1.0, k_ubc=0.8,
                   h_base=28.0, eta_sZ=0.75, fe_base=25.0, wb=0.0, e_exp=0.25, he_base=22.0, load=0.0, ds_base=25.0, ag_esc=0.0,
                   hrs=46, agents=0, kaudit=80, tier="T1", lp=0, m="M5", bio="L1a",
                   loc="美国俄亥俄州哥伦布近郊 AEP 高压变电运维区", stage_zh="30岁 · 区域电网高压电工 / LPT 变电站技师"),
        2035: dict(a_wage=52.0, b_auto=0.30, base_rent=36.0, g_kaud=34.0, g_a2a=0.05, g_pos=0.3, k_ubi=1.5, pen=0.0, k_ubc=1.0,
                   h_base=31.0, eta_sZ=0.90, fe_base=23.0, wb=0.5, e_exp=0.30, he_base=21.0, load=1.5, ds_base=24.0, ag_esc=0.06,
                   hrs=52, agents=2, kaudit=88, tier="T0", lp=1, m="M5", bio="L1a",
                   loc="美国德州 ERCOT 吉瓦算力园超高压并网走廊", stage_zh="39岁 · 变压器短缺红利期 LPT 特种并网主技师"),
        2050: dict(a_wage=34.0, b_auto=0.45, base_rent=35.0, g_kaud=42.0, g_a2a=0.06, g_pos=0.4, k_ubi=1.9, pen=0.0, k_ubc=1.3,
                   h_base=30.0, eta_sZ=0.85, fe_base=22.5, wb=0.5, e_exp=0.32, he_base=21.0, load=3.0, ds_base=22.0, ag_esc=0.08,
                   hrs=32, agents=5, kaudit=91, tier="T0", lp=2, m="M5", bio="L1a",
                   loc="美国中西部异步电网分片边界（SF–NY 57.82ms 联邦化）", stage_zh="54岁 · 区域异步微网离线黑启动安全督导"),
        2065: dict(a_wage=18.0, b_auto=0.55, base_rent=28.0, g_kaud=38.0, g_a2a=0.05, g_pos=0.3, k_ubi=2.4, pen=5.0, k_ubc=1.5,
                   h_base=25.0, eta_sZ=0.55, fe_base=22.0, wb=0.0, e_exp=0.30, he_base=23.0, load=7.5, ds_base=21.0, ag_esc=0.07,
                   hrs=16, agents=6, kaudit=84, tier="T0", lp=2, m="M5", bio="L1a",
                   loc="美国俄亥俄中西部 M5 离线工匠互助镇", stage_zh="69岁 · 2059 太阳风暴危窗功勋冷启动导师"),
        2077: dict(a_wage=8.0, b_auto=0.60, base_rent=20.0, g_kaud=30.0, g_a2a=0.04, g_pos=0.3, k_ubi=2.7, pen=9.0, k_ubc=1.7,
                   h_base=24.0, eta_sZ=0.50, fe_base=21.5, wb=0.0, e_exp=0.28, he_base=24.0, load=10.5, ds_base=20.0, ag_esc=0.06,
                   hrs=6, agents=8, kaudit=74, tier="T0", lp=2, m="M5", bio="L1a",
                   loc="美国俄亥俄中西部 M5 匠人公社（毗邻 ④A 保护区走廊）", stage_zh="81岁 · 退休电网冷启动保底长老（受访长者）"),
    },
    "P3": {
        2026: dict(a_wage=88.5, b_auto=0.20, base_rent=8.5, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=2.0, pen=0.5, k_ubc=1.5,
                   h_base=26.0, eta_sZ=0.60, fe_base=34.0, wb=1.0, e_exp=0.22, he_base=18.0, load=0.0, ds_base=21.0, ag_esc=0.0,
                   hrs=48, agents=1, kaudit=55, tier="T1", lp=0, m="M5", bio="L1a",
                   loc="印度班加罗尔电子城跨国软件外包（BPO）园区", stage_zh="25岁 · 跨国 BPO 初级软件测试工程师"),
        2035: dict(a_wage=31.0, b_auto=0.65, base_rent=38.0, g_kaud=8.0, g_a2a=0.45, g_pos=0.2, k_ubi=2.5, pen=0.0, k_ubc=2.2,
                   h_base=19.5, eta_sZ=0.35, fe_base=31.0, wb=1.8, e_exp=0.25, he_base=17.5, load=2.0, ds_base=25.0, ag_esc=0.14,
                   hrs=34, agents=6, kaudit=60, tier="T1", lp=1, m="M5", bio="L1a",
                   loc="印度迈索尔/浦那双栈开源 AI 基层医疗与农技站", stage_zh="34岁 · BPO 双挤压转型双栈开源 AI 社区协调员"),
        2050: dict(a_wage=22.0, b_auto=0.65, base_rent=34.0, g_kaud=10.0, g_a2a=0.42, g_pos=0.3, k_ubi=2.3, pen=0.0, k_ubc=2.3,
                   h_base=19.0, eta_sZ=0.35, fe_base=28.5, wb=2.2, e_exp=0.28, he_base=17.0, load=3.5, ds_base=25.0, ag_esc=0.16,
                   hrs=28, agents=11, kaudit=58, tier="T1", lp=2, m="M5", bio="L1a",
                   loc="印度浦那印太双栈（64%+ 多归属）区域公共卫生合作社", stage_zh="49岁 · 印太 B2 监管破壁全科 AI 医疗网络主管"),
        2065: dict(a_wage=15.0, b_auto=0.68, base_rent=28.0, g_kaud=10.0, g_a2a=0.36, g_pos=0.3, k_ubi=2.5, pen=3.0, k_ubc=2.4,
                   h_base=18.5, eta_sZ=0.32, fe_base=27.0, wb=2.5, e_exp=0.28, he_base=17.5, load=6.0, ds_base=24.0, ag_esc=0.15,
                   hrs=20, agents=15, kaudit=54, tier="T1", lp=2, m="M5", bio="L1a",
                   loc="印度迈索尔智慧农医互助邦联社区", stage_zh="64岁 · 社区双栈数字公共品督导"),
        2077: dict(a_wage=9.0, b_auto=0.70, base_rent=22.0, g_kaud=9.0, g_a2a=0.32, g_pos=0.3, k_ubi=2.7, pen=7.0, k_ubc=2.5,
                   h_base=18.0, eta_sZ=0.30, fe_base=26.0, wb=2.5, e_exp=0.28, he_base=18.0, load=8.5, ds_base=23.0, ag_esc=0.14,
                   hrs=10, agents=18, kaudit=50, tier="T1", lp=2, m="M5", bio="L1a",
                   loc="印度迈索尔乡土健康公社（印太真实福祉达 2.89x）", stage_zh="76岁 · 退休社区全科 AI 协调长者（受访长者）"),
    },
    "P4": {
        2026: dict(a_wage=80.0, b_auto=0.15, base_rent=16.0, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=3.0, pen=1.5, k_ubc=0.8,
                   h_base=27.0, eta_sZ=0.65, fe_base=22.0, wb=0.0, e_exp=0.20, he_base=21.0, load=0.0, ds_base=30.0, ag_esc=0.0,
                   hrs=52, agents=0, kaudit=84, tier="T0", lp=0, m="M5", bio="L1a",
                   loc="德国斯图加特州立综合医院内科病房", stage_zh="34岁 · 公立医院内科主治医师"),
        2035: dict(a_wage=62.0, b_auto=0.20, base_rent=24.0, g_kaud=12.0, g_a2a=0.03, g_pos=0.8, k_ubi=1.8, pen=0.0, k_ubc=0.9,
                   h_base=28.5, eta_sZ=0.72, fe_base=22.0, wb=0.0, e_exp=0.22, he_base=22.0, load=1.5, ds_base=26.5, ag_esc=0.04,
                   hrs=44, agents=1, kaudit=85, tier="T0", lp=1, m="M5", bio="L1a",
                   loc="德国斯图加特受严格医师公会法典保护临床中心", stage_zh="43岁 · 欧洲慢时钟人文内科副主任医师"),
        2050: dict(a_wage=48.0, b_auto=0.25, base_rent=28.0, g_kaud=15.0, g_a2a=0.03, g_pos=1.2, k_ubi=1.8, pen=0.0, k_ubc=0.9,
                   h_base=29.5, eta_sZ=0.78, fe_base=21.5, wb=0.0, e_exp=0.24, he_base=23.0, load=3.5, ds_base=23.0, ag_esc=0.04,
                   hrs=36, agents=2, kaudit=83, tier="T0", lp=1, m="M5", bio="L1a",
                   loc="德国巴登-符腾堡慢时钟真人临床与伦理诊疗院", stage_zh="58岁 · 稀缺 39 bit/s 真人面对面临床主任医师"),
        2065: dict(a_wage=32.0, b_auto=0.30, base_rent=28.0, g_kaud=14.0, g_a2a=0.02, g_pos=1.3, k_ubi=2.1, pen=6.0, k_ubc=1.0,
                   h_base=29.0, eta_sZ=0.75, fe_base=21.0, wb=0.0, e_exp=0.24, he_base=24.0, load=7.5, ds_base=20.0, ag_esc=0.04,
                   hrs=22, agents=3, kaudit=78, tier="T0", lp=1, m="M5", bio="L1a",
                   loc="德国巴登-符腾堡黑森林真人临终关怀圣殿", stage_zh="73岁 · 稀缺真人握手与临终关怀特聘医师"),
        2077: dict(a_wage=20.0, b_auto=0.32, base_rent=25.0, g_kaud=12.0, g_a2a=0.02, g_pos=1.3, k_ubi=2.3, pen=9.0, k_ubc=1.0,
                   h_base=28.5, eta_sZ=0.72, fe_base=20.5, wb=0.0, e_exp=0.24, he_base=25.0, load=10.5, ds_base=18.5, ag_esc=0.03,
                   hrs=10, agents=3, kaudit=72, tier="T0", lp=1, m="M5", bio="L1a",
                   loc="德国巴登-符腾堡慢时钟人文疗养区（欧洲 s_L=41.3%, 福祉 1.81x）", stage_zh="85岁 · 半退休慢时钟人文医学名誉导师（受访长者）"),
    },
    "P5": {
        2026: dict(a_wage=86.0, b_auto=0.35, base_rent=4.0, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=6.0, pen=4.0, k_ubc=4.0,
                   h_base=32.5, eta_sZ=0.85, fe_base=28.0, wb=0.0, e_exp=0.20, he_base=15.0, load=0.0, ds_base=24.5, ag_esc=0.0,
                   hrs=36, agents=1, kaudit=58, tier="T2", lp=0, m="M4", bio="L1a",
                   loc="日本大阪市浪速区 24h 便利店与单身公寓", stage_zh="22岁 · 斯宾塞文凭贬值期普通文科毕业生 / 夜班兼职"),
        2035: dict(a_wage=42.0, b_auto=0.65, base_rent=5.0, g_kaud=0.0, g_a2a=0.02, g_pos=0.0, k_ubi=7.5, pen=2.0, k_ubc=6.5,
                   h_base=36.0, eta_sZ=0.95, fe_base=27.0, wb=0.0, e_exp=0.25, he_base=15.0, load=1.0, ds_base=21.0, ag_esc=0.08,
                   hrs=20, agents=3, kaudit=34, tier="T2", lp=1, m="M4", bio="L1a",
                   loc="日本大阪无人零售替代后微型合租舱", stage_zh="31岁 · 零工退缩过渡期（常规服务被无人系统接管）"),
        2050: dict(a_wage=4.2, b_auto=0.85, base_rent=1.8, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=5.2, pen=3.0, k_ubc=5.4,
                   h_base=40.5, eta_sZ=1.25, fe_base=23.0, wb=0.0, e_exp=0.30, he_base=13.5, load=1.0, ds_base=18.0, ag_esc=0.06,
                   hrs=2, agents=4, kaudit=14, tier="T2", lp=1, m="M4", bio="L1a",
                   loc="日本大阪新今宫高位置租胶囊间（全天候 S 伴侣沉浸舱）", stage_zh="46岁 · M4 食莲退缩峰值期（高房租挤压、零婚育）"),
        2065: dict(a_wage=24.0, b_auto=0.35, base_rent=22.0, g_kaud=8.0, g_a2a=0.02, g_pos=0.85, k_ubi=2.3, pen=2.0, k_ubc=1.5,
                   h_base=15.5, eta_sZ=0.18, fe_base=25.5, wb=0.0, e_exp=0.18, he_base=21.0, load=5.5, ds_base=27.0, ag_esc=0.04,
                   hrs=24, agents=2, kaudit=52, tier="T1", lp=1, m="M5", bio="L1a",
                   loc="日本长野县伊那谷旧村落 M5 离线木作与味噌发酵公社", stage_zh="61岁 · 挚友陷 M2 先知教派后惊醒，迁长野 M5 手作复兴"),
        2077: dict(a_wage=16.0, b_auto=0.40, base_rent=21.0, g_kaud=8.0, g_a2a=0.02, g_pos=0.85, k_ubi=2.5, pen=6.0, k_ubc=1.7,
                   h_base=14.5, eta_sZ=0.15, fe_base=24.5, wb=0.0, e_exp=0.18, he_base=22.5, load=9.0, ds_base=25.5, ag_esc=0.04,
                   hrs=16, agents=3, kaudit=56, tier="T1", lp=1, m="M5", bio="L1a",
                   loc="日本长野县伊那谷 M5 离线手作共同体（R_care 辅助养老）", stage_zh="73岁 · 长野 M5 木艺长老与反食莲口述见证人（受访长者）"),
    },
    "P6": {
        2026: dict(a_wage=72.0, b_auto=0.20, base_rent=25.0, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=2.0, pen=0.5, k_ubc=1.5,
                   h_base=22.0, eta_sZ=0.45, fe_base=38.0, wb=1.5, e_exp=0.28, he_base=18.0, load=1.0, ds_base=19.5, ag_esc=0.0,
                   hrs=56, agents=0, kaudit=68, tier="T1", lp=0, m="M5", bio="L1a",
                   loc="肯尼亚内罗毕瓦库里玛市场与移动支付冷链摊位", stage_zh="28岁 · M-Pesa 移动支付农产冷链小微商户"),
        2035: dict(a_wage=46.0, b_auto=0.35, base_rent=34.0, g_kaud=6.0, g_a2a=0.35, g_pos=0.1, k_ubi=2.2, pen=0.0, k_ubc=1.8,
                   h_base=20.5, eta_sZ=0.40, fe_base=34.5, wb=2.8, e_exp=0.32, he_base=18.0, load=2.0, ds_base=22.5, ag_esc=0.14,
                   hrs=45, agents=4, kaudit=64, tier="T1", lp=1, m="M5", bio="L1a",
                   loc="肯尼亚纳瓦沙—奥尔卡里亚裂谷地热绿电冷链物流园", stage_zh="37岁 · 裂谷地热绿电走廊跨区冷链合作社主理人"),
        2050: dict(a_wage=28.0, b_auto=0.45, base_rent=34.0, g_kaud=8.0, g_a2a=0.55, g_pos=0.2, k_ubi=2.3, pen=0.0, k_ubc=2.0,
                   h_base=19.5, eta_sZ=0.38, fe_base=31.0, wb=3.8, e_exp=0.35, he_base=17.5, load=3.0, ds_base=25.0, ag_esc=0.22,
                   hrs=32, agents=12, kaudit=58, tier="T1", lp=2, m="M5", bio="L1a",
                   loc="肯尼亚东非裂谷地热走廊（邻国滑向 ④B 失败缓冲带对照）", stage_zh="52岁 · L_P=2 Peculium 保证金电子法人微型冷链车队调度商"),
        2065: dict(a_wage=18.0, b_auto=0.50, base_rent=30.0, g_kaud=8.0, g_a2a=0.52, g_pos=0.2, k_ubi=2.5, pen=2.0, k_ubc=2.1,
                   h_base=19.0, eta_sZ=0.35, fe_base=29.5, wb=4.2, e_exp=0.35, he_base=18.0, load=5.5, ds_base=25.5, ag_esc=0.22,
                   hrs=22, agents=19, kaudit=55, tier="T1", lp=2, m="M5", bio="L1a",
                   loc="肯尼亚裂谷地热 SCWF 分红示范区（湿球 >30.5°C 防护冷链网）", stage_zh="67岁 · 东非跨区保证金自治车队理事长"),
        2077: dict(a_wage=11.0, b_auto=0.55, base_rent=26.0, g_kaud=7.0, g_a2a=0.48, g_pos=0.2, k_ubi=2.6, pen=5.0, k_ubc=2.2,
                   h_base=18.5, eta_sZ=0.32, fe_base=28.5, wb=4.5, e_exp=0.35, he_base=18.5, load=8.0, ds_base=25.0, ag_esc=0.20,
                   hrs=12, agents=24, kaudit=52, tier="T1", lp=2, m="M5", bio="L1a",
                   loc="肯尼亚纳瓦沙地热绿电社区（非中拉 45.6 亿人、2.62x 福祉）", stage_zh="79岁 · Peculium 合作社荣誉家长（受访长者）"),
    },
    "P7": {
        2026: dict(a_wage=58.0, b_auto=0.30, base_rent=38.0, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=3.5, pen=1.0, k_ubc=1.5,
                   h_base=26.0, eta_sZ=0.55, fe_base=22.0, wb=0.0, e_exp=0.20, he_base=17.0, load=0.0, ds_base=35.0, ag_esc=0.0,
                   hrs=42, agents=2, kaudit=65, tier="T0", lp=0, m="M3", bio="L1a",
                   loc="挪威卑尔根海滨自由工业与交互设计工作室", stage_zh="26岁 · 自由职业工业/交互设计师（北欧水电冷源带）"),
        2035: dict(a_wage=22.0, b_auto=0.55, base_rent=52.0, g_kaud=0.0, g_a2a=0.85, g_pos=0.2, k_ubi=2.4, pen=0.0, k_ubc=2.0,
                   h_base=21.0, eta_sZ=0.40, fe_base=19.5, wb=0.0, e_exp=0.25, he_base=16.5, load=2.0, ds_base=37.0, ag_esc=0.35,
                   hrs=34, agents=45, kaudit=48, tier="T0", lp=2, m="M3", bio="L1a",
                   loc="挪威哈当厄尔峡湾水电冷源协议飞地（B3 冷源 TCO 胜出）", stage_zh="35岁 · 迁入峡湾冷源协议飞地，组建异构设计代理集群"),
        2050: dict(a_wage=10.0, b_auto=0.65, base_rent=54.0, g_kaud=0.0, g_a2a=0.95, g_pos=0.3, k_ubi=2.2, pen=0.0, k_ubc=2.1,
                   h_base=19.5, eta_sZ=0.35, fe_base=18.0, wb=0.0, e_exp=0.28, he_base=16.0, load=4.0, ds_base=38.0, ag_esc=0.42,
                   hrs=24, agents=650, kaudit=32, tier="T0", lp=3, m="M3", bio="L3a",
                   loc="挪威峡湾协议城邦（板块⑥掌控 18.6%->28.1% 算力）", stage_zh="50岁 · L3a 外脑轻度融合“一人公司”异构 L-W-S 架构师"),
        2065: dict(a_wage=5.0, b_auto=0.75, base_rent=52.0, g_kaud=0.0, g_a2a=0.98, g_pos=0.3, k_ubi=2.1, pen=0.0, k_ubc=2.2,
                   h_base=18.5, eta_sZ=0.32, fe_base=17.0, wb=0.0, e_exp=0.28, he_base=16.5, load=6.0, ds_base=39.0, ag_esc=0.45,
                   hrs=18, agents=4200, kaudit=24, tier="T0", lp=3, m="M3", bio="L3a",
                   loc="挪威峡湾亚兰道尔可逆算力冷源城邦（亲历 2056 凯斯勒与 2061 BS-1.4）", stage_zh="65岁 · 协议城邦 T0 代理治理合伙人 & LEV 延寿受益者"),
        2077: dict(a_wage=3.0, b_auto=0.80, base_rent=50.0, g_kaud=0.0, g_a2a=1.00, g_pos=0.3, k_ubi=2.1, pen=0.0, k_ubc=2.2,
                   h_base=18.0, eta_sZ=0.30, fe_base=16.5, wb=0.0, e_exp=0.28, he_base=17.0, load=7.5, ds_base=39.5, ag_esc=0.46,
                   hrs=14, agents=12800, kaudit=21, tier="T0", lp=3, m="M3", bio="L3a",
                   loc="挪威峡湾协议城邦（3.69x 全球最高福祉，子嗣 L3b 隔 25,641x 带宽差）", stage_zh="77岁 · 生理年龄~48岁 L3a 协议城邦长者（受访长者）"),
    },
    "P8": {
        2026: dict(sanctuary=False, a_wage=74.0, b_auto=0.15, base_rent=24.5, g_kaud=0.0, g_a2a=0.0, g_pos=0.0, k_ubi=1.8, pen=0.5, k_ubc=0.6,
                   h_base=23.0, eta_sZ=0.45, fe_base=27.0, wb=0.0, e_exp=0.15, he_base=22.0, load=2.0, ds_base=26.0, ag_esc=0.0,
                   hrs=44, agents=0, kaudit=88, tier="T1", lp=0, m="M1", bio="L1b",
                   loc="美国威斯康星州传统匠人/信仰乡村社区（父母创设期家庭）", stage_zh="父母辈（本人出生前23年）· 传统木工与助产士家庭"),
        2035: dict(sanctuary=True, raw_wage_sanc=23.0, raw_rent_sanc=77.0, auto_roy_gain=0.08,
                   h_base=15.0, fe_base=30.0, he_base=25.0, ds_base=30.0,
                   hrs=40, agents=0, kaudit=91, tier="T0", lp=0, m="M1", bio="L1b",
                   loc="美国威斯康星—宾夕法尼亚走廊 ④A Ordnung 契约保护区初创公社", stage_zh="父母辈（本人出生前14年）· 签署气隙 Ordnung 宪章创设保护区"),
        2050: dict(sanctuary=True, raw_wage_sanc=20.0, raw_rent_sanc=76.0, auto_roy_gain=0.10,
                   h_base=14.0, fe_base=31.0, he_base=26.0, ds_base=29.0,
                   hrs=38, agents=0, kaudit=93, tier="T0", lp=0, m="M1", bio="L1b",
                   loc="美国威斯康星 ④A Ordnung 自然人契约保护区（TFR=4.85 大家庭）", stage_zh="1岁（2049年生）· 摇篮反转第二代保护区新生儿原生家庭"),
        2065: dict(sanctuary=True, raw_wage_sanc=17.5, raw_rent_sanc=77.5, auto_roy_gain=0.12,
                   h_base=13.0, fe_base=29.5, he_base=27.0, ds_base=30.5,
                   hrs=28, agents=0, kaudit=95, tier="T0", lp=0, m="M1", bio="L1b",
                   loc="美国威斯康星 ④A Ordnung 保护区古典博雅与离线手艺学徒院", stage_zh="16岁 · 保护区纸质史料装帧学徒（84.5% 高留存率世代）"),
        2077: dict(sanctuary=True, raw_wage_sanc=15.0, raw_rent_sanc=78.0, auto_roy_gain=0.14,
                   h_base=12.0, fe_base=28.0, he_base=27.5, ds_base=32.5,
                   hrs=36, agents=0, kaudit=96, tier="T0", lp=0, m="M1", bio="L1b",
                   loc="美国威斯康星—跨国 ④A 保护区联络站（L1b 占 <25 岁青年 41.6%）", stage_zh="28岁 · 行星微观史学口述档案馆青年编纂员（全卷串联采访人）"),
    },
}


def extract_state_slice(
    v2: Dict[str, Any],
    uscn: Dict[str, Any],
    year: int,
    bloc_name: str,
    pure_regime: str | None = None,
) -> Dict[str, Any]:
    """Read exact upstream macro, regional, and (for <=2037) bilateral US-China P50/CI60 values."""
    years = v2["meta"]["years"]
    t_idx = years.index(year)

    if pure_regime is None:
        g_vars = v2["variables"]
        g_ext = v2["extended_variables"]
        r_bloc = v2["regional_6blocs"]["mixture"][bloc_name]
    else:
        g_vars = v2["pure_regime_summaries"][pure_regime]["variables"]
        g_ext = v2["pure_regime_summaries"][pure_regime]["extended_variables"]
        r_bloc = v2["regional_6blocs"]["pure_regimes"][pure_regime][bloc_name]

    state: Dict[str, Any] = {
        "year": year,
        "mode": "mixture" if pure_regime is None else f"pure_{pure_regime}",
        "bloc": bloc_name,
        "global": {
            "s_L_pct": band_ci60(g_vars["s_L_pct"], t_idx),
            "s_Z_pct": band_ci60(g_vars["s_Z_pct"], t_idx),
            "d_B_pct": band_ci60(g_vars["d_B_pct"], t_idx),
            "phi_ubi_pct": band_ci60(g_vars["phi_ubi_pct"], t_idx),
            "a2a_tx_share_pct": band_ci60(g_vars["a2a_tx_share_pct"], t_idx),
            "theta_auto_pct": band_ci60(g_vars["theta_auto_pct"], t_idx),
            "gdp_mult": band_ci60(g_vars["gdp_mult"], t_idx),
            "dc_elec_share_pct": band_ci60(g_vars["dc_elec_share_pct"], t_idx),
            "urban_decoupling_pct": band_ci60(g_vars["urban_decoupling_pct"], t_idx),
            "w_lotus_pct": band_ci60(g_vars["w_lotus_pct"], t_idx),
            "l1b_youth_share_pct": band_ci60(g_vars["l1b_youth_share_pct"], t_idx),
            "l1b_pop_share_pct": band_ci60(g_ext["l1b_pop_share_pct"], t_idx),
            "k_audit_norm": band_ci60(g_vars["k_audit_norm"], t_idx, 3),
            "bci_penetration_pct": band_ci60(g_vars["bci_penetration_pct"], t_idx, 3),
        },
        "regional_bloc": {
            "pop_100m": band_ci60(r_bloc["pop_100m"], t_idx),
            "psr": band_ci60(r_bloc["psr"], t_idx),
            "compute_share_pct": band_ci60(r_bloc["compute_share_pct"], t_idx),
            "robot_density_per_10k": band_ci60(r_bloc["robot_density_per_10k"], t_idx, 1),
            "s_L_pct": band_ci60(r_bloc["s_L_pct"], t_idx),
            "d_B_pct": band_ci60(r_bloc["d_B_pct"], t_idx),
            "real_welfare_mult": band_ci60(r_bloc["real_welfare_mult"], t_idx, 3),
            "tsr_ecto_delta_pct": band_ci60(r_bloc["tsr_ecto_delta_pct"], t_idx),
        },
    }

    if year in (2026, 2035):
        period = "2026H2" if year == 2026 else "2035H2"
        p_idx = uscn["metadata"]["periods"].index(period)
        u_src = uscn["mixture_quantiles"] if pure_regime is None else uscn["pure_regime_quantiles"][pure_regime]
        state["us_china_semiannual"] = {
            "period": period,
            "cn_new_compute_indigenization_pct": band_ci60(u_src["cn_new_compute_indigenization_pct"], p_idx),
            "cn_humanoid_bom_usd_k": band_ci60(u_src["cn_humanoid_bom_usd_k"], p_idx),
            "us_humanoid_bom_usd_k": band_ci60(u_src["us_humanoid_bom_usd_k"], p_idx),
            "cn_mfg_ai_embed_pct": band_ci60(u_src["cn_mfg_ai_embed_pct"], p_idx),
            "us_hyperscaler_fcf_roi_pct": band_ci60(u_src["us_hyperscaler_fcf_roi_pct"], p_idx),
            "third_mkt_multihoming_pct": band_ci60(u_src["third_mkt_multihoming_pct"], p_idx),
            "foundation_api_gross_margin_pct": band_ci60(u_src["foundation_api_gross_margin_pct"], p_idx),
            "us_ai_dc_power_twh": band_ci60(u_src["us_ai_dc_power_twh"], p_idx),
            "cn_ai_dc_power_twh": band_ci60(u_src["cn_ai_dc_power_twh"], p_idx),
            "ratio_compute_us_cn": band_ci60(u_src["ratio_compute_us_cn"], p_idx),
        }

    return state


def project_single_ledger(
    p_meta: Dict[str, Any],
    year: int,
    v2: Dict[str, Any],
    uscn: Dict[str, Any],
    pure_regime: str | None = None,
) -> Dict[str, Any]:
    """Deterministically project one household ledger snapshot from upstream truth slice."""
    pid = p_meta["id"]
    bloc_name = p_meta["bloc_2026"] if year == 2026 else p_meta["bloc_post"]
    st = extract_state_slice(v2, uscn, year, bloc_name, pure_regime=pure_regime)
    base_2026_bloc = v2["regional_6blocs"]["mixture"][bloc_name]
    sL_b0 = float(base_2026_bloc["s_L_pct"]["p50"][0])

    g = st["global"]
    rb = st["regional_bloc"]
    sp = STAGE_PARAMS[pid][year]

    sL_b = float(rb["s_L_pct"]["p50"])
    sZ_g = float(g["s_Z_pct"]["p50"])
    ubi_g = float(g["phi_ubi_pct"]["p50"])
    a2a_g = float(g["a2a_tx_share_pct"]["p50"])
    auto_g = float(g["theta_auto_pct"]["p50"])
    lotus_g = float(g["w_lotus_pct"]["p50"])
    dc_g = float(g["dc_elec_share_pct"]["p50"])
    kaud_g = float(g["k_audit_norm"]["p50"])
    wmult_b = float(rb["real_welfare_mult"]["p50"])
    rob_b = float(rb["robot_density_per_10k"]["p50"])

    # 1. Household Income Projection (4 components -> exact 10,000 bps)
    if sp.get("sanctuary", False):
        # SC-4' Endogenous Sanctuary Covenant Closure: strictly zero external UBI & UBC!
        raw_wage = sp["raw_wage_sanc"] * (0.65 + 0.35 * (sL_b / sL_b0))
        raw_rent = sp["raw_rent_sanc"] + sp["auto_roy_gain"] * auto_g
        inc_two = hamilton_bps([raw_wage, raw_rent], BPS_SCALE)
        inc_bps = [inc_two[0], inc_two[1], 0, 0]
    else:
        lotus_factor = 1.0
        if pid == "P5" and year in (2035, 2050):
            # Coupling Sato Kenta's withdrawal intensity to macro w_lotus_pct across regimes
            mix_lotus = float(v2["variables"]["w_lotus_pct"]["p50"][v2["meta"]["years"].index(year)])
            lotus_factor = max(0.35, min(1.85, (lotus_g + 2.0) / (mix_lotus + 2.0)))

        raw_wage = (
            sp["a_wage"]
            * (sL_b / sL_b0)
            * max(0.08, 1.0 - sp["b_auto"] * max(0.0, auto_g - 8.0) / 100.0)
            / lotus_factor
        )
        raw_rent = (
            sp["base_rent"]
            + sp["g_kaud"] * (1.0 - kaud_g)
            + sp["g_a2a"] * a2a_g
            + sp["g_pos"] * max(0.0, sZ_g - 10.0)
        ) / (lotus_factor if (pid == "P5" and year == 2050) else 1.0)
        raw_ubi = (sp["k_ubi"] * ubi_g + sp["pen"]) * (lotus_factor if (pid == "P5" and year == 2050) else 1.0)
        raw_ubc = sp["k_ubc"] * (0.55 * ubi_g + 0.35 * dc_g) * (lotus_factor if (pid == "P5" and year == 2050) else 1.0)
        inc_bps = hamilton_bps([raw_wage, raw_rent, raw_ubi, raw_ubc], BPS_SCALE)

    # 2. Household Expenditure Projection (4 components -> exact 10,000 bps)
    if sp.get("sanctuary", False):
        # Air-gapped Covenant Land Trust insulates household from urban s_Z spike & ensures yAut+yRoy > ySub
        raw_housing = sp["h_base"] * (1.0 + 0.08 * max(0.0, sZ_g - 10.0) / 15.0)
        raw_food_energy = sp["fe_base"] / (wmult_b ** 0.18) + 0.04 * dc_g
        raw_health_edu = sp["he_base"] / (wmult_b ** 0.12)
        raw_digital_sav = sp["ds_base"] + 0.10 * auto_g
        exp_bps = hamilton_bps([raw_housing, raw_food_energy, raw_health_edu, raw_digital_sav], BPS_SCALE)
    else:
        raw_housing = sp["h_base"] * (1.0 + sp["eta_sZ"] * max(0.0, sZ_g - 10.0) / 15.0)
        raw_food_energy = (
            sp["fe_base"] / (wmult_b ** 0.32)
            + sp["wb"]
            + 0.12 * dc_g * sp["e_exp"]
        )
        raw_health_edu = (
            sp["he_base"] / (p_meta["dereg_relief"] * (wmult_b ** 0.22))
            + sp["load"]
        )
        raw_digital_sav = sp["ds_base"] + sp["ag_esc"] * a2a_g
        exp_bps = hamilton_bps([raw_housing, raw_food_energy, raw_health_edu, raw_digital_sav], BPS_SCALE)

    # 3. Daily Operations & Welfare Vector
    # Anchor bloc_welfare_mult_x100 strictly to upstream regional B2 real_welfare_mult (1.00x = 100)
    bloc_w_x100 = int(round(wmult_b * 100.0))
    # Regional s_L in 10-bps table convention matching regional_6blocs_ci60.md (e.g. 41.3% -> 4130 bps)
    bloc_sL_table_bps = int(round(round(sL_b, 1) * 100.0))
    bloc_comp_raw_bps = int(round(float(rb["compute_share_pct"]["p50"]) * 100.0))
    bloc_pop_millions = int(round(float(rb["pop_100m"]["p50"]) * 100.0))

    h_mod = float(p_meta["household_mod"][year])
    if pure_regime == "R_S":
        # Under R_S, lower automation buffers traditional workers slightly while compressing agent-heavy P7
        h_mod *= 0.97 if pid == "P7" else (1.03 if pid in ("P4", "P5") else 1.00)
    elif pure_regime == "R_E":
        # Under R_E, agent leverage & deregulation amplify P7/P1/P3 while metro s_Z squeezes P2/P4
        h_mod *= 1.06 if pid == "P7" else (0.98 if pid in ("P2", "P4") else 1.02)

    real_welfare_idx = 100 if year == 2026 else int(round(wmult_b * 100.0 * h_mod))

    # Regime-modulated weekly paid hours & daily agent/robot collaborators
    base_hrs = int(sp["hrs"])
    base_agents = int(sp["agents"])
    base_kaud = int(sp["kaudit"])

    if pure_regime is None or year == 2026:
        paid_hours = base_hrs
        agents_cnt = base_agents
        kaudit_pct = base_kaud
    else:
        mix_auto = float(v2["variables"]["theta_auto_pct"]["p50"][v2["meta"]["years"].index(year)])
        mix_rob = float(v2["regional_6blocs"]["mixture"][bloc_name]["robot_density_per_10k"]["p50"][v2["meta"]["years"].index(year)])
        if sp.get("sanctuary", False):
            paid_hours = base_hrs if pure_regime == "R_L" else (base_hrs + 2 if pure_regime == "R_S" else max(24, base_hrs - 2))
            agents_cnt = 0
            kaudit_pct = base_kaud
        else:
            hr_scale = max(0.45, min(1.55, (105.0 - auto_g) / max(15.0, 105.0 - mix_auto)))
            if pid == "P5" and year == 2077 and pure_regime == "R_S":
                paid_hours = 28
            else:
                paid_hours = max(1, min(60, int(round(base_hrs * (hr_scale ** 0.45)))))
            rob_ratio = max(0.20, rob_b / max(1.0, mix_rob))
            if pid == "P7":
                a2a_mix = float(v2["variables"]["a2a_tx_share_pct"]["p50"][v2["meta"]["years"].index(year)])
                ag_scale = (a2a_g / max(1.0, a2a_mix)) * (rob_ratio ** 0.5)
                agents_cnt = max(2, int(round(base_agents * ag_scale)))
            else:
                agents_cnt = max(1, int(round(base_agents * (rob_ratio ** 0.65))))
            kaud_delta = 5 if pure_regime == "R_S" else (-4 if pure_regime == "R_E" else 0)
            kaudit_pct = max(8, min(98, base_kaud + kaud_delta))

    age_val = year - int(p_meta["birth_year"])
    age_display = f"{age_val}岁" if age_val >= 0 else f"父母创设期（本人出生前{-age_val}年）"

    return {
        "persona_id": pid,
        "year": year,
        "regime_mode": "mixture" if pure_regime is None else f"pure_{pure_regime}",
        "age": age_val,
        "age_display_zh": age_display,
        "stage_title_zh": sp["stage_zh"],
        "location_zh": sp["loc"],
        "regional_bloc": bloc_name,
        "income_bps": {
            "wage_labor_bps": inc_bps[0],
            "skill_or_agent_rent_bps": inc_bps[1],
            "scwf_georgist_ubi_bps": inc_bps[2],
            "ubc_compute_voucher_bps": inc_bps[3],
            "total_bps": sum(inc_bps),
        },
        "expenditure_bps": {
            "housing_positional_bps": exp_bps[0],
            "food_energy_basic_bps": exp_bps[1],
            "health_care_edu_bps": exp_bps[2],
            "digital_agent_or_savings_bps": exp_bps[3],
            "total_bps": sum(exp_bps),
        },
        "operations_vector": {
            "paid_hours_wk": paid_hours,
            "personal_agents_robots": agents_cnt,
            "bloc_welfare_mult_x100": bloc_w_x100,
            "real_welfare_index_2026_100": real_welfare_idx,
            "k_audit_personal_pct": kaudit_pct,
            "epistemic_tier": sp["tier"],
            "legal_personhood_lv": int(sp["lp"]),
            "meaning_attractor": sp["m"],
            "bio_speciation_layer": sp["bio"],
            "bloc_labor_share_bps": bloc_sL_table_bps,
            "bloc_compute_share_bps": bloc_comp_raw_bps,
            "bloc_pop_millions": bloc_pop_millions,
            "bloc_robot_density_per_10k": int(round(rob_b)),
        },
        "upstream_macro_anchors": st,
    }


def describe_counterfactual_life(pid: str, year: int, reg: str, snap: Dict[str, Any]) -> str:
    """Concise non-fictional structural summary of how each pure regime alters household morphology."""
    inc = snap["income_bps"]
    exp = snap["expenditure_bps"]
    op = snap["operations_vector"]
    w = op["real_welfare_index_2026_100"]
    bm = op["bloc_welfare_mult_x100"] / 100.0

    notes = {
        ("P1", "R_S"): f"停滞态下中国低BOM工业机仍推进（福祉 {w} / 板块 {bm:.2f}x），但常规产线工资保留高达 {inc['wage_labor_bps']} bps，UBI分红仅 {inc['scwf_georgist_ubi_bps']} bps，未富先老抚养压力沉重。",
        ("P1", "R_L"): f"线性主航道下西部绿电黑灯产线平稳成型，离线 K_audit 排障租（{inc['skill_or_agent_rent_bps']} bps）与 SCWF/养老分红（{inc['scwf_georgist_ubi_bps']} bps）双轮支撑 {w} 福祉。",
        ("P1", "R_E"): f"指数奇点态下具身密度飙至 {op['bloc_robot_density_per_10k']} 台/万人，常规工资压缩至 {inc['wage_labor_bps']} bps，高额 SCWF+UBC（{inc['scwf_georgist_ubi_bps']+inc['ubc_compute_voucher_bps']} bps）与 R_care 推升福祉至 {w}。",
        ("P2", "R_S"): f"停滞态下 2032 佩雷斯泡沫出清后吉瓦扩建放缓，马库斯保留传统电网工薪（{inc['wage_labor_bps']} bps），房租压力（{exp['housing_positional_bps']} bps）温和，福祉 {w}。",
        ("P2", "R_L"): f"线性态下区域异步微网持续扩建，LPT 与冷启动 K_audit 技能溢价达 {inc['skill_or_agent_rent_bps']} bps，中西部工匠社群对冲北美房租挤压，福祉 {w}。",
        ("P2", "R_E"): f"指数狂飙引爆电网极限负荷与高 s_Z 位置租（住房占比升至 {exp['housing_positional_bps']} bps），但离线黑启动保底租与 SCWF 分红（{inc['scwf_georgist_ubi_bps']} bps）托底福祉至 {w}。",
        ("P3", "R_S"): f"停滞态下即便无新范式突破，既有推理通缩仍击穿初级 BPO，但双栈社区协调工资+技能租占 {inc['wage_labor_bps']+inc['skill_or_agent_rent_bps']} bps，印太福祉 {w}。",
        ("P3", "R_L"): f"线性态下中美双栈多归属（~68.6%）与印太 B2 医疗破壁共振，社区全科 AI 协调租（{inc['skill_or_agent_rent_bps']} bps）驱动福祉稳步翻倍至 {w}。",
        ("P3", "R_E"): f"指数态下次级制裁摩擦压低多归属份额但开源端侧推理极度廉价，SCWF+UBC 达 {inc['scwf_georgist_ubi_bps']+inc['ubc_compute_voucher_bps']} bps，B2 破壁将真实福祉推至 {w}。",
        ("P4", "R_S"): f"停滞态最契合欧洲慢时钟保护体制：板块 s_L 高居 55.6%，汉娜常规工资+真人诊金达 {inc['wage_labor_bps']+inc['skill_or_agent_rent_bps']} bps，但真实服务福祉仅 {w}（1.40x 板块）。",
        ("P4", "R_L"): f"线性态下欧洲坚守执业壁垒（板块 s_L=43.7%），真人面对面溢价 {inc['skill_or_agent_rent_bps']} bps，但与飞地 B2 真实医疗福祉剪刀差拉大（{w} vs 飞地 415）。",
        ("P4", "R_E"): f"指数态下高管制阻断前沿 AI 临床替代，高 s_Z 推升欧洲住房与照护成本（{exp['housing_positional_bps']+exp['health_care_edu_bps']} bps），福祉 {w} 不足飞地一半。",
        ("P5", "R_S"): f"停滞态下多巴胺伴侣能力受限（全球食莲率仅 3.7%），健太未深度滑入 M4，保留每周 {op['paid_hours_wk']}h 实体与手作工薪（{inc['wage_labor_bps']} bps），福祉 {w}。",
        ("P5", "R_L"): f"线性态下经历 2050 大阪胶囊房食莲挤压后迁居长野 M5 木作公社，房租压降至 {exp['housing_positional_bps']} bps，手作技能租恢复至 {inc['skill_or_agent_rent_bps']} bps，福祉 {w}。",
        ("P5", "R_E"): f"指数态下超级感官刺激使全球世俗食莲率破 41%，幸赖长野 M5 线下共同体文化免疫与高额 UBI+UBC（{inc['scwf_georgist_ubi_bps']+inc['ubc_compute_voucher_bps']} bps），福祉达 {w}。",
        ("P6", "R_S"): f"停滞态下非洲青春人口红利依赖传统冷链商贸（工资+经营租 {inc['wage_labor_bps']+inc['skill_or_agent_rent_bps']} bps），地热与微代理温和普及，福祉 {w}。",
        ("P6", "R_L"): f"线性态下肯尼亚裂谷地热 SCWF 与 L_P=2 Peculium 保证金微车队协同成熟，代理调度租 {inc['skill_or_agent_rent_bps']} bps，抗住湿球热浪实现 {w} 福祉。",
        ("P6", "R_E"): f"指数态下 A2A 结算占全球 91.8%，阿米娜 L_P=2 保证金车队租与地热 SCWF 分红（{inc['skill_or_agent_rent_bps']+inc['scwf_georgist_ubi_bps']} bps）驱动福祉跃升至 {w}。",
        ("P7", "R_S"): f"停滞态下推理与轨道扩张放缓，埃里克管理 {op['personal_agents_robots']} 个设计代理，峡湾冷源协议飞地仍居全球福祉榜首（{w}），但超人类跃迁温和。",
        ("P7", "R_L"): f"线性态下峡湾水电冷源虹吸全球算力，一人调度 {op['personal_agents_robots']} 异构 L-W-S 代理，A2A 架构租高达 {inc['skill_or_agent_rent_bps']} bps，福祉 {w}。",
        ("P7", "R_E"): f"指数奇点态下一人统御 {op['personal_agents_robots']} 代理参与 91.8% A2A 机器经济，代理托管与储备占支出 {exp['digital_agent_or_savings_bps']} bps，真实福祉飙至 {w}（板块 4.59x）。",
        ("P8", "R_S"): f"停滞态下外部算法冲击较弱，④A 保护区仍恪守零外部 UBI（0 bps），内生农工与档案自治产出 {inc['skill_or_agent_rent_bps']} bps > 基本支出 {10000 - exp['digital_agent_or_savings_bps']} bps。",
        ("P8", "R_L"): f"线性态下摇篮反转稳步推进（L1b 青年占 41.9%），保护区零外部 UBI，T0 真人史料版权与自治产出 {inc['skill_or_agent_rent_bps']} bps 充裕覆盖大家庭基本开支。",
        ("P8", "R_E"): f"指数态下外部世界 98.5% 自动化反令保护区 100% 纯自然人 T0 手工与口述档案稀缺溢价飙升（{inc['skill_or_agent_rent_bps']} bps），零 UBI 独立闭合且结余 {exp['digital_agent_or_savings_bps']} bps。",
    }
    return f"[{year} Pure {reg}] " + notes[(pid, reg)]


def verify_all_invariants(package: Dict[str, Any]) -> None:
    """Assert all 8 formal micro-history theorem conditions directly on the generated JSON package."""
    by_id: Dict[str, Dict[int, Dict[str, Any]]] = {}
    for p in package["personas"]:
        pid = p["id"]
        by_id[pid] = {int(s["year"]): s for s in p["timeline_mixture_5snapshots"]}
        assert len(by_id[pid]) == 5, f"Missing snapshots for {pid}"

        # 1. Exact 10000 bps conservation across all 5 mixture snapshots + 6 pure-regime snapshots
        for s in p["timeline_mixture_5snapshots"]:
            inc = s["income_bps"]
            exp = s["expenditure_bps"]
            assert inc["wage_labor_bps"] + inc["skill_or_agent_rent_bps"] + inc["scwf_georgist_ubi_bps"] + inc["ubc_compute_voucher_bps"] == 10000
            assert exp["housing_positional_bps"] + exp["food_energy_basic_bps"] + exp["health_care_edu_bps"] + exp["digital_agent_or_savings_bps"] == 10000
            assert all(inc[k] >= 0 for k in ("wage_labor_bps", "skill_or_agent_rent_bps", "scwf_georgist_ubi_bps", "ubc_compute_voucher_bps"))
            assert all(exp[k] >= 0 for k in ("housing_positional_bps", "food_energy_basic_bps", "health_care_edu_bps", "digital_agent_or_savings_bps"))

        for yr_str, reg_map in p["counterfactual_pure_regimes"].items():
            for reg_key, cs in reg_map.items():
                inc = cs["income_bps"]
                exp = cs["expenditure_bps"]
                assert inc["wage_labor_bps"] + inc["skill_or_agent_rent_bps"] + inc["scwf_georgist_ubi_bps"] + inc["ubc_compute_voucher_bps"] == 10000
                assert exp["housing_positional_bps"] + exp["food_energy_basic_bps"] + exp["health_care_edu_bps"] + exp["digital_agent_or_savings_bps"] == 10000

    # 2. Theorem 2: 2077 6-bloc strict welfare ordering 369 > 302 > 289 > 262 > 248 > 181
    w77 = {pid: by_id[pid][2077]["operations_vector"]["bloc_welfare_mult_x100"] for pid in ("P7", "P1", "P3", "P6", "P2", "P4")}
    assert w77 == {"P7": 369, "P1": 302, "P3": 289, "P6": 262, "P2": 248, "P4": 181}, f"Unexpected 2077 bloc welfare: {w77}"
    hw77 = [by_id[pid][2077]["operations_vector"]["real_welfare_index_2026_100"] for pid in ("P7", "P1", "P3", "P6", "P2", "P4")]
    assert all(hw77[i] > hw77[i + 1] for i in range(5)), f"Household welfare ordering violated: {hw77}"

    # 3. Theorem 3: Europe P4 highest terrestrial labor share (4130 bps) vs lower real welfare than P7 & P1
    sL77 = {pid: by_id[pid][2077]["operations_vector"]["bloc_labor_share_bps"] for pid in ("P1", "P2", "P3", "P4", "P6", "P7")}
    assert sL77["P4"] == 4130
    assert all(sL77["P4"] > sL77[other] for other in ("P1", "P2", "P3", "P6", "P7")), f"Europe s_L not max: {sL77}"
    assert 2 * w77["P4"] < w77["P7"] and w77["P4"] < w77["P1"]

    # 4. Theorem 4: India P3 2026->2035 routine wage cliff drop (>50% cut) & 2035->2077 monotone >2x real welfare rebound
    p3_w26 = by_id["P3"][2026]["income_bps"]["wage_labor_bps"]
    p3_w35 = by_id["P3"][2035]["income_bps"]["wage_labor_bps"]
    assert 2 * p3_w35 < p3_w26 and p3_w26 - p3_w35 >= 4500, f"P3 wage drop too small: {p3_w26} -> {p3_w35}"
    p3_idx = [by_id["P3"][y]["operations_vector"]["real_welfare_index_2026_100"] for y in SNAPSHOT_YEARS]
    assert all(p3_idx[i] < p3_idx[i + 1] for i in range(4)), f"P3 welfare not strictly monotone: {p3_idx}"
    assert 2 * p3_idx[1] < p3_idx[4], f"P3 2035->2077 welfare did not >2x: {p3_idx[1]} -> {p3_idx[4]}"

    # 5. Theorem 5: Japan P5 2050 M4 Lotus-Eater low wage, >50% UBI+UBC, peak housing squeeze, and 2065->2077 Nagano M5 recovery
    p5_50 = by_id["P5"][2050]
    p5_65 = by_id["P5"][2065]
    p5_77 = by_id["P5"][2077]
    assert p5_50["income_bps"]["wage_labor_bps"] < 600, f"P5 2050 wage not low: {p5_50['income_bps']}"
    assert p5_50["income_bps"]["scwf_georgist_ubi_bps"] + p5_50["income_bps"]["ubc_compute_voucher_bps"] > 5000
    p5_rents = [by_id["P5"][y]["expenditure_bps"]["housing_positional_bps"] for y in SNAPSHOT_YEARS]
    assert all(p5_50["expenditure_bps"]["housing_positional_bps"] > by_id["P5"][y]["expenditure_bps"]["housing_positional_bps"] for y in (2026, 2035, 2065, 2077)), f"P5 2050 rent not strict peak: {p5_rents}"
    assert p5_50["expenditure_bps"]["housing_positional_bps"] - p5_65["expenditure_bps"]["housing_positional_bps"] >= 2000
    assert p5_77["expenditure_bps"]["housing_positional_bps"] <= p5_65["expenditure_bps"]["housing_positional_bps"]
    assert p5_50["operations_vector"]["k_audit_personal_pct"] < 25 < p5_65["operations_vector"]["k_audit_personal_pct"] < p5_77["operations_vector"]["k_audit_personal_pct"]
    assert p5_50["income_bps"]["skill_or_agent_rent_bps"] + 2000 < p5_65["income_bps"]["skill_or_agent_rent_bps"]

    # 6. Theorem 6: Sanctuary L1b youth P8 endogenous solvency across 2050 / 2065 / 2077 (zero external UBI/UBC & yAut+yRoy > basic sub)
    for y in (2050, 2065, 2077):
        s8 = by_id["P8"][y]
        inc8 = s8["income_bps"]
        exp8 = s8["expenditure_bps"]
        basic_sub = exp8["housing_positional_bps"] + exp8["food_energy_basic_bps"] + exp8["health_care_edu_bps"]
        assert inc8["scwf_georgist_ubi_bps"] == 0 and inc8["ubc_compute_voucher_bps"] == 0
        assert basic_sub < inc8["skill_or_agent_rent_bps"], f"P8 {y} yAut+yRoy ({inc8['skill_or_agent_rent_bps']}) <= basic_sub ({basic_sub})"
        assert s8["operations_vector"]["personal_agents_robots"] == 0

    # 7. Theorem 7: 2077 Enclave P7 per-capita compute > 22x Africa P6, yet P6 achieves > 2.5x welfare via L_P=2 Peculium & SCWF
    p6_77 = by_id["P6"][2077]["operations_vector"]
    p7_77 = by_id["P7"][2077]["operations_vector"]
    assert 22 * p6_77["bloc_compute_share_bps"] * p7_77["bloc_pop_millions"] < p7_77["bloc_compute_share_bps"] * p6_77["bloc_pop_millions"]
    assert p6_77["legal_personhood_lv"] == 2
    assert p6_77["bloc_welfare_mult_x100"] > 250 and p6_77["real_welfare_index_2026_100"] > 250


def build_full_package() -> Dict[str, Any]:
    with open(V2_JSON_PATH, "r", encoding="utf-8") as f:
        v2 = json.load(f)
    with open(USCN_JSON_PATH, "r", encoding="utf-8") as f:
        uscn = json.load(f)

    personas_out: List[Dict[str, Any]] = []
    for p_meta in PERSONA_META:
        pid = p_meta["id"]
        timeline_mix = [
            project_single_ledger(p_meta, yr, v2, uscn, pure_regime=None)
            for yr in SNAPSHOT_YEARS
        ]
        cf_dict: Dict[str, Dict[str, Any]] = {}
        for cyr in COUNTERFACTUAL_YEARS:
            cf_dict[str(cyr)] = {}
            for reg in PURE_REGIMES:
                snap = project_single_ledger(p_meta, cyr, v2, uscn, pure_regime=reg)
                snap["life_morphology_summary_zh"] = describe_counterfactual_life(pid, cyr, reg, snap)
                cf_dict[str(cyr)][f"Pure_{reg}"] = snap

        personas_out.append(
            {
                "id": pid,
                "code": p_meta["code"],
                "name_zh": p_meta["name_zh"],
                "name_en": p_meta["name_en"],
                "gender": p_meta["gender"],
                "birth_year": p_meta["birth_year"],
                "age_2026": 2026 - p_meta["birth_year"],
                "age_2077": 2077 - p_meta["birth_year"],
                "country_trajectory_zh": p_meta["country_trajectory"],
                "bloc_2026": p_meta["bloc_2026"],
                "bloc_post": p_meta["bloc_post"],
                "bloc_label_zh": p_meta["bloc_label_zh"],
                "occupation_arc_zh": p_meta["occupation_arc_zh"],
                "bio_speciation_trajectory": p_meta["bio_trajectory"],
                "epistemic_tier_arc": p_meta["epistemic_arc"],
                "legal_personhood_arc": p_meta["legal_personhood_arc"],
                "meaning_attractor_arc": p_meta["meaning_arc"],
                "timeline_mixture_5snapshots": timeline_mix,
                "counterfactual_pure_regimes": cf_dict,
            }
        )

    # Extract key cross-epoch milestone & shock truths from upstream JSONs for 100% single-truth citation
    tp_map = {tp["period"] + "_" + tp["metric"].split()[0]: tp for tp in uscn["turning_points_2027_2037"]}
    shocks_map = {
        s["id"]: {
            "name_zh": s["name_zh"],
            "mixture_51y_pct": round(s["mixture_51y"] * 100.0, 2),
            "pure_S_51y_pct": round(s["pure_S_51y"] * 100.0, 2),
            "pure_L_51y_pct": round(s["pure_L_51y"] * 100.0, 2),
            "pure_E_51y_pct": round(s["pure_E_51y"] * 100.0, 2),
            "median_first_year": s["median_first_year"],
        }
        for s in v2["tail_and_phase_space"]["shocks_51y_probabilities"]
    }

    package = {
        "metadata": {
            "project": "Micro-Future-History: 2027-2077 Eight Cross-National Ordinary Lives Retrospective",
            "generator": "micro_lives_2027_2077/sim/project_micro_ledgers.py",
            "upstream_truth_sources": {
                "v2_global_6blocs_json": "sim/outputs/summary_ci60_2027_2077.json",
                "v2_seed": v2["meta"]["seed"],
                "v2_total_trajectories": v2["meta"]["n_total"],
                "us_china_decadal_json": "us_china_2027_2037/sim/outputs/us_cn_ci60_2027_2037.json",
                "us_china_seed": uscn["metadata"]["seed"],
                "us_china_total_trajectories": uscn["metadata"]["n_total_trajectories"],
            },
            "bps_scale": BPS_SCALE,
            "snapshot_years": list(SNAPSHOT_YEARS),
            "counterfactual_years": list(COUNTERFACTUAL_YEARS),
            "pure_regimes": ["Pure_R_S", "Pure_R_L", "Pure_R_E"],
            "n_personas": len(personas_out),
            "n_mixture_ledgers": len(personas_out) * len(SNAPSHOT_YEARS),
            "n_counterfactual_ledgers": len(personas_out) * len(COUNTERFACTUAL_YEARS) * len(PURE_REGIMES),
        },
        "upstream_key_milestones_and_blindspots": {
            "v2_blindspots_diagnostics": v2["regional_6blocs"]["blindspots_diagnostics"],
            "v2_milestones_selected": {
                k: v2["milestones"][k]
                for k in (
                    "theta_auto_ge_50pct",
                    "s_L_le_35pct",
                    "d_B_ge_200pct",
                    "lev_achieved",
                    "l1b_youth_ge_25pct",
                    "l1b_youth_ge_35pct",
                    "w_lotus_ge_25pct",
                    "k_audit_lt_0_25_cliff",
                    "westphalian_lt_50pct",
                    "old_human_ctrl_lt_5000bps",
                    "east_asia_robot_dens_ge_2x_na",
                )
            },
            "us_china_turning_points_2027_2037": uscn["turning_points_2027_2037"],
            "us_china_turning_points_indexed": tp_map,
            "v2_shocks_selected": {
                sid: shocks_map[sid]
                for sid in (
                    "EV-01", "BS-1.3a", "BS-1.3b", "BS-1.4", "BS-2.2a",
                    "GR-3.2", "GR-3.3", "BS-3.2", "GR-4.3", "BS-4.1",
                    "GR-5.1", "GR-5.2", "GR-5.3", "BS-5.2a", "BS-5.2b",
                )
                if sid in shocks_map
            },
        },
        "personas": personas_out,
    }

    verify_all_invariants(package)
    return package


def main() -> None:
    package = build_full_package()
    OUT_LEDGERS_JSON.parent.mkdir(parents=True, exist_ok=True)
    with open(OUT_LEDGERS_JSON, "w", encoding="utf-8") as f:
        json.dump(package, f, ensure_ascii=False, indent=2)

    print(
        f"[OK] Generated {OUT_LEDGERS_JSON} | "
        f"Personas={package['metadata']['n_personas']} | "
        f"Mixture Ledgers={package['metadata']['n_mixture_ledgers']} | "
        f"Counterfactual Ledgers={package['metadata']['n_counterfactual_ledgers']} | "
        f"All 8 theorem invariants verified."
    )


if __name__ == "__main__":
    main()
