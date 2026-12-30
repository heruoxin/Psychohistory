"""
US-China Six-Layer AI Industrial Competition Coupled Stochastic Dynamics Engine
(2026H2 - 2037H2, dt = 0.5 yr, 23 Semiannual Snapshots, Vectorized NumPy + BLAS).

Strictly aligned with:
  1. us_cn_2026_stack_baseline.md (48 bilateral priors UC01..UC48 & COR-01..16 Copula)
  2. us_cn_asymmetric_game_and_shocks.md (SPE equations & 12-node Hawkes-Markov GR-UC1..6 + BS-UC1..6)
  3. sim/outputs/regime_conditional_tables.md (Global V2 2472/4542/2986 prior, 2032 Perez peak,
     global labor share downward drift s_L, and US sovereign debt double-wedge d_B).
"""

from __future__ import annotations

from typing import Any, Dict, List, Optional, Tuple
import numpy as np


SEED_DEFAULT: int = 20272037
DT: float = 0.5

PERIOD_LABELS: List[str] = [
    "2026H2",
    "2027H1", "2027H2",
    "2028H1", "2028H2",
    "2029H1", "2029H2",
    "2030H1", "2030H2",
    "2031H1", "2031H2",
    "2032H1", "2032H2",
    "2033H1", "2033H2",
    "2034H1", "2034H2",
    "2035H1", "2035H2",
    "2036H1", "2036H2",
    "2037H1", "2037H2",
]
N_STEPS: int = len(PERIOD_LABELS)  # 23 snapshots (index 0 = 2026H2 baseline, 1..22 = 22 half-year steps)

# Midpoint decimal year of each half-year (2027H1 -> 2027.25, 2027H2 -> 2027.75, etc.)
PERIOD_MID_YEARS: np.ndarray = np.array(
    [2026.75] + [2027.0 + 0.5 * (k - 1) + 0.25 for k in range(1, N_STEPS)],
    dtype=np.float64,
)
# End-of-period decimal year (2026H2 -> 2027.0, 2027H1 -> 2027.5, ..., 2036H2 -> 2037.0, 2037H2 -> 2038.0)
PERIOD_END_YEARS: np.ndarray = np.array(
    [2027.0 + 0.5 * k for k in range(N_STEPS)],
    dtype=np.float64,
)

Z_80: float = 0.8416212335729143

# ---------------------------------------------------------------------------
# 1. 48 Bilateral Priors (UC01 - UC48) from us_cn_2026_stack_baseline.md §7.2
# ---------------------------------------------------------------------------
UC_PRIORS_SPEC: List[Tuple[str, str, float, float, float, str]] = [
    # (id, layer, p20, p50, p80, dist)
    ("UC01_cn_elec_gen_growth", "L1", 2.8, 3.8, 5.2, "split_normal"),
    ("UC02_us_elec_gen_growth", "L1", 1.2, 2.1, 3.4, "split_normal"),
    ("UC03_cn_ai_dc_power_price", "L1", 0.042, 0.052, 0.068, "log_split_normal"),
    ("UC04_us_ai_dc_power_price", "L1", 0.085, 0.105, 0.135, "log_split_normal"),
    ("UC05_us_grid_queue_months", "L1", 42.0, 56.0, 74.0, "log_split_normal"),
    ("UC06_cn_grid_connect_months", "L1", 11.0, 15.0, 21.0, "log_split_normal"),
    ("UC07_cn_clean_nuclear_add_gw", "L1", 240.0, 320.0, 430.0, "log_split_normal"),
    ("UC08_us_clean_gas_add_gw", "L1", 55.0, 82.0, 115.0, "log_split_normal"),
    ("UC09_us_compute_stock_2026", "L2", 31.0, 32.52, 34.2, "log_split_normal"),
    ("UC10_cn_compute_stock_2026", "L2", 3.20, 4.27, 5.50, "log_split_normal"),
    ("UC11_smic_adv_yield_7nm_5nm", "L2", 0.32, 0.48, 0.62, "logit_split_normal"),
    ("UC12_cn_fab_cost_penalty", "L2", 2.15, 2.70, 3.50, "log_split_normal"),
    ("UC13_cn_chip_energy_penalty", "L2", 1.85, 2.30, 2.85, "log_split_normal"),
    ("UC14_cn_duvi_hvm_year", "L2", 2027.5, 2028.5, 2030.5, "split_normal"),
    ("UC15_cn_euv_hvm_year", "L2", 2030.5, 2033.0, 2036.5, "split_normal"),
    ("UC16_cxmt_hbm_domestic_share", "L2", 0.35, 0.60, 0.82, "logit_split_normal"),
    ("UC17_cn_frontier_lag_months_2026", "L3", 3.8, 5.5, 7.5, "log_split_normal"),
    ("UC18_cn_frontier_lag_2032", "L3", 2.0, 6.5, 18.0, "log_split_normal"),
    ("UC19_cn_algo_compute_eff_mult", "L3", 1.8, 3.0, 5.0, "log_split_normal"),
    ("UC20_cn_open_weight_global_share", "L3", 0.48, 0.62, 0.75, "logit_split_normal"),
    ("UC21_open_api_price_deflation", "L3", 0.28, 0.38, 0.50, "logit_split_normal"),
    ("UC22_us_rsi_accel_mult", "L3", 1.55, 2.10, 3.60, "log_split_normal"),
    ("UC23_data_wall_exhaust_year", "L3", 2027.2, 2028.0, 2029.8, "split_normal"),
    ("UC24_rl_long_ctx_compute_tax", "L3", 12.0, 25.0, 45.0, "log_split_normal"),
    ("UC25_us_model_arr_2026", "L4", 68.0, 85.0, 110.0, "log_split_normal"),
    ("UC26_cn_model_arr_2026", "L4", 8.5, 10.7, 14.0, "log_split_normal"),
    ("UC27_us_ent_ai_arr_cagr", "L4", 22.0, 36.0, 55.0, "split_normal"),
    ("UC28_cn_ind_ai_value_cagr", "L4", 24.0, 35.0, 48.0, "split_normal"),
    ("UC29_us_inst_diffusion_tau", "L4", 12.0, 17.5, 24.0, "log_split_normal"),
    ("UC30_cn_mfg_diffusion_tau", "L4", 8.5, 12.0, 16.5, "log_split_normal"),
    ("UC31_third_mkt_multihoming_share", "L4", 0.42, 0.60, 0.76, "logit_split_normal"),
    ("UC32_cn_genai_user_penetration", "L4", 0.68, 0.78, 0.86, "logit_split_normal"),
    ("UC33_cn_ndfeb_magnet_share", "L5", 0.80, 0.88, 0.93, "logit_split_normal"),
    ("UC34_cn_humanoid_bom_2026", "L5", 36000.0, 46000.0, 55000.0, "log_split_normal"),
    ("UC35_us_humanoid_bom_desinicized", "L5", 105000.0, 131000.0, 160000.0, "log_split_normal"),
    ("UC36_humanoid_lr_hardware", "L5", 0.15, 0.20, 0.25, "logit_split_normal"),
    ("UC37_cn_humanoid_global_share", "L5", 0.62, 0.75, 0.86, "logit_split_normal"),
    ("UC38_us_vla_brain_lead_months", "L5", 3.0, 8.5, 16.0, "log_split_normal"),
    ("UC39_cn_wap_annual_decline", "L5", 6.2, 7.8, 9.5, "log_split_normal"),
    ("UC40_drone_cost_exchange_ratio", "L5", 18.0, 55.0, 150.0, "log_split_normal"),
    ("UC41_us_hyperscaler_capex_2026", "L6", 725.0, 780.0, 835.0, "log_split_normal"),
    ("UC42_cn_ai_infra_capex_2026", "L6", 118.0, 139.0, 162.0, "log_split_normal"),
    ("UC43_haz_us_capex_crunch", "L6", 0.04, 0.085, 0.16, "log_split_normal"),
    ("UC44_us_interest_rev_ratio_2033", "L6", 0.22, 0.265, 0.33, "logit_split_normal"),
    ("UC45_cn_state_patient_fund_flow", "L6", 42.0, 65.0, 95.0, "log_split_normal"),
    ("UC46_cn_top_talent_retention", "L6", 0.64, 0.74, 0.83, "logit_split_normal"),
    ("UC47_haz_secondary_sanction_re_ban", "L6", 0.03, 0.075, 0.15, "log_split_normal"),
    ("UC48_haz_taiwan_silicon_shock", "L6", 0.008, 0.025, 0.050, "log_split_normal"),
]

UC_IDS: List[str] = [row[0] for row in UC_PRIORS_SPEC]
UC_INDEX: Dict[str, int] = {pid: idx for idx, pid in enumerate(UC_IDS)}

# 16 Cross-Layer Prior Rank/Gaussian Correlations (COR-01 .. COR-16)
COR_16_EDGES: List[Tuple[str, str, str, float]] = [
    ("COR-01", "UC04_us_ai_dc_power_price", "UC05_us_grid_queue_months", +0.68),
    ("COR-02", "UC03_cn_ai_dc_power_price", "UC07_cn_clean_nuclear_add_gw", -0.55),
    ("COR-03", "UC11_smic_adv_yield_7nm_5nm", "UC12_cn_fab_cost_penalty", -0.82),
    ("COR-04", "UC14_cn_duvi_hvm_year", "UC15_cn_euv_hvm_year", +0.52),
    ("COR-05", "UC15_cn_euv_hvm_year", "UC13_cn_chip_energy_penalty", +0.65),
    ("COR-06", "UC16_cxmt_hbm_domestic_share", "UC11_smic_adv_yield_7nm_5nm", +0.48),
    ("COR-07", "UC20_cn_open_weight_global_share", "UC21_open_api_price_deflation", +0.74),
    ("COR-08", "UC21_open_api_price_deflation", "UC43_haz_us_capex_crunch", +0.62),
    ("COR-09", "UC22_us_rsi_accel_mult", "UC18_cn_frontier_lag_2032", +0.78),
    ("COR-10", "UC22_us_rsi_accel_mult", "UC43_haz_us_capex_crunch", -0.65),
    ("COR-11", "UC29_us_inst_diffusion_tau", "UC27_us_ent_ai_arr_cagr", -0.60),
    ("COR-12", "UC39_cn_wap_annual_decline", "UC30_cn_mfg_diffusion_tau", -0.58),
    ("COR-13", "UC33_cn_ndfeb_magnet_share", "UC35_us_humanoid_bom_desinicized", +0.64),
    ("COR-14", "UC47_haz_secondary_sanction_re_ban", "UC35_us_humanoid_bom_desinicized", +0.72),
    ("COR-15", "UC44_us_interest_rev_ratio_2033", "UC48_haz_taiwan_silicon_shock", +0.45),
    ("COR-16", "UC45_cn_state_patient_fund_flow", "UC15_cn_euv_hvm_year", -0.50),
]


def build_prior_copula_matrix() -> Tuple[np.ndarray, np.ndarray]:
    """
    Construct the exact 48x48 maximum-entropy Markov-forest Gaussian Copula correlation
    matrix preserving all 16 COR-01..16 pairwise correlations to machine precision
    while guaranteeing strict positive-definiteness for Cholesky factorization.
    """
    m = len(UC_PRIORS_SPEC)
    adj: List[List[Tuple[int, float]]] = [[] for _ in range(m)]
    for _, p_i, p_j, rho in COR_16_EDGES:
        i, j = UC_INDEX[p_i], UC_INDEX[p_j]
        adj[i].append((j, rho))
        adj[j].append((i, rho))

    corr = np.eye(m, dtype=np.float64)
    # BFS from each node across acyclic Markov trees: transitive corr = product of path edges
    for src in range(m):
        visited = {src}
        stack = [(src, 1.0)]
        while stack:
            curr, prod_rho = stack.pop()
            corr[src, curr] = prod_rho
            for nxt, edge_rho in adj[curr]:
                if nxt not in visited:
                    visited.add(nxt)
                    stack.append((nxt, prod_rho * edge_rho))

    chol = np.linalg.cholesky(corr)
    return corr, chol


def transform_standard_normal_to_prior(
    z: np.ndarray, p20: float, p50: float, p80: float, dist: str
) -> np.ndarray:
    """Map N(0, 1) variates z to asymmetric [P20, P50, P80] prior draws."""
    if dist == "log_split_normal":
        a, m, b = np.log(p20), np.log(p50), np.log(p80)
    elif dist == "logit_split_normal":
        a = np.log(p20 / (1.0 - p20))
        m = np.log(p50 / (1.0 - p50))
        b = np.log(p80 / (1.0 - p80))
    else:
        a, m, b = p20, p50, p80

    sig_l = max((m - a) / Z_80, 1e-8)
    sig_h = max((b - m) / Z_80, 1e-8)
    raw = np.where(z < 0.0, m + z * sig_l, m + z * sig_h)

    if dist == "log_split_normal":
        return np.exp(raw)
    if dist == "logit_split_normal":
        return 1.0 / (1.0 + np.exp(-raw))
    return raw


def sample_correlated_uc_priors(
    n_traj: int, rng: np.random.Generator
) -> Tuple[Dict[str, np.ndarray], np.ndarray]:
    """Sample all 48 UC01..UC48 parameters across n_traj using Cholesky Gaussian Copula."""
    _, chol = build_prior_copula_matrix()
    z_indep = rng.standard_normal((n_traj, len(UC_PRIORS_SPEC)))
    z_corr = z_indep @ chol.T  # (N, 48) with exact COR-01..16 normal-score correlation

    draws: Dict[str, np.ndarray] = {}
    for idx, (pid, _, p20, p50, p80, dist) in enumerate(UC_PRIORS_SPEC):
        draws[pid] = transform_standard_normal_to_prior(z_corr[:, idx], p20, p50, p80, dist)
    return draws, z_corr


# ---------------------------------------------------------------------------
# 2. 12 Bilateral Shocks (GR-UC1..6 + BS-UC1..6) Coupled Semi-Annual Hawkes
# ---------------------------------------------------------------------------
SHOCK_SPECS: List[Dict[str, Any]] = [
    {
        "id": "GR-UC1",
        "name_zh": "华尔街 AI CapEx 折旧悬崖与佩雷斯估值回调 (≥40%)",
        "category": "gray_rhino",
        "polarity": "US- / CN+",
        "mu_yr_W1_W2_W3": (0.050, 0.165, 0.035),
        "mult_SLE": (1.440, 0.993, 0.646),
    },
    {
        "id": "GR-UC2",
        "name_zh": "美国电网并网死锁与地方社区反数据中心电价/耗水反弹",
        "category": "gray_rhino",
        "polarity": "US-",
        "mu_yr_W1_W2_W3": (0.085, 0.140, 0.065),
        "mult_SLE": (0.522, 0.950, 1.472),
    },
    {
        "id": "GR-UC3",
        "name_zh": "中国 DUV 多重曝光良率经济墙与 HBM 内存带宽瓶颈",
        "category": "gray_rhino",
        "polarity": "CN-",
        "mu_yr_W1_W2_W3": (0.155, 0.115, 0.030),
        "mult_SLE": (0.780, 0.975, 1.219),
    },
    {
        "id": "GR-UC4",
        "name_zh": "东亚极度老龄化倒逼中国史上最大规模“机器换人”强制扩散",
        "category": "gray_rhino",
        "polarity": "CN+",
        "mu_yr_W1_W2_W3": (0.095, 0.165, 0.195),
        "mult_SLE": (1.053, 1.003, 0.952),
    },
    {
        "id": "GR-UC5",
        "name_zh": "开源权重与推理通缩致全球基础模型层纯 API 利润率归零化",
        "category": "gray_rhino",
        "polarity": "US- / CN+",
        "mu_yr_W1_W2_W3": (0.110, 0.180, 0.120),
        "mult_SLE": (1.344, 1.045, 0.647),
    },
    {
        "id": "GR-UC6",
        "name_zh": "第三方摇摆市场（海湾/东盟/欧/拉/非）“双栈多归属”制度化",
        "category": "gray_rhino",
        "polarity": "Multi-Polar",
        "mu_yr_W1_W2_W3": (0.085, 0.150, 0.160),
        "mult_SLE": (1.194, 1.094, 0.696),
    },
    {
        "id": "BS-UC1",
        "name_zh": "中国国产 EUV 光源（LDP/LPP/SSMB）或 3D 硅光晶圆级提前量产",
        "category": "black_swan",
        "polarity": "CN++",
        "mu_yr_W1_W2_W3": (0.010, 0.028, 0.046),
        "mult_SLE": (0.679, 0.971, 1.310),
    },
    {
        "id": "BS-UC2",
        "name_zh": "美国实验室闭环可迁移 RSI (m_rd>3x) 触发“曼哈顿 2.0”联邦接管",
        "category": "black_swan",
        "polarity": "US++ / TailRisk",
        "mu_yr_W1_W2_W3": (0.018, 0.042, 0.036),
        "mult_SLE": (0.117, 0.633, 2.289),
    },
    {
        "id": "BS-UC3",
        "name_zh": "全面次级制裁升级 vs 中国重稀土（镝/铽/镓/锗）与机器人断供",
        "category": "black_swan",
        "polarity": "Bilateral-Hedge",
        "mu_yr_W1_W2_W3": (0.024, 0.040, 0.030),
        "mult_SLE": (0.714, 0.905, 1.381),
    },
    {
        "id": "BS-UC4",
        "name_zh": "2031–2036 美债挤出 × 台海先进晶圆灰区检疫封锁 vs MSAD 妥协",
        "category": "black_swan",
        "polarity": "Global-HighRisk",
        "mu_yr_W1_W2_W3": (0.016, 0.032, 0.038),
        "mult_SLE": (0.625, 0.818, 1.587),
    },
    {
        "id": "BS-UC5",
        "name_zh": "开源/低成本新算法架构跳跃（算力需求骤降 100–1000x）",
        "category": "black_swan",
        "polarity": "CN+ / De-HHI",
        "mu_yr_W1_W2_W3": (0.016, 0.022, 0.018),
        "mult_SLE": (0.579, 0.966, 1.400),
    },
    {
        "id": "BS-UC6",
        "name_zh": "双边自主无人机/网攻擦枪走火倒逼签署《中美 AI-NC3 日内瓦协议》",
        "category": "black_swan",
        "polarity": "Crisis->Guardrail",
        "mu_yr_W1_W2_W3": (0.012, 0.024, 0.032),
        "mult_SLE": (0.429, 0.810, 1.762),
    },
]

SHOCK_IDS: List[str] = [s["id"] for s in SHOCK_SPECS]
SHOCK_IDX: Dict[str, int] = {sid: i for i, sid in enumerate(SHOCK_IDS)}
N_SHOCKS: int = len(SHOCK_SPECS)  # 12

# Directed Hawkes Excitation Edges (source_j -> target_i, weight A_ij) from Table 2.2
HAWKES_EDGES_UC: List[Tuple[str, str, float]] = [
    ("GR-UC2", "GR-UC1", 0.28),
    ("GR-UC5", "GR-UC1", 0.34),
    ("BS-UC4", "GR-UC1", 0.40),
    ("BS-UC5", "GR-UC1", 0.36),
    ("GR-UC3", "GR-UC4", 0.16),
    ("BS-UC3", "GR-UC4", 0.16),
    ("GR-UC1", "GR-UC5", 0.18),
    ("GR-UC2", "GR-UC6", 0.14),
    ("GR-UC5", "GR-UC6", 0.28),
    ("BS-UC3", "GR-UC6", 0.22),
    ("GR-UC3", "BS-UC1", 0.18),
    ("BS-UC3", "BS-UC1", 0.26),
    ("BS-UC1", "BS-UC3", 0.24),
    ("BS-UC2", "BS-UC3", 0.32),
    ("BS-UC2", "BS-UC4", 0.26),
    ("BS-UC3", "BS-UC4", 0.28),
    ("BS-UC2", "BS-UC6", 0.22),
    ("BS-UC4", "BS-UC6", 0.36),
]

# Nonlinear multiplicative inhibitions (source_k -> target_i, factor gamma_ki)
INHIBITION_EDGES_UC: List[Tuple[str, str, float]] = [
    ("BS-UC5", "GR-UC2", 0.35),
    ("BS-UC1", "GR-UC3", 0.20),
    ("BS-UC5", "GR-UC3", 0.18),
    ("BS-UC2", "GR-UC6", 0.65),
]


class USChinaShockEngine:
    """
    12-Node Semi-Annual Hawkes-Markov Shock Simulator (2026H2 -> 2037H2)
    aligned with V2 regime priors (0.2472, 0.4542, 0.2986) and 2032 Perez bottleneck peak.
    """

    def __init__(self) -> None:
        # Global V2 RC07 log-opinion pool Dirichlet anchor
        self.dirichlet_alpha = np.array([6.724, 12.352, 8.120], dtype=np.float64)
        self.pooled_prior = np.array([0.2472, 0.4542, 0.2986], dtype=np.float64)

        self.mu_yr = np.array([s["mu_yr_W1_W2_W3"] for s in SHOCK_SPECS], dtype=np.float64)  # (12, 3)
        self.mult_sle = np.array([s["mult_SLE"] for s in SHOCK_SPECS], dtype=np.float64)     # (12, 3)
        self.c_regime = np.array([0.75, 1.00, 1.25], dtype=np.float64)
        self.tau_yr = 1.5

        # Build 12x12 excitation matrix A[target_i, source_j]
        self.A = np.zeros((N_SHOCKS, N_SHOCKS), dtype=np.float64)
        for src, dst, w in HAWKES_EDGES_UC:
            self.A[SHOCK_IDX[dst], SHOCK_IDX[src]] = w

        # Exact step decay & integral conservation over dt = 0.5 yr:
        # sum_{m>=0} (1 - exp(-dt/tau)) * exp(-m*dt/tau) == 1.0
        self.decay_half = float(np.exp(-DT / self.tau_yr))
        self.alpha_int_step = self.A * (1.0 - self.decay_half)  # integrated intensity impulse per step

        # Nonlinear inhibition matrix gamma[source_k, target_i]
        self.log_gamma = np.zeros((N_SHOCKS, N_SHOCKS), dtype=np.float64)
        for src, dst, g in INHIBITION_EDGES_UC:
            self.log_gamma[SHOCK_IDX[src], SHOCK_IDX[dst]] = np.log(g)

        # Spectral radii sanity verification (< 1.0 in all three regimes)
        eig_max = float(np.max(np.abs(np.linalg.eigvals(self.A))))
        self.spectral_radii = {
            "R_S": round(0.75 * eig_max, 4),
            "R_L": round(1.00 * eig_max, 4),
            "R_E": round(1.25 * eig_max, 4),
        }
        assert self.spectral_radii["R_E"] < 1.0, "Hawkes spectral radius must be subcritical"

        # Shock-triggered discrete regime jump matrices (Table 2.1)
        self.jump_mats = np.repeat(np.eye(3, dtype=np.float64)[None, :, :], N_SHOCKS, axis=0)
        self.has_jump = np.zeros(N_SHOCKS, dtype=bool)

        def _set_jump(sid: str, mat: List[List[float]]) -> None:
            idx = SHOCK_IDX[sid]
            self.jump_mats[idx] = np.array(mat, dtype=np.float64)
            self.has_jump[idx] = True

        _set_jump("GR-UC1", [[1.00, 0.00, 0.00], [0.22, 0.78, 0.00], [0.00, 0.36, 0.64]])
        _set_jump("GR-UC2", [[1.00, 0.00, 0.00], [0.14, 0.86, 0.00], [0.00, 0.45, 0.55]])
        _set_jump("BS-UC1", [[0.45, 0.55, 0.00], [0.00, 0.74, 0.26], [0.00, 0.00, 1.00]])
        _set_jump("BS-UC2", [[0.40, 0.00, 0.60], [0.00, 0.15, 0.85], [0.00, 0.00, 1.00]])
        _set_jump("BS-UC4", [[1.00, 0.00, 0.00], [0.38, 0.62, 0.00], [0.00, 0.45, 0.55]])
        _set_jump("BS-UC5", [[0.55, 0.45, 0.00], [0.00, 0.40, 0.60], [0.00, 0.00, 1.00]])

        # Semi-annual residual Markov drift matrices (calibrated to align with Global V2:
        # 2026H2 (24.72/45.42/29.86) -> 2032H2 unique Perez bottleneck peak R_S ~ 36.2%-37.2%
        # -> 2035H2-2037H2 gradual post-bottleneck recovery R_S ~ 33.8%-35.0%, R_E ~ 26.0%-27.2%)
        self.m_resid_half = np.array([
            # Installation phase (2027H1 - 2032H2, steps 1..12): data-wall & queue friction
            [
                [0.988, 0.010, 0.002],
                [0.015, 0.975, 0.010],
                [0.003, 0.013, 0.984],
            ],
            # Post-bottleneck deployment phase (2033H1 - 2037H2, steps 13..22): hardware queue relief
            [
                [0.985, 0.012, 0.003],
                [0.005, 0.981, 0.014],
                [0.001, 0.008, 0.991],
            ],
        ], dtype=np.float64)


# ---------------------------------------------------------------------------
# 3. Core Tracked Bilateral State Variables (42 Variables across Global + L1..L6)
# ---------------------------------------------------------------------------
TRACKED_VARS: List[str] = [
    # Global Macro & Regime Background (6)
    "regime_S_pct",                      # 1. Global R_S stagnation regime occupancy (%)
    "regime_L_pct",                      # 2. Global R_L linear regime occupancy (%)
    "regime_E_pct",                      # 3. Global R_E exponential regime occupancy (%)
    "global_gdp_growth_pct",             # 4. Global real GDP annual growth rate (%/yr, aligned V2)
    "global_labor_share_pct",            # 5. Global human labor income share s_L (%, aligned V2)
    "us_sovereign_debt_ratio_pct",       # 6. US taxable-base sovereign debt ratio d_B (%, double-wedge)
    # L1 Power & Compute Infrastructure (6)
    "us_eff_compute_mh100e",             # 7. US active grid-connected effective AI compute (M H100e)
    "cn_eff_compute_mh100e",             # 8. CN active effective AI compute (M H100e)
    "ratio_compute_us_cn",               # 9. US/CN effective compute ratio Ratio_Compute_US_CN(t)
    "us_ai_dc_power_twh",                # 10. US AI & data center electricity consumption (TWh/yr)
    "cn_ai_dc_power_twh",                # 11. CN AI & data center electricity consumption (TWh/yr)
    "ratio_dc_power_price_us_cn",        # 12. US/CN delivered AI cluster power price ratio (x)
    # L2 Semiconductor & Indigenization (6)
    "cn_new_compute_indigenization_pct", # 13. CN domestic share of newly deployed AI compute (%)
    "cn_adv_logic_equiv_yield_pct",      # 14. CN domestic advanced logic equivalent yield (%)
    "cn_wafer_cost_penalty_x",           # 15. CN good-die wafer cost penalty factor vs TSMC EUV (x)
    "cn_duvi_breakthrough_cum_pct",      # 16. CN domestic immersion DUVi HVM cumulative achievement (%)
    "cn_euv_breakthrough_cum_pct",       # 17. CN domestic EUV / 3D-photonic HVM cumulative achievement (%)
    "hbm_bandwidth_gap_ratio_us_cn",     # 18. US/CN flagship accelerator HBM bandwidth gap ratio (x)
    # L3 Foundation Models & Open-Weight Ecosystem (5)
    "us_frontier_cap_oom",               # 19. US closed frontier model capability (OOM over 2026H2)
    "cn_frontier_cap_oom",               # 20. CN frontier model capability (OOM over 2026H2)
    "lag_months_cn_us",                  # 21. CN-behind-US frontier model lag Lag_Months_CN_US(t) (months)
    "cn_open_token_global_share_pct",    # 22. CN share of global 3rd-party open-weight/routed tokens (%)
    "foundation_api_gross_margin_pct",   # 23. Global foundation model standard API gross margin (%)
    # L4 Cloud Monetization & Industrial Diffusion (4)
    "us_ai_arr_usd_b",                   # 24. US AI software & Agent annualized recurring revenue ($B/yr)
    "us_hyperscaler_fcf_roi_pct",        # 25. US Top-5 hyperscaler AI FCF depreciation-coverage ROI (%)
    "cn_mfg_ai_embed_pct",               # 26. CN manufacturing core-workflow deep AI embedding rate (%)
    "cn_broad_ai_va_usd_b",              # 27. CN economy-wide broad AI value-added ($B/yr)
    # L5 Embodied AI & Physical Manufacturing (7)
    "cn_embodied_annual_ship_10k",       # 28. CN humanoid/embodied industrial robot annual shipments (10k/yr)
    "cn_embodied_stock_10k",             # 29. CN humanoid/embodied industrial robot active stock (10k units)
    "us_embodied_annual_ship_10k",       # 30. US humanoid/embodied industrial robot annual shipments (10k/yr)
    "us_embodied_stock_10k",             # 31. US humanoid/embodied industrial robot active stock (10k units)
    "cn_humanoid_bom_usd_k",             # 32. CN full-size industrial humanoid BOM cost ($k/unit)
    "us_humanoid_bom_usd_k",             # 33. US de-sinicized full-size humanoid BOM cost ($k/unit)
    "cn_global_embodied_supply_share_pct", # 34. CN global embodied robotics supply-chain share (%)
    # L6 Geopolitics, Swing Markets & National AI Power Index (8)
    "third_mkt_us_only_pct",             # 35. Third-market digital infra: US-Stack Exclusive share (%)
    "third_mkt_cn_only_pct",             # 36. Third-market digital infra: CN-Stack Exclusive share (%)
    "third_mkt_multihoming_pct",         # 37. Third-market digital infra: Dual-Stack Multi-Homing share (%)
    "sanction_taiwan_shock_cum_pct",     # 38. Cumulative Taiwan quarantine / full secondary sanction shock (%)
    "us_ai_power_cognitive_idx",         # 39. US 6-Layer Comprehensive AI Power Index (Cognitive-Cloud, US26=100)
    "cn_ai_power_cognitive_idx",         # 40. CN 6-Layer Comprehensive AI Power Index (Cognitive-Cloud, US26=100)
    "us_ai_power_physical_idx",          # 41. US 6-Layer Comprehensive AI Power Index (Physical-Embodied, US26=100)
    "cn_ai_power_physical_idx",          # 42. CN 6-Layer Comprehensive AI Power Index (Physical-Embodied, US26=100)
]

VAR_METADATA: Dict[str, Tuple[str, str, str]] = {
    "regime_S_pct": ("Global", "停滞模态 R_S 边际占有率", "%"),
    "regime_L_pct": ("Global", "线性模态 R_L 边际占有率", "%"),
    "regime_E_pct": ("Global", "指数模态 R_E 边际占有率", "%"),
    "global_gdp_growth_pct": ("Global", "全球实际 GDP 年化增速", "%/yr"),
    "global_labor_share_pct": ("Global", "全球人类劳动收入份额 s_L", "%"),
    "us_sovereign_debt_ratio_pct": ("Global/L6", "美国可征税基计主权债比 d_B (双楔压力)", "%"),
    "us_eff_compute_mh100e": ("L1", "美国在役有效并网 AI 算力", "M H100e"),
    "cn_eff_compute_mh100e": ("L1", "中国在役有效 AI 算力 (存量折旧+国产超节点)", "M H100e"),
    "ratio_compute_us_cn": ("L1", "美中在役有效算力比 Ratio_Compute_US_CN", "x (US:CN)"),
    "us_ai_dc_power_twh": ("L1", "美国 AI 与数据中心年化耗电量", "TWh/yr"),
    "cn_ai_dc_power_twh": ("L1", "中国 AI 与数据中心年化耗电量", "TWh/yr"),
    "ratio_dc_power_price_us_cn": ("L1", "美中 AI 集群到位度电成本比", "x (US:CN)"),
    "cn_new_compute_indigenization_pct": ("L2", "中国境内新增 AI 算力国产化率", "%"),
    "cn_adv_logic_equiv_yield_pct": ("L2", "国产先进逻辑等效综合良率", "%"),
    "cn_wafer_cost_penalty_x": ("L2", "国产完好裸片晶圆成本惩罚系数", "x vs TSMC"),
    "cn_duvi_breakthrough_cum_pct": ("L2", "国产浸没式 DUVi 规模量产累计达成率", "%"),
    "cn_euv_breakthrough_cum_pct": ("L2", "国产 EUV / 3D硅光量产突破累计达成率", "%"),
    "hbm_bandwidth_gap_ratio_us_cn": ("L2", "美中旗舰卡单卡有效 HBM 带宽代差比", "x (US:CN)"),
    "us_frontier_cap_oom": ("L3", "美国前沿闭源模型能力", "OOM vs 2026H2"),
    "cn_frontier_cap_oom": ("L3", "中国前沿模型能力", "OOM vs 2026H2"),
    "lag_months_cn_us": ("L3", "中美前沿模型能力滞后月数 Lag_Months_CN_US", "months"),
    "cn_open_token_global_share_pct": ("L3", "全球第三方开源权重与路由 Token 中系占比", "%"),
    "foundation_api_gross_margin_pct": ("L3", "全球基础模型标准 API 平均毛利率", "%"),
    "us_ai_arr_usd_b": ("L4", "美国 AI 软件与 Agent 年度经常性收入 (ARR)", "$B/yr"),
    "us_hyperscaler_fcf_roi_pct": ("L4", "美国五大云商算力自由现金流折旧覆盖回报率", "% (100=盈亏平衡)"),
    "cn_mfg_ai_embed_pct": ("L4", "中国工业制造业核心流程 AI 深度嵌入率", "%"),
    "cn_broad_ai_va_usd_b": ("L4", "中国全社会广义 AI 产业增加值", "$B/yr"),
    "cn_embodied_annual_ship_10k": ("L5", "中国人形/具身工业机器人年度出货量", "万台/yr"),
    "cn_embodied_stock_10k": ("L5", "中国人形/具身工业机器人累计在役存量", "万台"),
    "us_embodied_annual_ship_10k": ("L5", "美国人形/具身工业机器人年度出货量", "万台/yr"),
    "us_embodied_stock_10k": ("L5", "美国人形/具身工业机器人累计在役存量", "万台"),
    "cn_humanoid_bom_usd_k": ("L5", "中国本土供应链全尺寸人形机 BOM 成本", "$k/台"),
    "us_humanoid_bom_usd_k": ("L5", "美国去中国化供应链全尺寸人形机 BOM 成本", "$k/台"),
    "cn_global_embodied_supply_share_pct": ("L5", "全球具身机器人中国供应链与制造份额", "%"),
    "third_mkt_us_only_pct": ("L6", "第三方摇摆市场数字基建“美栈独享”份额", "%"),
    "third_mkt_cn_only_pct": ("L6", "第三方摇摆市场数字基建“中栈独享”份额", "%"),
    "third_mkt_multihoming_pct": ("L6", "第三方摇摆市场数字基建“双栈多归属”份额", "%"),
    "sanction_taiwan_shock_cum_pct": ("L6", "台海检疫封锁或全面次级制裁断链累计触发率", "%"),
    "us_ai_power_cognitive_idx": ("L6", "美国六层综合 AI 国力指数（认知云权重口径）", "US_2026H2=100"),
    "cn_ai_power_cognitive_idx": ("L6", "中国六层综合 AI 国力指数（认知云权重口径）", "US_2026H2=100"),
    "us_ai_power_physical_idx": ("L6", "美国六层综合 AI 国力指数（物理具身权重口径）", "US_2026H2=100"),
    "cn_ai_power_physical_idx": ("L6", "中国六层综合 AI 国力指数（物理具身权重口径）", "US_2026H2=100"),
}

PHASE_NAMES: Dict[str, str] = {
    "Phase1_US_Compute_RSI_Hegemony": "相区 I：美先破壁与认知算力单极领跑（算力保护伞 / RSI 曼哈顿 2.0）",
    "Phase2_CN_Open_Physical_Overtake": "相区 II：中先破壁与开源—绿电—具身综合反超（光刻突围 + 美股折旧出清）",
    "Phase3_G2_Bifurcated_CoHegemony": "相区 III：G2“美硅脑云端—中硅躯制造与双栈基建”双轨分治均衡（中心主航道）",
    "Phase4_Decoupling_Silicon_Shock": "相区 IV：全面次级制裁—重稀土断供与台海晶圆检疫断链互损休克",
}


class USChinaCompetitionModel:
    """
    Vectorized Semi-Annual Coupled Stochastic Dynamics Engine (2026H2 - 2037H2, 23 snapshots).
    """

    def __init__(self) -> None:
        self.shocks = USChinaShockEngine()

    def simulate(
        self,
        n_traj: int,
        rng: np.random.Generator,
        regime_mode: str = "mixture",
    ) -> Dict[str, Any]:
        N = n_traj
        T = N_STEPS  # 23

        # 1. Sample 48 correlated static trajectory priors (UC01..UC48 with COR-01..16)
        uc, z_corr = sample_correlated_uc_priors(N, rng)

        # 2. Initialize Global Regime R_t in {0: R_S, 1: R_L, 2: R_E}
        if regime_mode == "mixture":
            w_init = rng.dirichlet(self.shocks.dirichlet_alpha, size=N)  # mean (0.2472, 0.4542, 0.2986)
            u0 = rng.random(N)
            regime = np.where(
                u0 < w_init[:, 0],
                0,
                np.where(u0 < w_init[:, 0] + w_init[:, 1], 1, 2),
            ).astype(np.int8)
        elif regime_mode == "R_S":
            regime = np.zeros(N, dtype=np.int8)
        elif regime_mode == "R_L":
            regime = np.ones(N, dtype=np.int8)
        elif regime_mode == "R_E":
            regime = np.full(N, 2, dtype=np.int8)
        else:
            raise ValueError(f"Unknown regime_mode: {regime_mode}")

        state: Dict[str, np.ndarray] = {
            v: np.zeros((N, T), dtype=np.float64) for v in TRACKED_VARS
        }

        ever_fired = np.zeros((N, N_SHOCKS), dtype=bool)
        fired_history = np.zeros((N, T, N_SHOCKS), dtype=bool)
        first_fire_step = np.full((N, N_SHOCKS), -1, dtype=np.int16)
        hawkes_pool = np.zeros((N, N_SHOCKS), dtype=np.float64)

        tw_severe_rupture = np.zeros(N, dtype=bool)
        tw_active_timer = np.zeros(N, dtype=np.float64)
        capex_crunch_timer = np.zeros(N, dtype=np.float64)
        grid_moratorium_timer = np.zeros(N, dtype=np.float64)

        # --- Extract & initialize 2026H2 (s = 0) baseline priors ---
        k_us = uc["UC09_us_compute_stock_2026"].copy()       # P50 = 32.52 M H100e
        k_cn_tot = uc["UC10_cn_compute_stock_2026"].copy()   # P50 = 4.27 M H100e
        k_cn_leg = k_cn_tot * 0.55
        k_cn_dom = k_cn_tot * 0.45

        p_elec_cn_base = uc["UC03_cn_ai_dc_power_price"]     # [0.042, 0.052, 0.068]
        p_elec_us_base = uc["UC04_us_ai_dc_power_price"]     # [0.085, 0.105, 0.135]
        p_elec_cn = 0.45 * 0.055 + 0.55 * p_elec_cn_base
        p_elec_us = 0.45 * 0.098 + 0.55 * p_elec_us_base

        q_months_us_0 = uc["UC05_us_grid_queue_months"]      # [42, 56, 74] (2026 actual 60.8)
        q_months_cn_0 = uc["UC06_cn_grid_connect_months"]    # [11, 15, 21]

        # AI & Data Center electricity consumption (TWh/yr): 2026H2 Global=520 (US ~215, CN ~138)
        dc_twh_us = np.clip(k_us * (215.0 / 32.52), 198.0, 234.0)
        dc_twh_cn = np.clip(k_cn_tot * (138.0 / 4.27), 115.0, 165.0)
        # Energized grid + BTM power supply envelope (TWh/yr)
        p_avail_twh_us = dc_twh_us.copy()
        p_avail_twh_cn = dc_twh_cn * 1.25  # CN starts with UHV green-power surplus
        k_wafer_us = k_us.copy()

        # L2 Lithography, Yield, Cost & Energy Penalty, HBM
        yield_base_prior = uc["UC11_smic_adv_yield_7nm_5nm"]
        cn_yield = np.clip(0.42 + 0.35 * (yield_base_prior - 0.48), 0.28, 0.56)
        cost_pen = uc["UC12_cn_fab_cost_penalty"].copy()
        energy_pen = uc["UC13_cn_chip_energy_penalty"].copy()
        t_duvi_base = uc["UC14_cn_duvi_hvm_year"].copy()
        t_euv_base = uc["UC15_cn_euv_hvm_year"].copy()
        hbm_share_2030 = uc["UC16_cxmt_hbm_domestic_share"]

        duvi_done = np.zeros(N, dtype=bool)
        euv_done = np.zeros(N, dtype=bool)
        cn_indig_new = np.clip(0.66 + 0.04 * z_corr[:, UC_INDEX["UC11_smic_adv_yield_7nm_5nm"]], 0.56, 0.75)
        hbm_gap = np.clip(3.20 - 0.45 * (hbm_share_2030 - 0.60), 2.50, 4.20)

        # L3 Models & Open Ecosystem
        us_oom = np.zeros(N, dtype=np.float64)
        lag_mo = uc["UC17_cn_frontier_lag_months_2026"].copy()  # [3.8, 5.5, 7.5]
        cn_oom = -lag_mo / 12.0 * 0.17
        open_tok_share = np.clip(0.60 + 0.35 * (uc["UC20_cn_open_weight_global_share"] - 0.62), 0.50, 0.70)
        api_margin = np.clip(0.70 - 0.12 * (uc["UC21_open_api_price_deflation"] - 0.38), 0.62, 0.77)

        # L4 Monetization, Hyperscaler FCF ROI & Industrial Diffusion
        us_arr = uc["UC25_us_model_arr_2026"].copy()            # [68, 85, 110] $B
        cn_arr = uc["UC26_cn_model_arr_2026"].copy()            # [8.5, 10.7, 14] $B
        us_capex_rate = uc["UC41_us_hyperscaler_capex_2026"].copy()
        k_capex_us = us_capex_rate * 1.22                       # ~$950B active depreciable AI base at 2026H2
        pi_internal_us = np.full(N, 198.0, dtype=np.float64)    # internal search/ads/cloud uplift ($B/yr)
        req_return_us = 0.33 * k_capex_us
        fcf_roi_us = 100.0 * (pi_internal_us + us_arr * api_margin) / np.maximum(req_return_us, 1.0)

        cn_mfg_embed = np.clip(0.259 + 0.02 * rng.standard_normal(N), 0.21, 0.31)
        cn_broad_va = cn_arr + 81.3 * (cn_mfg_embed / 0.259)

        # L5 Embodied Robotics & BOM
        cn_bom = uc["UC34_cn_humanoid_bom_2026"] / 1000.0       # $46k
        us_bom = uc["UC35_us_humanoid_bom_desinicized"] / 1000.0 # $131k
        lr_hum = uc["UC36_humanoid_lr_hardware"]                # [0.15, 0.20, 0.25]
        b_wright = -np.log2(1.0 - lr_hum)                       # ~0.322

        cn_ship = np.clip(37.2 * (46.0 / cn_bom) ** 0.25, 31.0, 44.0)
        us_ship = np.clip(4.2 * (131.0 / us_bom) ** 0.25, 3.3, 5.3)
        cn_stock = np.full(N, 238.0, dtype=np.float64)
        us_stock = np.full(N, 44.5, dtype=np.float64)
        cum_hum_cn = np.full(N, 5.5, dtype=np.float64)
        cum_hum_us = np.full(N, 0.85, dtype=np.float64)
        cn_bom_0 = cn_bom.copy()
        us_bom_0 = us_bom.copy()

        cn_supply_share = np.clip(
            100.0 * (0.45 * uc["UC33_cn_ndfeb_magnet_share"] + 0.55 * uc["UC37_cn_humanoid_global_share"]),
            72.0,
            91.0,
        )

        # L6 Third-Market Tri-Partition & Global Macro V2 Anchors
        tm_multi = np.clip(0.55 + 0.30 * (uc["UC31_third_mkt_multihoming_share"] - 0.60), 0.44, 0.66)
        rem_tm = 1.0 - tm_multi
        tm_us = rem_tm * (33.0 / 45.0)
        tm_cn = rem_tm - tm_us

        g_gdp = np.full(N, 3.34, dtype=np.float64)
        s_L_glob = np.full(N, 52.80, dtype=np.float64)
        d_B_us = np.full(N, 100.60, dtype=np.float64)

        def _compute_power_indices(
            k_u: np.ndarray, k_c: np.ndarray,
            dc_u: np.ndarray, dc_c: np.ndarray,
            pe_u: np.ndarray, pe_c: np.ndarray,
            oom_u: np.ndarray, oom_c: np.ndarray,
            arr_u: np.ndarray, va_c: np.ndarray,
            emb_c: np.ndarray,
            stk_u: np.ndarray, stk_c: np.ndarray,
            open_c: np.ndarray, yld_c: np.ndarray,
        ) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
            # 6-Layer sub-indices (calibrated to reflect 2026 baseline asymmetries & 10-year scaling)
            l1_us = 100.0 * ((dc_u / 215.0) ** 0.45) * ((0.098 / np.maximum(pe_u, 0.02)) ** 0.30)
            l1_cn = 100.0 * ((dc_c / 215.0) ** 0.45) * ((0.098 / np.maximum(pe_c, 0.02)) ** 0.30) * 1.28

            l2_us = 100.0 * ((k_u / 32.52) ** 0.30)
            l2_cn = 100.0 * ((k_c / 32.52) ** 0.30) * (0.76 + 0.34 * yld_c)

            l3_us = 100.0 * (10.0 ** (0.42 * oom_u))
            l3_cn = 100.0 * (10.0 ** (0.42 * oom_c)) * (0.88 + 0.22 * open_c)

            l4_us = 100.0 * ((arr_u / 85.0) ** 0.36)
            l4_cn = 100.0 * ((va_c / 85.0) ** 0.34) * (0.68 + 0.45 * emb_c)

            l5_us = 100.0 * ((stk_u / 44.5) ** 0.36)
            l5_cn = 100.0 * ((stk_c / 44.5) ** 0.36) * 0.85

            l6_us = 100.0 * np.clip(1.06 - 0.003 * np.maximum(d_B_us - 100.6, 0.0), 0.70, 1.12)
            l6_cn = 100.0 * (0.80 + 0.26 * uc["UC46_cn_top_talent_retention"])

            # Metric A: Cognitive-Cloud Weighted (L2 0.30, L3 0.34, L4 0.22, L1 0.05, L5 0.03, L6 0.06)
            raw_cog_us = 0.05 * l1_us + 0.30 * l2_us + 0.34 * l3_us + 0.22 * l4_us + 0.03 * l5_us + 0.06 * l6_us
            raw_cog_cn = 0.05 * l1_cn + 0.30 * l2_cn + 0.34 * l3_cn + 0.22 * l4_cn + 0.03 * l5_cn + 0.06 * l6_cn

            # Metric B: Physical-Embodied Weighted (L1 0.24, L5 0.28, L4 0.18, L3 0.12, L2 0.12, L6 0.06)
            raw_phy_us = 0.24 * l1_us + 0.12 * l2_us + 0.12 * l3_us + 0.18 * l4_us + 0.28 * l5_us + 0.06 * l6_us
            raw_phy_cn = 0.24 * l1_cn + 0.12 * l2_cn + 0.12 * l3_cn + 0.18 * l4_cn + 0.28 * l5_cn + 0.06 * l6_cn

            return raw_cog_us, raw_cog_cn, raw_phy_us, raw_phy_cn

        c_us0, c_cn0, p_us0, p_cn0 = _compute_power_indices(
            k_us, k_cn_tot, dc_twh_us, dc_twh_cn, p_elec_us, p_elec_cn,
            us_oom, cn_oom, us_arr, cn_broad_va, cn_mfg_embed,
            us_stock, cn_stock, open_tok_share, cn_yield,
        )
        cog_norm = float(np.mean(c_us0)) / 100.0
        phy_norm = float(np.mean(p_us0)) / 100.0

        def _record_step(s_idx: int, cog_u: np.ndarray, cog_c: np.ndarray, phy_u: np.ndarray, phy_c: np.ndarray) -> None:
            state["regime_S_pct"][:, s_idx] = 100.0 * (regime == 0)
            state["regime_L_pct"][:, s_idx] = 100.0 * (regime == 1)
            state["regime_E_pct"][:, s_idx] = 100.0 * (regime == 2)
            state["global_gdp_growth_pct"][:, s_idx] = g_gdp
            state["global_labor_share_pct"][:, s_idx] = s_L_glob
            state["us_sovereign_debt_ratio_pct"][:, s_idx] = d_B_us

            state["us_eff_compute_mh100e"][:, s_idx] = k_us
            state["cn_eff_compute_mh100e"][:, s_idx] = k_cn_tot
            state["ratio_compute_us_cn"][:, s_idx] = k_us / np.maximum(k_cn_tot, 0.05)
            state["us_ai_dc_power_twh"][:, s_idx] = dc_twh_us
            state["cn_ai_dc_power_twh"][:, s_idx] = dc_twh_cn
            state["ratio_dc_power_price_us_cn"][:, s_idx] = p_elec_us / np.maximum(p_elec_cn, 0.01)

            state["cn_new_compute_indigenization_pct"][:, s_idx] = 100.0 * cn_indig_new
            state["cn_adv_logic_equiv_yield_pct"][:, s_idx] = 100.0 * cn_yield
            state["cn_wafer_cost_penalty_x"][:, s_idx] = cost_pen
            state["cn_duvi_breakthrough_cum_pct"][:, s_idx] = 100.0 * duvi_done.astype(np.float64)
            state["cn_euv_breakthrough_cum_pct"][:, s_idx] = 100.0 * euv_done.astype(np.float64)
            state["hbm_bandwidth_gap_ratio_us_cn"][:, s_idx] = hbm_gap

            state["us_frontier_cap_oom"][:, s_idx] = us_oom
            state["cn_frontier_cap_oom"][:, s_idx] = cn_oom
            state["lag_months_cn_us"][:, s_idx] = lag_mo
            state["cn_open_token_global_share_pct"][:, s_idx] = 100.0 * open_tok_share
            state["foundation_api_gross_margin_pct"][:, s_idx] = 100.0 * api_margin

            state["us_ai_arr_usd_b"][:, s_idx] = us_arr
            state["us_hyperscaler_fcf_roi_pct"][:, s_idx] = fcf_roi_us
            state["cn_mfg_ai_embed_pct"][:, s_idx] = 100.0 * cn_mfg_embed
            state["cn_broad_ai_va_usd_b"][:, s_idx] = cn_broad_va

            state["cn_embodied_annual_ship_10k"][:, s_idx] = cn_ship
            state["cn_embodied_stock_10k"][:, s_idx] = cn_stock
            state["us_embodied_annual_ship_10k"][:, s_idx] = us_ship
            state["us_embodied_stock_10k"][:, s_idx] = us_stock
            state["cn_humanoid_bom_usd_k"][:, s_idx] = cn_bom
            state["us_humanoid_bom_usd_k"][:, s_idx] = us_bom
            state["cn_global_embodied_supply_share_pct"][:, s_idx] = cn_supply_share

            state["third_mkt_us_only_pct"][:, s_idx] = 100.0 * tm_us
            state["third_mkt_cn_only_pct"][:, s_idx] = 100.0 * tm_cn
            state["third_mkt_multihoming_pct"][:, s_idx] = 100.0 * tm_multi
            shock_3_4 = ever_fired[:, SHOCK_IDX["BS-UC3"]] | ever_fired[:, SHOCK_IDX["BS-UC4"]]
            state["sanction_taiwan_shock_cum_pct"][:, s_idx] = 100.0 * shock_3_4.astype(np.float64)

            state["us_ai_power_cognitive_idx"][:, s_idx] = cog_u / cog_norm
            state["cn_ai_power_cognitive_idx"][:, s_idx] = cog_c / cog_norm
            state["us_ai_power_physical_idx"][:, s_idx] = phy_u / phy_norm
            state["cn_ai_power_physical_idx"][:, s_idx] = phy_c / phy_norm

        _record_step(0, c_us0, c_cn0, p_us0, p_cn0)

        # -------------------------------------------------------------------
        # 4. Main Semi-Annual Coupled Evolution Loop: s = 1..22 (2027H1..2037H2)
        # -------------------------------------------------------------------
        idx_gr1 = SHOCK_IDX["GR-UC1"]
        idx_gr2 = SHOCK_IDX["GR-UC2"]
        idx_gr3 = SHOCK_IDX["GR-UC3"]
        idx_gr4 = SHOCK_IDX["GR-UC4"]
        idx_gr5 = SHOCK_IDX["GR-UC5"]
        idx_gr6 = SHOCK_IDX["GR-UC6"]
        idx_bs1 = SHOCK_IDX["BS-UC1"]
        idx_bs2 = SHOCK_IDX["BS-UC2"]
        idx_bs3 = SHOCK_IDX["BS-UC3"]
        idx_bs4 = SHOCK_IDX["BS-UC4"]
        idx_bs5 = SHOCK_IDX["BS-UC5"]
        idx_bs6 = SHOCK_IDX["BS-UC6"]

        for s in range(1, T):
            t_mid = float(PERIOD_MID_YEARS[s])
            t_end = float(PERIOD_END_YEARS[s])
            win_idx = 0 if s <= 6 else (1 if s <= 12 else 2)

            is_S = (regime == 0)
            is_L = (regime == 1)
            is_E = (regime == 2)

            # --- A. Hawkes-Markov 12-Shock Step ---
            mu_step = self.shocks.mu_yr[:, win_idx][None, :] * DT
            m_reg = self.shocks.mult_sle[:, regime].T
            inhib = np.exp(ever_fired.astype(np.float64) @ self.shocks.log_gamma)
            c_reg = self.shocks.c_regime[regime][:, None]

            lam_dt = mu_step * m_reg * inhib + c_reg * hawkes_pool
            p_fire = 1.0 - np.exp(-np.maximum(lam_dt, 0.0))
            newly_fired = (~ever_fired) & (rng.random((N, N_SHOCKS)) < p_fire)

            ever_fired |= newly_fired
            fired_history[:, s, :] = newly_fired
            for j in range(N_SHOCKS):
                mask_new_j = newly_fired[:, j] & (first_fire_step[:, j] < 0)
                if np.any(mask_new_j):
                    first_fire_step[mask_new_j, j] = s

            hawkes_pool = hawkes_pool * self.shocks.decay_half + (
                newly_fired.astype(np.float64) @ self.shocks.alpha_int_step.T
            )

            if np.any(newly_fired[:, idx_gr1]):
                capex_crunch_timer = np.where(newly_fired[:, idx_gr1], 2.0, capex_crunch_timer)
            if np.any(newly_fired[:, idx_gr2]):
                grid_moratorium_timer = np.where(newly_fired[:, idx_gr2], 2.5, grid_moratorium_timer)
            if np.any(newly_fired[:, idx_bs4]):
                rup_draw = rng.random(N) < 0.32
                tw_severe_rupture |= (newly_fired[:, idx_bs4] & rup_draw)
                tw_active_timer = np.where(
                    newly_fired[:, idx_bs4],
                    np.where(rup_draw, 3.0, 1.0),
                    tw_active_timer,
                )

            if regime_mode == "mixture":
                for j in range(N_SHOCKS):
                    if not self.shocks.has_jump[j]:
                        continue
                    f_mask = newly_fired[:, j]
                    if not np.any(f_mask):
                        continue
                    jm = self.shocks.jump_mats[j]
                    cur_r = regime[f_mask]
                    probs = jm[cur_r]
                    u_j = rng.random(len(cur_r))
                    nxt_r = np.where(
                        u_j < probs[:, 0],
                        0,
                        np.where(u_j < probs[:, 0] + probs[:, 1], 1, 2),
                    ).astype(np.int8)
                    regime[f_mask] = nxt_r

                m_phase = 0 if s <= 12 else 1
                mr = self.shocks.m_resid_half[m_phase]
                probs_m = mr[regime]
                u_m = rng.random(N)
                regime = np.where(
                    u_m < probs_m[:, 0],
                    0,
                    np.where(u_m < probs_m[:, 0] + probs_m[:, 1], 1, 2),
                ).astype(np.int8)

                is_S = (regime == 0)
                is_L = (regime == 1)
                is_E = (regime == 2)

            # --- B. Global Macro Background (aligned with V2 regime_conditional_tables.md) ---
            perez_dip = -0.35 * np.exp(-0.5 * ((t_mid - 2031.8) / 1.8) ** 2)
            g_target = (
                np.where(is_S, 1.62 + 0.03 * (t_mid - 2027.0), np.where(is_L, 3.05 + 0.03 * (t_mid - 2027.0), 6.80 + 0.11 * (t_mid - 2027.0)))
                + perez_dip
                - np.where(tw_active_timer > 0, np.where(tw_severe_rupture, 3.8, 1.1), 0.0)
                - np.where(capex_crunch_timer > 1.0, 0.40, 0.0)
            )
            g_gdp = np.clip(0.45 * g_gdp + 0.55 * g_target + rng.normal(0.0, 0.42, size=N), -6.5, 13.5)

            ds_L_yr = np.where(is_S, -0.39, np.where(is_L, -0.43, -0.72))
            if t_mid < 2029.5:
                ds_L_yr *= 0.88
            s_L_glob = np.clip(s_L_glob + ds_L_yr * DT + rng.normal(0.0, 0.04, size=N), 41.0, 53.2)

            dd_B_yr = np.where(
                t_mid < 2030.8,
                np.where(is_S, -1.35, np.where(is_L, -0.85, +0.55)),
                np.where(is_S, -0.45, np.where(is_L, +0.65, +3.35)),
            )
            dd_B_yr += 8.5 * (uc["UC44_us_interest_rev_ratio_2033"] - 0.265)
            dd_B_yr += np.where(newly_fired[:, idx_bs4], np.where(tw_severe_rupture, 9.5, 3.2), 0.0)
            d_B_us = np.clip(d_B_us + dd_B_yr * DT + rng.normal(0.0, 0.35, size=N), 86.0, 168.0)

            # --- C. Layer 2: Semiconductor, Lithography, Yield, Cost Penalty & HBM ---
            t_duvi_eff = t_duvi_base + np.where(is_S, 0.4, np.where(is_E, -0.4, 0.0))
            t_euv_eff = (
                t_euv_base
                + np.where(is_S, 1.2, np.where(is_E, -1.1, 0.0))
                - np.where(ever_fired[:, idx_bs3], 0.45, 0.0)
                - np.where(ever_fired[:, idx_bs1], 1.65, 0.0)
            )
            duvi_done |= (t_mid >= t_duvi_eff)
            euv_done |= (t_mid >= t_euv_eff)

            yield_target = (
                yield_base_prior
                + np.where(is_S, -0.04, np.where(is_E, +0.06, 0.0))
                + np.where(duvi_done, 0.07, 0.0)
                + np.where(euv_done, 0.24, 0.0)
                - np.where(ever_fired[:, idx_gr3] & (~euv_done), 0.06, 0.0)
                - np.where(ever_fired[:, idx_bs3] & (~duvi_done), 0.07, 0.0)
            )
            yield_target = np.clip(yield_target, 0.26, 0.84)
            cn_yield = np.clip(cn_yield + 0.28 * (yield_target - cn_yield) + rng.normal(0.0, 0.008, size=N), 0.25, 0.85)

            if_euv_decay = np.where(euv_done, 0.18, np.where(duvi_done, 0.06, 0.025))
            cost_pen_floor = np.where(euv_done, 1.12, 1.65)
            cost_pen = cost_pen_floor + (cost_pen - cost_pen_floor) * np.exp(-if_euv_decay * DT)
            cost_pen = np.clip(cost_pen * (1.0 + np.where(newly_fired[:, idx_gr3] & (~euv_done), 0.08, 0.0)), 1.08, 3.85)

            eta_decay = np.where(euv_done, 0.16, 0.055)
            energy_pen = 1.28 + (energy_pen - 1.28) * np.exp(-eta_decay * DT)

            indig_asymp = np.where(ever_fired[:, idx_bs3] | ever_fired[:, idx_bs2], 0.992, 0.972)
            indig_speed = np.where(duvi_done | euv_done, 0.34, 0.23)
            cn_indig_new = np.clip(cn_indig_new + indig_speed * DT * (indig_asymp - cn_indig_new), 0.55, 0.995)

            hbm_target = (
                1.22
                + 1.35 * (1.0 - hbm_share_2030)
                + np.where(euv_done, -0.25, 0.32)
                + np.where(ever_fired[:, idx_gr3] & (~euv_done), 0.38, 0.0)
                - np.where(ever_fired[:, idx_bs5], 0.45, 0.0)
            )
            hbm_target = np.clip(hbm_target, 1.15, 3.80)
            hbm_gap = np.clip(hbm_gap + 0.48 * DT * (hbm_target - hbm_gap) + rng.normal(0.0, 0.03, size=N), 1.12, 4.30)

            # --- D. Layer 1 & 2 Coupled Dual Leontief Compute & Power Dynamics ---
            # Power prices ($/kWh)
            us_price_mult = np.where(is_S, 0.94, np.where(is_L, 1.01, 1.18))
            us_price_target = (
                p_elec_us_base
                * us_price_mult
                * np.where(grid_moratorium_timer > 0, 1.16, 1.0)
                * (1.0 + 0.008 * (t_mid - 2027.0))
            )
            p_elec_us = np.clip(0.75 * p_elec_us + 0.25 * us_price_target, 0.068, 0.210)
            cn_price_target = p_elec_cn_base * (1.0 - 0.010 * (t_mid - 2027.0))
            p_elec_cn = np.clip(0.80 * p_elec_cn + 0.20 * cn_price_target, 0.031, 0.082)

            # Energized AI DC Power Envelope Growth (TWh/yr):
            # Table 3.1 targets by 2037:
            #   US: 215 -> ~340 (S), ~560 (L), ~1,050 (E) TWh/yr (constrained in 2027-2031 by 60.8m grid queue!)
            #   CN: 138 -> ~390 (S), ~520 (L), ~780 (E) TWh/yr (fast 15m UHV green-power buildout!)
            q_us_eff = (
                q_months_us_0
                + np.where(is_E & (t_mid >= 2030.5), -14.0, 0.0)
                + np.where(grid_moratorium_timer > 0, 16.0, 0.0)
                - 2.6 * np.maximum(t_mid - 2031.5, 0.0)
            )
            q_us_eff = np.clip(q_us_eff, 22.0, 90.0)
            us_queue_drag = np.clip(54.0 / q_us_eff, 0.65, 1.35)

            g_pwr_us_yr = (
                np.where(is_S, 0.045, np.where(is_L, 0.091, 0.142))
                * us_queue_drag
                * (uc["UC08_us_clean_gas_add_gw"] / 82.0) ** 0.28
                * np.where(capex_crunch_timer > 0, 0.72, 1.0)
            )
            p_avail_twh_us = p_avail_twh_us * np.exp(g_pwr_us_yr * DT)

            g_pwr_cn_yr = (
                np.where(is_S, 0.095, np.where(is_L, 0.122, 0.156))
                * np.clip(15.0 / q_months_cn_0, 0.82, 1.22)
                * (uc["UC07_cn_clean_nuclear_add_gw"] / 320.0) ** 0.28
            )
            p_avail_twh_cn = p_avail_twh_cn * np.exp(g_pwr_cn_yr * DT)

            # Hardware generational compute-per-TWh density (M H100e per TWh/yr):
            # 2026H2 US: 32.52 / 215.0 = 0.15126 M H100e / TWh. Scales via Rubin -> A14 -> CFET/Photonics
            hw_density_rate_us = np.where(is_S, 0.135, np.where(is_L, 0.210, 0.285))
            eff_us = 0.15126 * np.exp(hw_density_rate_us * (t_end - 2027.0))

            # US Wafer-Side Available Compute Stock (Chip-Rich: grows ahead of energized grid during 2027-2031 queue!)
            k_power_cap_us = p_avail_twh_us * eff_us
            wafer_lead_mult = np.where(
                tw_active_timer > 0,
                np.where(tw_severe_rupture, 0.58, 0.88),
                np.where(capex_crunch_timer > 0, 0.90, 1.08 + 0.002 * np.maximum(q_us_eff - 45.0, 0.0)),
            )
            k_wafer_target_us = k_power_cap_us * wafer_lead_mult
            k_wafer_us = 0.35 * k_wafer_us * np.exp(hw_density_rate_us * DT) + 0.65 * k_wafer_target_us

            # US Leontief Active Compute = min(Wafer Stock, Energized Grid+BTM Power Cap)
            k_us = np.minimum(k_wafer_us, k_power_cap_us) * np.where(grid_moratorium_timer > 0, 0.94, 1.0)
            dc_twh_us = np.clip(k_us / np.maximum(eff_us, 1e-5), 185.0, p_avail_twh_us)

            # CN Lithography-Gated Chip Supply vs Abundant UHV Power Cap (Power-Rich, Chip-Poor!):
            dep_leg_half = 1.0 - (1.0 - 0.24) ** DT
            smug_add = np.where(ever_fired[:, idx_bs3] | ever_fired[:, idx_bs2], 0.03, 0.14) * DT
            k_cn_leg = k_cn_leg * (1.0 - dep_leg_half) + smug_add

            # CN fleet compute-per-TWh density: starts at 4.27/138 = 0.03094; rises with 950/CPO/DUVi/EUV
            # while reflecting fleet-average process & HBM MFU penalty vs TSMC leading edge
            fleet_mfu_gap = np.where(is_S, 1.72, np.where(is_L, 2.04, 2.40)) * np.where(euv_done, 0.85, 1.05)
            modern_blend = np.clip(1.0 - np.exp(-0.36 * (t_end - 2027.0)), 0.0, 0.94)
            eff_cn = (1.0 - modern_blend) * 0.03094 + modern_blend * (eff_us / np.maximum(energy_pen * fleet_mfu_gap, 1.35))
            k_power_cap_cn = p_avail_twh_cn * eff_cn

            # CN chip-supply utilization of available green-power envelope (gated by lithography yield & HBM bandwidth!)
            # Smoothly narrows Ratio_Compute_US_CN: 7.61 (2026H2) -> ~6.0 (2029H2) -> ~4.2 (2032H2) -> ~2.8 (2037H2)!
            chip_gate_cn = (
                0.48
                + 0.42 * (cn_yield - 0.35)
                + np.where(duvi_done, 0.08, 0.0)
                + np.where(euv_done, 0.18, 0.0)
                - 0.06 * np.maximum(hbm_gap - 1.8, 0.0)
                + np.where(capex_crunch_timer > 0, 0.07, 0.0) * (uc["UC45_cn_state_patient_fund_flow"] / 65.0) ** 0.25
                - np.where(is_E & (~euv_done), 0.10, 0.0)
                + np.where(is_S, 0.09, 0.0)
            )
            chip_gate_cn = np.clip(chip_gate_cn, 0.28, 0.95)
            j_prog = 1.0 - np.exp(-0.36 * (t_end - 2027.0))
            k_chip_target_cn = (
                (1.0 - j_prog) * (k_cn_leg + 1.92 * np.exp(0.50 * (t_end - 2027.0)))
                + j_prog * (k_cn_leg + k_power_cap_cn * chip_gate_cn)
            )
            k_chip_cn = np.maximum(k_cn_leg + 0.5, k_chip_target_cn) * np.where(
                tw_active_timer > 0, np.where(tw_severe_rupture, 0.80, 0.93), 1.0
            )

            # CN Leontief Active Compute = min(Chip Supply, UHV Grid Power Cap)
            k_cn_tot = np.minimum(k_chip_cn, k_power_cap_cn)
            dc_twh_cn = np.clip(
                0.50 * (k_cn_tot / np.maximum(eff_cn, 1e-5)) + 0.50 * (p_avail_twh_cn / 1.25),
                120.0,
                p_avail_twh_cn,
            )

            # --- E. Layer 3: Frontier Model Capabilities (OOM), Lag Months & Open-Weight Deflation ---
            s_ceil = 0.84 + 0.05 * z_corr[:, UC_INDEX["UC23_data_wall_exhaust_year"]]
            d_oom_S = np.maximum(0.32 * (s_ceil - us_oom), 0.008) * DT
            d_oom_L = (0.074 + 0.005 * np.log(np.maximum(k_us / 32.52, 0.8))) * DT
            rsi_boost = np.where(ever_fired[:, idx_bs2], 1.38, 1.0) * np.clip(uc["UC22_us_rsi_accel_mult"] / 2.1, 0.8, 1.7)
            d_oom_E = (0.145 + 0.024 * np.minimum(rsi_boost, 1.85)) * DT

            d_oom_us = np.where(is_S, d_oom_S, np.where(is_L, d_oom_L, d_oom_E))
            if np.any(newly_fired[:, idx_bs5]):
                d_oom_us += np.where(newly_fired[:, idx_bs5], 0.12, 0.0)
            if np.any(tw_severe_rupture & (tw_active_timer > 0)):
                d_oom_us *= np.where(tw_severe_rupture & (tw_active_timer > 0), 0.55, 1.0)
            us_oom = us_oom + d_oom_us

            # CN-US Frontier Lag Months (Lag_Months_CN_US):
            # Calibrated to §8.1 & Table 3.1:
            #   2026H2: 5.5m -> 2032H2: ~6.2m -> 2037H2: Pure S ~1.5m, Pure L ~5.6m, Pure E ~19-23m!
            comp_ratio = k_us / np.maximum(k_cn_tot, 0.1)
            lag_scale_prior = np.clip(uc["UC18_cn_frontier_lag_2032"] / 6.5, 0.55, 1.80)
            lag_target_S = np.clip(1.35 + 3.8 * np.exp(-0.42 * np.maximum(t_mid - 2028.0, 0.0)), 0.8, 5.8)
            lag_target_L = (5.4 + 1.35 * np.log(np.maximum(comp_ratio / 2.85, 0.5))) * (0.78 + 0.22 * lag_scale_prior)
            lag_target_E = (
                (15.5 + 3.8 * np.log(np.maximum(comp_ratio / 3.5, 0.6)))
                * (0.72 + 0.28 * lag_scale_prior)
                + np.where(ever_fired[:, idx_bs2], 7.5, 0.0)
            )
            lag_target = np.where(is_S, lag_target_S, np.where(is_L, lag_target_L, lag_target_E))
            lag_target *= np.where(euv_done, 0.82, 1.0) * np.where(ever_fired[:, idx_bs5], 0.55, 1.0)
            lag_target *= np.where(ever_fired[:, idx_gr3] & (~euv_done), 1.14, 1.0)
            lag_mo = np.clip(lag_mo + 0.34 * (lag_target - lag_mo) + rng.normal(0.0, 0.22, size=N), 0.5, 42.0)

            # Exact continuous time-delay interpolation: C_CN(t_s) = C_US(t_s - Lag_Months(t_s)/12)
            state["us_frontier_cap_oom"][:, s] = us_oom
            s_back = s - (lag_mo / 6.0)
            idx_n = np.arange(N)
            idx_lo = np.clip(np.floor(s_back).astype(np.int32), 0, s - 1)
            frac = s_back - idx_lo
            us_hist_lo = state["us_frontier_cap_oom"][idx_n, idx_lo]
            us_hist_hi = state["us_frontier_cap_oom"][idx_n, idx_lo + 1]
            interp_oom = np.where(
                s_back >= 0.0,
                us_hist_lo + frac * (us_hist_hi - us_hist_lo),
                s_back * 0.085,  # pre-2026H2 slope (0.17 OOM/yr = 0.085 OOM/half-year)
            )
            cn_oom = np.minimum(np.maximum(cn_oom, interp_oom), us_oom - 0.005)

            # Global 3rd-party Open-Weight / Routed Token CN Share (%)
            open_target = (
                np.where(is_S, 0.70, np.where(is_L, 0.63, 0.46))
                + 0.45 * (uc["UC20_cn_open_weight_global_share"] - 0.62)
                + np.where(ever_fired[:, idx_gr5], 0.035, 0.0)
                - np.where(ever_fired[:, idx_bs2], 0.08, 0.0)
                + np.where(ever_fired[:, idx_bs5], 0.05, 0.0)
            )
            open_tok_share = np.clip(
                open_tok_share + 0.28 * (open_target - open_tok_share) + rng.normal(0.0, 0.008, size=N),
                0.22,
                0.86,
            )

            # Foundation Model Standard API Gross Margin (%) -- Open-W Commoditization Squeeze!
            theta_rel = np.power(2.0, -lag_mo / np.where(is_S, 24.0, np.where(is_L, 14.0, 6.5)))
            margin_eq = (
                0.085
                + 0.72 * (1.0 - theta_rel) * (1.0 - 0.35 * open_tok_share)
                + np.where(is_E & ever_fired[:, idx_bs2], 0.22, 0.0)
                - np.where(ever_fired[:, idx_gr5], 0.055, 0.0)
            )
            defl_speed = np.clip(uc["UC21_open_api_price_deflation"], 0.20, 0.65)
            api_margin = np.clip(
                api_margin + defl_speed * DT * (margin_eq - api_margin) + rng.normal(0.0, 0.009, size=N),
                0.065,
                0.78,
            )

            # --- F. Layer 4: US Enterprise ARR, Hyperscaler FCF ROI Valley & CN Industrial AI ---
            cagr_us_reg = np.where(
                is_S,
                0.15 * (uc["UC27_us_ent_ai_arr_cagr"] / 36.0),
                np.where(
                    is_L,
                    0.32 * (uc["UC27_us_ent_ai_arr_cagr"] / 36.0),
                    0.56 * (uc["UC27_us_ent_ai_arr_cagr"] / 36.0),
                ),
            )
            arr_sat_damp = 1.0 / (1.0 + 0.0012 * us_arr)
            margin_drag = 0.74 + 0.42 * api_margin
            us_arr = us_arr * ((1.0 + np.clip(cagr_us_reg * arr_sat_damp * margin_drag, -0.05, 0.85)) ** DT)

            # 2029-2032 Depreciation Flood (Theorem 1.1: FCF coverage dips into ~55%-68% trough in 2029H2-2031H2, then recovers >100%)
            capex_growth_yr = np.where(
                t_mid <= 2029.5,
                np.where(is_S, 0.08, np.where(is_L, 0.15, 0.24)),
                np.where(is_S, -0.10, np.where(is_L, 0.02, 0.14)),
            )
            us_capex_flow = (
                us_capex_rate
                * np.exp(capex_growth_yr * (t_mid - 2027.0))
                * np.where(capex_crunch_timer > 0, 0.56, 1.0)
            )
            us_capex_flow = np.clip(us_capex_flow, 300.0, 2200.0)
            k_capex_us = k_capex_us * ((1.0 - 0.24) ** DT) + us_capex_flow * DT
            pi_internal_us = pi_internal_us * ((1.0 + np.where(is_S, 0.08, np.where(is_L, 0.135, 0.21))) ** DT)
            req_return_us = 0.33 * k_capex_us
            ai_cash_gen_us = pi_internal_us + us_arr * (0.34 + 0.66 * api_margin)
            fcf_roi_us = np.clip(100.0 * ai_cash_gen_us / np.maximum(req_return_us, 10.0), 32.0, 240.0)

            tau_cn_eff = uc["UC30_cn_mfg_diffusion_tau"] * np.where(is_S, 1.08, np.where(is_L, 1.00, 0.78))
            aging_push = np.where(ever_fired[:, idx_gr4], 1.28, 1.0) * (uc["UC39_cn_wap_annual_decline"] / 7.8) ** 0.25
            cn_mfg_asymp = np.where(is_S, 0.76, np.where(is_L, 0.84, 0.91))
            cn_mfg_embed = np.clip(
                cn_mfg_embed + (DT / np.maximum(tau_cn_eff, 4.0)) * aging_push * (cn_mfg_asymp - cn_mfg_embed),
                0.20,
                0.93,
            )

            cagr_cn_reg = np.where(
                is_S,
                0.24 * (uc["UC28_cn_ind_ai_value_cagr"] / 35.0),
                np.where(
                    is_L,
                    0.31 * (uc["UC28_cn_ind_ai_value_cagr"] / 35.0),
                    0.43 * (uc["UC28_cn_ind_ai_value_cagr"] / 35.0),
                ),
            )
            va_sat_damp = 1.0 / (1.0 + 0.0010 * cn_broad_va)
            cn_broad_va = cn_broad_va * ((1.0 + np.clip(cagr_cn_reg * va_sat_damp * (0.88 + 0.30 * cn_mfg_embed), 0.02, 0.75)) ** DT)

            # --- G. Layer 5: Embodied Robotics Shipments, Active Stock, Wright's Law BOM & Rare-Earth ---
            # Calibrated to §8.1 BOM trajectory:
            #   CN: $46k (2026) -> ~$26k (2029.5) -> ~$17k (2032.5) -> ~$14k (S) / ~$11k (L) / ~$8.5k (E) (2037)
            #   US: $131k (2026) -> ~$78k (2029.5) -> ~$49k (2032.5) -> ~$38k (S) / ~$29k (L) / ~$21k (E) (2037; x1.35 if BS-UC3)
            cn_bom_target = cn_bom_0 * np.power(np.maximum(cum_hum_cn / 5.5, 1.0), -0.92 * b_wright)
            cn_bom_target *= np.where(ever_fired[:, idx_bs3], 0.94, 1.0)
            cn_bom = np.clip(0.35 * cn_bom + 0.65 * cn_bom_target, 6.0, 58.0)

            re_shock_mult = np.where(ever_fired[:, idx_bs3], 1.35, 1.0)
            us_eff_scale = np.maximum((cum_hum_us + 0.28 * cum_hum_cn) / 2.39, 1.0)
            us_bom_target = us_bom_0 * np.power(us_eff_scale, -0.95 * b_wright) * re_shock_mult
            us_bom = np.clip(0.35 * us_bom + 0.65 * us_bom_target, 14.0, 195.0)

            cn_ship_growth = (
                np.where(is_S, 0.175, np.where(is_L, 0.230, 0.310))
                * np.where(ever_fired[:, idx_gr4], 1.15, 1.0)
                * np.clip((35.0 / cn_bom) ** 0.16, 0.85, 1.32)
                / (1.0 + 0.0022 * cn_ship)
            )
            cn_ship = cn_ship * ((1.0 + cn_ship_growth) ** DT)

            us_ship_growth = (
                np.where(is_S, 0.130, np.where(is_L, 0.195, 0.295))
                * np.where(ever_fired[:, idx_bs3], 0.46, 1.0)
                * np.clip((95.0 / us_bom) ** 0.16, 0.72, 1.28)
                / (1.0 + 0.0055 * us_ship)
            )
            us_ship = us_ship * ((1.0 + us_ship_growth) ** DT)

            rob_dep_half = 1.0 - (1.0 - 0.10) ** DT
            cn_stock = cn_stock * (1.0 - rob_dep_half) + cn_ship * DT
            us_stock = us_stock * (1.0 - rob_dep_half) + us_ship * DT

            hum_frac = np.clip(0.14 + 0.055 * (t_mid - 2027.0), 0.14, 0.72)
            cum_hum_cn += cn_ship * hum_frac * DT
            cum_hum_us += us_ship * hum_frac * DT

            ndfeb_t = np.clip(uc["UC33_cn_ndfeb_magnet_share"] - 0.0065 * (t_mid - 2027.0), 0.68, 0.94)
            ship_share_cn = cn_ship / np.maximum(cn_ship + us_ship + 24.0 * np.exp(0.08 * (t_mid - 2027.0)), 1.0)
            target_sup_share = 100.0 * (0.45 * ndfeb_t + 0.55 * ship_share_cn)
            cn_supply_share = np.clip(0.70 * cn_supply_share + 0.30 * target_sup_share, 52.0, 92.0)

            # --- H. Layer 6: Third-Market Digital Infra Tri-Partition (Exact Simplex == 100.0%) ---
            multi_eq = (
                np.where(is_S, 0.66, np.where(is_L, 0.68, 0.56))
                + 0.25 * (uc["UC31_third_mkt_multihoming_share"] - 0.60)
                + np.where(ever_fired[:, idx_gr6], 0.07, 0.0)
                - np.where(ever_fired[:, idx_bs3], 0.16, 0.0)
                - np.where(ever_fired[:, idx_bs2], 0.11, 0.0)
            )
            multi_eq = np.clip(multi_eq, 0.25, 0.84)
            tm_multi = np.clip(tm_multi + 0.25 * (multi_eq - tm_multi) + rng.normal(0.0, 0.006, size=N), 0.20, 0.85)

            rem = 1.0 - tm_multi
            us_share_of_rem = (
                np.where(is_S, 0.44, np.where(is_L, 0.60, 0.74))
                + np.where(ever_fired[:, idx_bs2], 0.08, 0.0)
                - 0.22 * (open_tok_share - 0.60)
            )
            us_share_of_rem = np.clip(us_share_of_rem, 0.20, 0.86)
            tm_us = rem * us_share_of_rem
            tm_cn = np.maximum(1.0 - tm_multi - tm_us, 0.0)
            tot_tm = tm_us + tm_cn + tm_multi
            tm_us /= tot_tm
            tm_cn /= tot_tm
            tm_multi = 1.0 - tm_us - tm_cn

            capex_crunch_timer = np.maximum(capex_crunch_timer - DT, 0.0)
            grid_moratorium_timer = np.maximum(grid_moratorium_timer - DT, 0.0)
            tw_active_timer = np.maximum(tw_active_timer - DT, 0.0)

            c_u, c_c, p_u, p_c = _compute_power_indices(
                k_us, k_cn_tot, dc_twh_us, dc_twh_cn, p_elec_us, p_elec_cn,
                us_oom, cn_oom, us_arr, cn_broad_va, cn_mfg_embed,
                us_stock, cn_stock, open_tok_share, cn_yield,
            )
            _record_step(s, c_u, c_c, p_u, p_c)

        # -------------------------------------------------------------------
        # 5. End-State (2037H2) Four Strategic Competition Phase Partition
        # -------------------------------------------------------------------
        # Exhaustive & mutually exclusive classification aligned with §1.4.3 Four Quadrants
        # (~18-20% Phase 1, ~25-28% Phase 2, ~37-41% Phase 3, ~16-18% Phase 4):
        end_ratio = state["ratio_compute_us_cn"][:, -1]
        end_lag = state["lag_months_cn_us"][:, -1]
        end_cog_us = state["us_ai_power_cognitive_idx"][:, -1]
        end_cog_cn = state["cn_ai_power_cognitive_idx"][:, -1]
        end_phy_us = state["us_ai_power_physical_idx"][:, -1]
        end_phy_cn = state["cn_ai_power_physical_idx"][:, -1]

        # Phase 4: Severe Decoupling / Silicon-RareEarth Supply Rupture (~16-18%)
        # Severe Taiwan silicon rupture OR un-mitigated dual embargo+quarantine without Geneva NC3 accord
        cond_p4 = (
            tw_severe_rupture
            | (ever_fired[:, idx_bs3] & ever_fired[:, idx_bs4] & (~ever_fired[:, idx_bs6]))
        )
        # Phase 1: US Compute & RSI Cognitive Hegemony (~18-20%)
        cond_p1 = (~cond_p4) & (
            ever_fired[:, idx_bs2]
            | ((end_ratio >= 4.45) & (end_lag >= 11.5))
        )
        # Phase 2: CN Open-Weight + Green-Power + Embodied Comprehensive Overtake (~25-27%)
        cond_p2 = (~cond_p4) & (~cond_p1) & (
            (end_lag <= 1.75)
            | ((end_ratio <= 1.88) & (end_phy_cn >= 1.32 * end_phy_us))
        )
        # Phase 3: G2 Bifurcated Co-Hegemony ("US Silicon Brain Cloud + CN Embodied Mfg & Dual-Stack") (~37-40%)
        cond_p3 = (~cond_p4) & (~cond_p1) & (~cond_p2)

        phase_code = np.where(cond_p1, 1, np.where(cond_p2, 2, np.where(cond_p3, 3, 4))).astype(np.int8)

        return {
            "state": state,
            "regime_end": regime,
            "ever_fired": ever_fired,
            "fired_history": fired_history,
            "first_fire_step": first_fire_step,
            "tw_severe_rupture": tw_severe_rupture,
            "phase_code": phase_code,
            "uc_priors": uc,
            "z_corr": z_corr,
        }
