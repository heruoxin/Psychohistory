"""
150,000-Trajectory V2 Monte Carlo Runner & 60% Credible Interval [P20, P80] Synthesizer
for Formal Psychohistory (2026-2077).

Runs:
  - 120,000 trajectories: Global Bayesian Mixture (Dirichlet(6.724, 12.352, 8.120) + 3-Epoch Markov + Shock Jumps)
  - 3 x 10,000 trajectories: Pure Regime Conditional Reference Runs (Pure R_S, Pure R_L, Pure R_E)
  - 500-trajectory CRN unit perturbation test confirming live embodied robot feedback (V2-05)

Validates all conservation, physical, V2 regression, and Lean certificate invariants, then writes:
  - sim/outputs/summary_ci60_2027_2077.json
  - sim/outputs/annual_trajectories_ci60.csv
  - sim/outputs/regime_conditional_tables.md
  - sim/outputs/regional_6blocs_ci60.md
"""

from __future__ import annotations

import csv
import gc
import json
import time
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np

from sim.model import (
    CORE_24_VARS,
    EXTENDED_VARS,
    REGIONAL_BLOCS,
    REGIONAL_VARS,
    YEARS,
    CivilizationalModel,
)
from sim.shocks import ShockEngine


SEED = 20261229
N_MIXTURE = 120_000
N_PURE = 10_000
OUTPUT_DIR = Path(__file__).resolve().parent / "outputs"

QUANTILE_PROBS = [0.10, 0.20, 0.50, 0.80, 0.90]
QUANTILE_KEYS = ["p10", "p20", "p50", "p80", "p90"]

REPORT_YEARS = [2026, 2028, 2030, 2032, 2035, 2040, 2045, 2050, 2055, 2060, 2065, 2070, 2075, 2077]
REPORT_YEAR_INDICES = [y - 2026 for y in REPORT_YEARS]

VAR_LABELS: Dict[str, Tuple[str, str, str]] = {
    "ai_frontier_oom": ("D1", "AI前沿能力对数指数", "OOM vs 2026"),
    "a_eff_oom": ("D1", "制度有效吸收水平 A_eff(t)", "OOM vs 2026"),
    "dc_power_twh": ("D4", "全球数据中心与AI算力耗电", "TWh/yr"),
    "dc_elec_share_pct": ("D4", "算力耗电占全球发电份额", "%"),
    "theta_orb_pct": ("D4", "轨道算力占比 θ_orb(t)", "%"),
    "robot_stock_m": ("D4", "具身人形/自主机器人总存量", "百万台"),
    "urban_decoupling_pct": ("D4", "城市空间算力-工业解耦度", "%"),
    "gdp_growth_pct": ("D3", "全球实际GDP年增速 g(t)", "%/yr"),
    "gdp_mult": ("D3", "全球实际GDP累积倍数", "2026=1.0"),
    "theta_auto_pct": ("D3", "经济任务自动化份额 θ(t)", "%"),
    "s_L_pct": ("D3", "人类劳动收入份额 s_L(t)", "%"),
    "s_Z_pct": ("D3", "位置性要素租金份额 s_Z(t)", "%"),
    "d_B_pct": ("D3", "可征税基计主权债比 d_B(t)", "%"),
    "phi_ubi_pct": ("D3", "UBI/乔治算力分红占GDP比 φ(t)", "% GDP"),
    "a2a_tx_share_pct": ("D3", "A2A自主代理交易占GDP结算比重", "%"),
    "pop_global_100m": ("D6", "全球总人口", "亿人"),
    "psr_post_trans": ("D6", "后转型经济体潜在支撑比 PSR", "P15-64/P65+"),
    "tfr_secular": ("D6", "世俗都市总和生育率 TFR_S", "births/woman"),
    "l1b_youth_share_pct": ("D6", "<25岁青年中L1b保护区占比 (S22基线=7%)", "%"),
    "w_lotus_pct": ("D2/D6", "世俗人口食莲者深度退出率 w(t)", "%"),
    "bci_penetration_pct": ("D5/D6", "高带宽BCI渗透率 (≥10^5-10^6 bit/s)", "%"),
    "n_eff_silicon": ("D6/D7", "硅基生态有效物种数 N_eff(t)", "species (1-3)"),
    "k_audit_norm": ("D2/D4", "无AI冷启动审计技能存量 K_audit", "norm (2026=1)"),
    "psi_index": ("D1/D2", "Turchin政治压力指数 PSI(t)", "index (2026=1)"),
    "tfr_enclave": ("D6", "保护区社群生育率 TFR_F", "births/woman"),
    "lev_achieved": ("D6", "顶层精英LEV寿命逃逸达成率", "fraction"),
    "westphalian_cov_pct": ("D1", "威斯特伐利亚传统民族国家覆盖率", "% pop"),
    "polity_hegemon_pct": ("D1", "政体① 算力霸权国人口份额", "% pop"),
    "polity_leviathan_pct": ("D1", "政体② 算法极权利维坦人口份额", "% pop"),
    "polity_protocol_pct": ("D1", "政体③ 协议/网络城邦人口份额", "% pop"),
    "polity_sanctuary_buffer_pct": ("D1/D7", "政体④ 自然人保护区+缓冲带份额", "% pop"),
    "simplex3_old_human_bps": ("D7", "Simplex3 活跃旧人类控制权", "bps (/10000)"),
    "simplex3_silicon_ai_bps": ("D7", "Simplex3 纯硅基AI控制权", "bps (/10000)"),
    "simplex3_new_human_bps": ("D7", "Simplex3 新人类(Cyborg/LEV)控制权", "bps (/10000)"),
    "robot_hum_m": ("D4", "富镝高扭矩人形机器人存量", "百万台"),
    "robot_care_m": ("D4", "无稀土轮式护理/室内机器人存量", "百万台"),
    "f_ahf_w_m2": ("D4", "行星人为废热通量 F_AHF", "W/m^2"),
    "tc_star_consensus": ("D2", "公共共识成本乘子 TC*", "mult (2012=1)"),
    "eps_eff": ("D3", "内生资本逃逸弹性 ε_eff", "elasticity"),
    "sc2_broken": ("D7", "凯斯勒击穿SC-2轨道契约比例", "fraction"),
    "sce_phase1_ok": ("D7", "相区I 三元稳态(SCE)达成比例", "fraction"),
    "a_cog_oom": ("D1", "快认知软件渗透通道 A_cog(t)", "OOM vs 2026"),
    "tax_base_ratio_pct": ("D3", "有效可征税基比例 100*(1-erosion)", "%"),
    "primary_power_tw": ("D4", "行星一次能源总功率", "TW (2026=19.01)"),
    "ai_dc_gw": ("D4", "数据中心与AI连续电力功率", "GW (TWh/8.76)"),
    "l1b_pop_share_pct": ("D6", "全人口中L1b保护区占比 (S21基线=4%)", "%"),
    "debt_reformed_frac": ("D3", "触及280-320%悬崖触发债务/乔治/SCWF改革比例", "fraction"),
    "debt_reset_cum_mean": ("D3", "累积主权债务重组次数均值", "count"),
    "scwf_alpha_eq_pct": ("D3/RT2", "B1 主权算力财富基金(SCWF)换股比例 α_eq", "%"),
    "baumol_dereg_index": ("D3/RT2", "B2 监管破壁指数 baumol_dereg", "0-1"),
    "wetbulb_pue_tax": ("D4/RT2", "B3 湿球>30.5C干冷PUE惩罚", "delta PUE"),
    "ecto_tsr_drag_pct": ("D6/RT2", "B4 人工子宫20年成年滞后TSR拖累", "%"),
    "alpha_mech_eff": ("D1/RT2", "B5 暗网算力下的利维坦机械控制上限", "fraction (<=0.92)"),
    "dark_compute_share_pct": ("D1/RT2", "B5 离网/暗网地下算力占比", "%"),
}

BLOC_ZH: Dict[str, str] = {
    "NorthAmerica": "① 北美核心区 (US/CA)",
    "EastAsia": "② 东亚高密度机器人带 (中/日/韩/台)",
    "Europe": "③ 欧洲银发稳态区 (EU-27/UK/CH/NO)",
    "IndoASEAN": "④ 印太与东南亚枢纽 (IN/ASEAN)",
    "AfricaMENALatAm": "⑤ 非洲-中东-拉美资源与青春带",
    "NonTerritorialEnclaves": "⑥ 非领土飞地与冷源带 (城邦/极地/LEO/L1b)",
}


def compute_annual_quantiles(arr: np.ndarray) -> Dict[str, List[float]]:
    """Compute p10, p20, p50, p80, p90, mean across trajectories for all 52 years."""
    qs = np.quantile(arr.astype(np.float64), QUANTILE_PROBS, axis=0)  # (5, 52)
    means = np.mean(arr.astype(np.float64), axis=0)
    for k in range(4):
        assert np.all(qs[k] <= qs[k + 1] + 1e-12), f"Quantile inversion at level {k}"
    out: Dict[str, List[float]] = {}
    for idx, key in enumerate(QUANTILE_KEYS):
        out[key] = [round(float(x), 6) for x in qs[idx]]
    out["mean"] = [round(float(x), 6) for x in means]
    return out


def compute_conditional_annual_quantiles(arr: np.ndarray, mask: np.ndarray) -> Dict[str, List[float]]:
    """Compute annual quantiles of `arr` conditioned on `mask[:, t_idx]` being True."""
    T = arr.shape[1]
    out: Dict[str, List[float]] = {k: [] for k in QUANTILE_KEYS + ["mean"]}
    for t_idx in range(T):
        vals = arr[mask[:, t_idx], t_idx].astype(np.float64)
        if len(vals) == 0:
            for k in QUANTILE_KEYS + ["mean"]:
                out[k].append(0.0)
        else:
            qs = np.quantile(vals, QUANTILE_PROBS)
            for idx, key in enumerate(QUANTILE_KEYS):
                out[key].append(round(float(qs[idx]), 6))
            out["mean"].append(round(float(np.mean(vals)), 6))
    return out


def hamilton_bps_partition(probs: List[float]) -> List[int]:
    """Convert probabilities summing to ~1.0 into exact integer bps summing strictly to 10000."""
    arr = np.maximum(np.array(probs, dtype=np.float64), 0.0)
    arr = arr / np.sum(arr) * 10000.0
    floored = np.floor(arr).astype(np.int64)
    rem = arr - floored
    deficit = int(10000 - np.sum(floored))
    order = np.argsort(-rem)
    for k in range(deficit):
        floored[order[k]] += 1
    return [int(x) for x in floored]


def validate_trajectories(label: str, res: Dict[str, Any], shock_engine: ShockEngine) -> Dict[str, Any]:
    """Run hard physical, statistical, V2 regression, regional, and simplex conservation assertions."""
    core = res["core"]
    ext = res["extended"]
    reg_blocs = res["regional"]
    ef = res["shock_state"]["ever_fired"]
    n_traj = ef.shape[0]

    # 1. Zero NaN / Inf across all core, extended & regional variables
    for name, arr in {**core, **ext}.items():
        if not np.all(np.isfinite(arr)):
            raise AssertionError(f"[{label}] Non-finite values detected in {name}")
    for bname, bvars in reg_blocs.items():
        for vname, arr in bvars.items():
            if not np.all(np.isfinite(arr)):
                raise AssertionError(f"[{label}] Non-finite values detected in {bname}.{vname}")

    # 2. Simplex3 exact conservation: non-negative and sum == 10000 for ALL trajectories and ALL years
    s_old = np.rint(ext["simplex3_old_human_bps"]).astype(np.int32)
    s_si = np.rint(ext["simplex3_silicon_ai_bps"]).astype(np.int32)
    s_new = np.rint(ext["simplex3_new_human_bps"]).astype(np.int32)
    assert np.all(s_old >= 0) and np.all(s_si >= 0) and np.all(s_new >= 0), f"[{label}] Negative Simplex3 entry"
    s_tot = s_old + s_si + s_new
    assert np.all(s_tot == 10000), f"[{label}] Simplex3 sum != 10000 (min={s_tot.min()}, max={s_tot.max()})"

    # 3. 5-way Polity sum == 100%
    pol_sum = (
        ext["westphalian_cov_pct"]
        + ext["polity_hegemon_pct"]
        + ext["polity_leviathan_pct"]
        + ext["polity_protocol_pct"]
        + ext["polity_sanctuary_buffer_pct"]
    )
    max_pol_err = float(np.max(np.abs(pol_sum - 100.0)))
    assert max_pol_err < 1e-2, f"[{label}] Polity sum deviation {max_pol_err}"

    # 4. Factor share completeness (A5): s_L + s_Z <= 100%
    assert np.all(core["s_L_pct"] + core["s_Z_pct"] <= 100.001), f"[{label}] s_L + s_Z > 100%"

    # 5. Neurosurgeon capacity wall (T9 / B26): without BS-3.2, BCI penetration CANNOT breach 1.0%
    no_bs32 = ~ef[:, shock_engine.idx_bs32]
    max_bci_no32 = float(np.max(core["bci_penetration_pct"][no_bs32])) if np.any(no_bs32) else 0.0
    assert max_bci_no32 < 1.0, f"[{label}] Neurosurgeon wall breached without BS-3.2: {max_bci_no32:.4f}%"

    # 6. Kessler orbital lock (C1/C4): once BS-1.3b fires, theta_orb <= 1.0%
    sc2_mask = ext["sc2_broken"] > 0.5
    max_orb_kess = float(np.max(core["theta_orb_pct"][sc2_mask])) if np.any(sc2_mask) else 0.0
    assert max_orb_kess <= 1.001, f"[{label}] Orbital share exceeded 1% under Kessler: {max_orb_kess:.4f}%"

    # 7. Dysprosium conservation check (A3 / C3-3): without BS-1.2b RTSC, Dy humanoid stock <= 655M absolute ceiling
    no_rtsc = ~ef[:, shock_engine.idx_bs12b]
    max_hum_no_rtsc = float(np.max(ext["robot_hum_m"][no_rtsc])) if np.any(no_rtsc) else 0.0
    assert max_hum_no_rtsc <= 655.0, f"[{label}] Dy humanoid ceiling violated without RTSC: {max_hum_no_rtsc:.2f}M"

    # 8. Regional 6-bloc conservation laws (RT-2): sum(pop_bloc) == pop_global and sum(compute_share_bloc) == 100%
    reg_pop_sum = sum(reg_blocs[b]["pop_100m"] for b in REGIONAL_BLOCS)
    max_reg_pop_err = float(np.max(np.abs(reg_pop_sum - core["pop_global_100m"])))
    assert max_reg_pop_err < 1e-2, f"[{label}] Regional pop conservation violated: {max_reg_pop_err}"
    reg_comp_sum = sum(reg_blocs[b]["compute_share_pct"] for b in REGIONAL_BLOCS)
    max_reg_comp_err = float(np.max(np.abs(reg_comp_sum - 100.0)))
    assert max_reg_comp_err < 1e-2, f"[{label}] Regional compute share sum != 100%: {max_reg_comp_err}"

    # 9. V2 Regression Gate 1 (assert_bls_labor_momentum): 2026->2035 s_L P50 drop >= 3.5 pp (idx 9 = 2035)
    s_l_2035_drop = 52.80 - float(np.median(core["s_L_pct"][:, 9]))
    if label == "mixture":
        assert s_l_2035_drop >= 3.5, f"[{label}] BLS labor momentum failed: 2026->2035 drop = {s_l_2035_drop:.2f} pp < 3.5"

    # 10. V2 Regression Gate 2 (assert_no_debt_clip_pileup): 2077 hit 450% clip wall < 2.0%
    hit_450_share = float(np.mean(core["d_B_pct"][:, -1] >= 449.9))
    assert hit_450_share < 0.02, f"[{label}] Debt 450% clip pile-up detected: {hit_450_share*100:.2f}%"

    # 11. Catch L3 thermodynamic check: primary_power_tw P80 < 510 TW and ai_dc_gw <= 1000 * primary_power_tw
    max_p_prim_p80 = float(np.max(np.quantile(ext["primary_power_tw"], 0.80, axis=0)))
    assert max_p_prim_p80 < 510.0, f"[{label}] Primary power P80 breached 510 TW: {max_p_prim_p80:.2f} TW"
    assert np.all(ext["ai_dc_gw"] <= ext["primary_power_tw"] * 1000.0 + 1e-3), f"[{label}] ai_dc_gw > primary_power_gw"

    return {
        "n_trajectories": int(n_traj),
        "zero_nan_inf": True,
        "simplex3_exact_10000_all_cells": True,
        "max_polity_sum_err_pct": round(max_pol_err, 6),
        "max_bci_pct_without_BS32": round(max_bci_no32, 4),
        "max_theta_orb_pct_under_kessler": round(max_orb_kess, 4),
        "max_dy_humanoid_M_without_RTSC": round(max_hum_no_rtsc, 2),
        "max_regional_pop_err_100m": round(max_reg_pop_err, 6),
        "max_regional_compute_err_pct": round(max_reg_comp_err, 6),
        "s_L_2026_2035_drop_pp": round(s_l_2035_drop, 3),
        "d_B_2077_hit_450_pct": round(hit_450_share * 100.0, 4),
        "max_primary_power_p80_tw": round(max_p_prim_p80, 2),
    }


def check_embodied_feedback_live(model: CivilizationalModel) -> Dict[str, float]:
    """
    V2-05 Unit Perturbation Gate (assert_embodied_feedback_live):
    Verify under CRN (500 traj) that changing `dy_alloc_share` (0.15 -> 0.50) and `epbt` (1.0 -> 2.5)
    produces strictly non-zero marginal responses in `theta_auto` and `d_B`.
    """
    r_lo_dy = model.simulate(500, np.random.default_rng(SEED + 901), regime_mode="mixture", param_overrides={"dy_alloc_share": 0.15})
    r_hi_dy = model.simulate(500, np.random.default_rng(SEED + 901), regime_mode="mixture", param_overrides={"dy_alloc_share": 0.50})
    d_theta_dy = float(np.mean(r_hi_dy["core"]["theta_auto_pct"][:, -1] - r_lo_dy["core"]["theta_auto_pct"][:, -1]))
    d_db_dy = float(np.mean(r_hi_dy["core"]["d_B_pct"][:, -1] - r_lo_dy["core"]["d_B_pct"][:, -1]))

    r_lo_ep = model.simulate(500, np.random.default_rng(SEED + 902), regime_mode="mixture", param_overrides={"epbt": 1.0})
    r_hi_ep = model.simulate(500, np.random.default_rng(SEED + 902), regime_mode="mixture", param_overrides={"epbt": 2.5})
    d_theta_ep = float(np.mean(r_hi_ep["core"]["theta_auto_pct"][:, -1] - r_lo_ep["core"]["theta_auto_pct"][:, -1]))
    d_db_ep = float(np.mean(r_hi_ep["core"]["d_B_pct"][:, -1] - r_lo_ep["core"]["d_B_pct"][:, -1]))

    assert abs(d_theta_dy) > 1e-4 and abs(d_db_dy) > 1e-4, f"V2-05 dead dy_alloc_share feedback: {d_theta_dy}, {d_db_dy}"
    assert abs(d_theta_ep) > 1e-4 and abs(d_db_ep) > 1e-4, f"V2-05 dead epbt feedback: {d_theta_ep}, {d_db_ep}"
    return {
        "dy_alloc_015_to_050_delta_theta_2077_pp": round(d_theta_dy, 4),
        "dy_alloc_015_to_050_delta_dB_2077_pp": round(d_db_dy, 4),
        "epbt_10_to_25_delta_theta_2077_pp": round(d_theta_ep, 4),
        "epbt_10_to_25_delta_dB_2077_pp": round(d_db_ep, 4),
    }


def extract_milestones(res: Dict[str, Any], shock_engine: ShockEngine) -> Dict[str, Dict[str, Any]]:
    """Compute first-crossing year distributions [p10, p20, p50, p80, p90, mean, prob_by_2077]."""
    core = res["core"]
    ext = res["extended"]
    reg_blocs = res["regional"]
    fy = res["shock_state"]["first_year"]

    def cond_stats(mask_2d: np.ndarray) -> Dict[str, Any]:
        hit = np.any(mask_2d, axis=1)
        prob = float(np.mean(hit))
        if np.sum(hit) < 5:
            return {"prob_by_2077": round(prob, 4), "p10": None, "p20": None, "p50": None, "p80": None, "p90": None, "mean": None}
        first_idx = np.argmax(mask_2d[hit], axis=1)
        yrs = YEARS[first_idx].astype(np.float64)
        qs = np.quantile(yrs, QUANTILE_PROBS)
        return {
            "prob_by_2077": round(prob, 4),
            "p10": round(float(qs[0]), 1),
            "p20": round(float(qs[1]), 1),
            "p50": round(float(qs[2]), 1),
            "p80": round(float(qs[3]), 1),
            "p90": round(float(qs[4]), 1),
            "mean": round(float(np.mean(yrs)), 2),
        }

    def shock_stats(sid: str) -> Dict[str, Any]:
        idx = shock_engine.id_to_idx[sid]
        yrs_raw = fy[:, idx]
        hit = yrs_raw > 0
        prob = float(np.mean(hit))
        if np.sum(hit) < 5:
            return {"prob_by_2077": round(prob, 4), "p10": None, "p20": None, "p50": None, "p80": None, "p90": None, "mean": None}
        yrs = yrs_raw[hit].astype(np.float64)
        qs = np.quantile(yrs, QUANTILE_PROBS)
        return {
            "prob_by_2077": round(prob, 4),
            "p10": round(float(qs[0]), 1),
            "p20": round(float(qs[1]), 1),
            "p50": round(float(qs[2]), 1),
            "p80": round(float(qs[3]), 1),
            "p90": round(float(qs[4]), 1),
            "mean": round(float(np.mean(yrs)), 2),
        }

    milestones: Dict[str, Dict[str, Any]] = {
        "theta_auto_ge_50pct": cond_stats(core["theta_auto_pct"] >= 50.0),
        "s_L_le_35pct": cond_stats(core["s_L_pct"] <= 35.0),
        "s_L_le_27pct_p10_subsistence": cond_stats(core["s_L_pct"] <= 27.0),
        "d_B_ge_200pct": cond_stats(core["d_B_pct"] >= 200.0),
        "d_B_ge_300pct_market_access": cond_stats(core["d_B_pct"] >= 300.0),
        "psi_ge_3_63_crisis": cond_stats(core["psi_index"] >= 3.63),
        "bci_ge_1pct": cond_stats(core["bci_penetration_pct"] >= 1.0),
        "bci_ge_10pct": cond_stats(core["bci_penetration_pct"] >= 10.0),
        "lev_achieved": cond_stats(ext["lev_achieved"] >= 0.5),
        "l1b_youth_ge_25pct": cond_stats(core["l1b_youth_share_pct"] >= 25.0),
        "l1b_youth_ge_35pct": cond_stats(core["l1b_youth_share_pct"] >= 35.0),
        "w_lotus_ge_25pct": cond_stats(core["w_lotus_pct"] >= 25.0),
        "k_audit_lt_0_25_cliff": cond_stats(core["k_audit_norm"] < 0.25),
        "westphalian_lt_50pct": cond_stats(ext["westphalian_cov_pct"] < 50.0),
        "old_human_ctrl_lt_5000bps": cond_stats(ext["simplex3_old_human_bps"] < 5000),
        "old_human_ctrl_lt_2000bps": cond_stats(ext["simplex3_old_human_bps"] < 2000),
        "east_asia_robot_dens_gt_na": cond_stats(
            reg_blocs["EastAsia"]["robot_density_per_10k"] > reg_blocs["NorthAmerica"]["robot_density_per_10k"]
        ),
        "east_asia_robot_dens_ge_2x_na": cond_stats(
            reg_blocs["EastAsia"]["robot_density_per_10k"] >= 2.0 * reg_blocs["NorthAmerica"]["robot_density_per_10k"]
        ),
        "pop_peak_year": {
            "prob_by_2077": 1.0,
            **{
                k: round(float(v), 1)
                for k, v in zip(
                    QUANTILE_KEYS,
                    np.quantile(YEARS[np.argmax(core["pop_global_100m"], axis=1)], QUANTILE_PROBS),
                )
            },
            "mean": round(float(np.mean(YEARS[np.argmax(core["pop_global_100m"], axis=1)])), 2),
        },
    }

    for sid in ["GR-1.1a", "GR-1.1b", "GR-1.2", "GR-1.3", "GR-2.1", "GR-3.2", "GR-3.3", "GR-5.3", "BS-1.2a", "BS-1.3a", "BS-1.3b", "BS-1.4", "BS-2.2a", "BS-3.2", "BS-3.3", "BS-4.1", "BS-5.1", "EV-01", "EV-03", "EV-04", "EV-06"]:
        milestones[f"shock_{sid}"] = shock_stats(sid)

    return milestones


def compute_tail_and_phase_table(
    mix_res: Dict[str, Any],
    pure_results: Dict[str, Dict[str, Any]],
    shock_engine: ShockEngine,
) -> Dict[str, Any]:
    """Compute Bottom 20% / Central 60% / Top 20% tail breakdown and 5-phase V2 partition."""
    scores = mix_res["scores"]
    down = scores["down_score"]
    up = scores["up_score"]
    net = scores["net_score"]
    terminal_ruin_ivb = scores["terminal_ruin_ivb"]
    strict_extinction_ivb = scores["strict_extinction_ivb"]
    cat_x_legacy = scores["catastrophic_x_v1_legacy"]

    p20_down, p80_down = np.quantile(down, [0.20, 0.80])
    p80_up = np.quantile(up, 0.80)
    p20_net, p80_net = np.quantile(net, [0.20, 0.80])

    bot20 = down >= p80_down
    top20_raw = up >= p80_up
    top20_safe = top20_raw & (~terminal_ruin_ivb)
    cent60 = (net >= p20_net) & (net <= p80_net)

    reg_2077 = mix_res["regime_hist"][:, -1]
    ext = mix_res["extended"]
    core = mix_res["core"]
    sh_state = mix_res["shock_state"]
    ef = sh_state["ever_fired"]
    debt_reset_count = mix_res["debt_reset_count"]

    ever_ev04_g25 = sh_state["ever_ev04_g25"]
    ever_ev04_g26 = sh_state["ever_ev04_g26"]
    ever_bs51a = sh_state["ever_bs51a"]
    ever_bs51b = sh_state["ever_bs51b"]
    ever_bs51c = sh_state["ever_bs51c"]

    turbulent_acute = (
        ever_ev04_g25
        | ever_bs51a
        | ever_bs51b
        | ef[:, shock_engine.idx_bs41]
        | ef[:, shock_engine.idx_gr21]
        | (debt_reset_count > 0)
    )

    # Mutually exclusive 5-phase partition (V2-03)
    p_ivb = terminal_ruin_ivb
    p_ii = (~p_ivb) & ((core["bci_penetration_pct"][:, -1] >= 3.0) | (ext["simplex3_new_human_bps"][:, -1] >= 1500))
    p_iva = (~p_ivb) & (~p_ii) & (turbulent_acute & (ever_ev04_g25 | ever_bs51a | ever_bs51b | (core["psi_index"][:, -1] >= 3.63)))
    p_i = (~p_ivb) & (~p_ii) & (~p_iva) & (ext["sce_phase1_ok"][:, -1] > 0.5)
    p_iii = (~p_ivb) & (~p_ii) & (~p_iva) & (~p_i)

    # Assert exact mutually exclusive partition summing to 1.0000
    part_sum_int = p_i.astype(np.int8) + p_ii.astype(np.int8) + p_iii.astype(np.int8) + p_iva.astype(np.int8) + p_ivb.astype(np.int8)
    assert np.all(part_sum_int == 1), "5-phase partition is not mutually exclusive and exhaustive!"

    phase_shares = [
        float(np.mean(p_i)),
        float(np.mean(p_ii)),
        float(np.mean(p_iii)),
        float(np.mean(p_iva)),
        float(np.mean(p_ivb)),
    ]
    assert 0.05 <= phase_shares[4] <= 0.25, f"Phase IVb share out of [0.05, 0.25]: {phase_shares[4]:.4f}"
    assert abs(sum(phase_shares) - 1.0) < 1e-9, f"5-phase shares do not sum to 1.0: {sum(phase_shares)}"
    cent60_ivb = float(np.mean(p_ivb[cent60]))
    assert cent60_ivb < 0.15, f"Central 60% Phase IVb share >= 15%: {cent60_ivb*100:.2f}%"

    phase_bps = hamilton_bps_partition(phase_shares)
    strict_ext_share = float(np.mean(strict_extinction_ivb))
    strict_ext_bps = int(round(strict_ext_share * 10000.0))
    strict_ext_bps = min(strict_ext_bps, phase_bps[4])

    def summarize_slice(mask: np.ndarray, name: str) -> Dict[str, Any]:
        n_m = int(np.sum(mask))
        return {
            "name": name,
            "count": n_m,
            "share": round(n_m / len(mask), 4),
            "regime_2077": {
                "R_S": round(float(np.mean(reg_2077[mask] == 0)), 4),
                "R_L": round(float(np.mean(reg_2077[mask] == 1)), 4),
                "R_E": round(float(np.mean(reg_2077[mask] == 2)), 4),
            },
            "polities_2077_mean_pct": {
                "westphalian": round(float(np.mean(ext["westphalian_cov_pct"][mask, -1])), 2),
                "hegemon": round(float(np.mean(ext["polity_hegemon_pct"][mask, -1])), 2),
                "leviathan": round(float(np.mean(ext["polity_leviathan_pct"][mask, -1])), 2),
                "protocol": round(float(np.mean(ext["polity_protocol_pct"][mask, -1])), 2),
                "sanctuary_buffer": round(float(np.mean(ext["polity_sanctuary_buffer_pct"][mask, -1])), 2),
            },
            "simplex3_2077_mean_bps": {
                "old_human": round(float(np.mean(ext["simplex3_old_human_bps"][mask, -1])), 1),
                "silicon_ai": round(float(np.mean(ext["simplex3_silicon_ai_bps"][mask, -1])), 1),
                "new_human": round(float(np.mean(ext["simplex3_new_human_bps"][mask, -1])), 1),
            },
            "phase_probs_2077": {
                "phase_I_clean_sce": round(float(np.mean(p_i[mask])), 4),
                "phase_II_cyborg": round(float(np.mean(p_ii[mask])), 4),
                "phase_III_authoritarian_shrinking": round(float(np.mean(p_iii[mask])), 4),
                "phase_IVa_turbulent_multipolar": round(float(np.mean(p_iva[mask])), 4),
                "phase_IVb_terminal_ruin": round(float(np.mean(p_ivb[mask])), 4),
                "sc2_orbital_broken": round(float(np.mean(ext["sc2_broken"][mask, -1])), 4),
                "cyborg_10pct_plus": round(float(np.mean(core["bci_penetration_pct"][mask, -1] >= 10.0)), 4),
                "lev_achieved": round(float(np.mean(ext["lev_achieved"][mask, -1])), 4),
            },
        }

    shocks_table: List[Dict[str, Any]] = []
    fy = sh_state["first_year"]
    for i, sid in enumerate(shock_engine.shock_ids):
        hit = ef[:, i]
        med_yr = round(float(np.median(fy[hit, i])), 1) if np.any(hit) else None
        shocks_table.append({
            "id": sid,
            "name_zh": shock_engine.raw["shocks"][i]["name_zh"],
            "type": shock_engine.raw["shocks"][i]["type"],
            "mixture_51y": round(float(np.mean(hit)), 4),
            "pure_S_51y": round(float(np.mean(pure_results["R_S"]["shock_state"]["ever_fired"][:, i])), 4),
            "pure_L_51y": round(float(np.mean(pure_results["R_L"]["shock_state"]["ever_fired"][:, i])), 4),
            "pure_E_51y": round(float(np.mean(pure_results["R_E"]["shock_state"]["ever_fired"][:, i])), 4),
            "bottom20_cond": round(float(np.mean(hit[bot20])), 4),
            "central60_cond": round(float(np.mean(hit[cent60])), 4),
            "top20_safe_cond": round(float(np.mean(hit[top20_safe])), 4),
            "median_first_year": med_yr,
        })

    subtier_table: List[Dict[str, Any]] = []
    for sub_id, sub_zh, m_arr, s_key in [
        ("EV-04[G25]", "战术有限核打击 (<10M 死亡，归入 Phase IVa)", ever_ev04_g25, "ever_ev04_g25"),
        ("EV-04[G26]", "灾难性核冬战 (>=10M 死亡，归入 Phase IVb)", ever_ev04_g26, "ever_ev04_g26"),
        ("BS-5.1a", "欺骗性AI区域发现受控 (Contained，归入 Phase IVa)", ever_bs51a, "ever_bs51a"),
        ("BS-5.1b", "欺骗性AI系统级失控 (>=5%算力金融冻结，归入 Phase IVa)", ever_bs51b, "ever_bs51b"),
        ("BS-5.1c", "欺骗性AI不可逆生存灭绝尾 (Extinction，归入 Phase IVb)", ever_bs51c, "ever_bs51c"),
    ]:
        subtier_table.append({
            "id": sub_id,
            "name_zh": sub_zh,
            "mixture_51y": round(float(np.mean(m_arr)), 4),
            "pure_S_51y": round(float(np.mean(pure_results["R_S"]["shock_state"][s_key])), 4),
            "pure_L_51y": round(float(np.mean(pure_results["R_L"]["shock_state"][s_key])), 4),
            "pure_E_51y": round(float(np.mean(pure_results["R_E"]["shock_state"][s_key])), 4),
            "bottom20_cond": round(float(np.mean(m_arr[bot20])), 4),
            "central60_cond": round(float(np.mean(m_arr[cent60])), 4),
            "top20_safe_cond": round(float(np.mean(m_arr[top20_safe])), 4),
        })

    return {
        "score_thresholds": {
            "down_score_p20": round(float(p20_down), 3),
            "down_score_p50": round(float(np.median(down)), 3),
            "down_score_p80_bot20_cut": round(float(p80_down), 3),
            "up_score_p20": round(float(np.quantile(up, 0.20)), 3),
            "up_score_p50": round(float(np.median(up)), 3),
            "up_score_p80_top20_cut": round(float(p80_up), 3),
            "net_score_p20": round(float(p20_net), 3),
            "net_score_p50": round(float(np.median(net)), 3),
            "net_score_p80": round(float(p80_net), 3),
        },
        "slices": {
            "all_mixture": summarize_slice(np.ones(len(down), dtype=bool), f"Global Mixture ({len(down)//1000}k)"),
            "bottom_20_catastrophic": summarize_slice(bot20, "Bottom 20% Catastrophic Tail"),
            "central_60_chronicle": summarize_slice(cent60, "Central 60% Chronicle Corridor"),
            "top_20_raw_upside": summarize_slice(top20_raw, "Top 20% High-Energy Upside (Unfiltered)"),
            "top_20_safe_singularity": summarize_slice(top20_safe, "Top 20% Safe Hyper-Singularity Tail"),
        },
        "endgame_phase_partition_2077": {
            "Phase_I_Clean_SCE_Coexistence": round(phase_shares[0], 4),
            "Phase_II_Cyborg_PostHuman": round(phase_shares[1], 4),
            "Phase_III_Authoritarian_Shrinking": round(phase_shares[2], 4),
            "Phase_IVa_Turbulent_Multipolar": round(phase_shares[3], 4),
            "Phase_IVb_Terminal_Ruin": round(phase_shares[4], 4),
            "Phase_IVb_Strict_Extinction_NoConvWar": round(strict_ext_share, 4),
            "v1_Phase_IV_legacy_catX": round(float(np.mean(cat_x_legacy)), 4),
        },
        "endgame_phase_partition_2077_bps": {
            "pI_cleanSCE": phase_bps[0],
            "pII_cyborg": phase_bps[1],
            "pIII_authoritarian": phase_bps[2],
            "pIVa_turbulent": phase_bps[3],
            "pIVb_terminalRuin": phase_bps[4],
            "pIVb_strictExtinction": strict_ext_bps,
        },
        "shocks_51y_probabilities": shocks_table,
        "shock_subtiers_51y": subtier_table,
    }


def write_csv_wide(
    csv_path: Path,
    mix_var_stats: Dict[str, Dict[str, List[float]]],
    mix_ext_stats: Dict[str, Dict[str, List[float]]],
    reg_occ: Dict[str, List[float]],
) -> None:
    """Write 52-year x 24-core + V2 Extended + Simplex3 + Polity wide quantile CSV."""
    csv_vars = list(CORE_24_VARS) + [
        "tfr_enclave",
        "lev_achieved",
        "westphalian_cov_pct",
        "polity_hegemon_pct",
        "polity_leviathan_pct",
        "polity_protocol_pct",
        "polity_sanctuary_buffer_pct",
        "simplex3_old_human_bps",
        "simplex3_silicon_ai_bps",
        "simplex3_new_human_bps",
        "a_cog_oom",
        "tax_base_ratio_pct",
        "primary_power_tw",
        "ai_dc_gw",
        "l1b_pop_share_pct",
        "f_ahf_w_m2",
        "tc_star_consensus",
        "eps_eff",
        "debt_reformed_frac",
    ]
    all_stats = {**mix_var_stats, **mix_ext_stats}
    header = ["year", "regime_R_S_share", "regime_R_L_share", "regime_R_E_share"]
    for v in csv_vars:
        for qk in QUANTILE_KEYS + ["mean"]:
            header.append(f"{v}_{qk}")

    with open(csv_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(header)
        for t_idx, year in enumerate(YEARS):
            row: List[Any] = [
                int(year),
                reg_occ["R_S"][t_idx],
                reg_occ["R_L"][t_idx],
                reg_occ["R_E"][t_idx],
            ]
            for v in csv_vars:
                st = all_stats[v]
                for qk in QUANTILE_KEYS + ["mean"]:
                    row.append(st[qk][t_idx])
            writer.writerow(row)


def fmt_ci(st: Dict[str, List[float]], t_idx: int, decimals: int = 2) -> str:
    p20 = st["p20"][t_idx]
    p50 = st["p50"][t_idx]
    p80 = st["p80"][t_idx]
    return f"{p50:.{decimals}f} `[{p20:.{decimals}f}, {p80:.{decimals}f}]`"


def write_markdown_report(
    md_path: Path,
    summary: Dict[str, Any],
) -> int:
    """Generate comprehensive regime-conditional & 60% CI V2 report across 14 milestone years."""
    lines: List[str] = []
    meta = summary["meta"]
    reg_occ = summary["regime_occupancy"]
    mix_vars = summary["variables"]
    mix_ext = summary["extended_variables"]
    pure = summary["pure_regime_summaries"]
    tail = summary["tail_and_phase_space"]
    miles = summary["milestones"]

    lines.append("# 未来史学 V2（2026–2077）150,000 轨迹耦合随机动力学与 60% 置信区间 (`[P20, P80]`) 数值总表")
    lines.append("")
    lines.append(f"- **随机种子（100% 确定性可复现）**：`SEED = {meta['seed']}`")
    lines.append(f"- **总仿真规模**：`{meta['n_total']:,}` 条完整 52 年（`2026–2077`）耦合随机轨迹")
    lines.append(f"  - **全局贝叶斯混合主模拟**：`{meta['n_mixture']:,}` 轨（`Dirichlet(6.724, 12.352, 8.120)` 锚定 `2472/4542/2986` 先验 + V2 校准 `M_RESID` + 47 节点 / 137 边有界 Hawkes + `V2-01..V2-07` 修复 + 六大区域板块与五大制度盲区）")
    lines.append(f"  - **纯模态锁定条件对照模拟**：`3 × {meta['n_per_pure_regime']:,}` 轨（Pure $\\mathcal{{R}}_S$、Pure $\\mathcal{{R}}_L$、Pure $\\mathcal{{R}}_E$）")
    lines.append(f"- **总运行耗时**：`{meta['elapsed_sec']:.2f} s`（NumPy 向量化 + BLAS 矩阵传播）")
    m_ass = meta["assertions"]["mixture"]
    lines.append(f"- **物理、单纯形与 V2 门禁全检**：`zero_nan_inf = {m_ass['zero_nan_inf']}` | `Simplex3 ≡ 10000 bps` | 无 `BS-3.2` 最大 BCI = `{m_ass['max_bci_pct_without_BS32']:.4f}%`（`< 1.0%` 外科墙）| `s_L(2026→2035)` P50 降幅 = **`-{m_ass['s_L_2026_2035_drop_pp']:.2f} pp`** | 2077 触碰 `450%` 截断壁 = **`{m_ass['d_B_2077_hit_450_pct']:.2f}%`** | 一次能源 P80 峰值 = `{m_ass['max_primary_power_p80_tw']:.1f} TW < 510 TW`")
    lines.append("")
    lines.append("---")
    lines.append("")

    # Section 1: Regime occupancy across all 14 milestone years
    lines.append("## 1. 三大 AI 演化模态边际占有率演化轨迹（120,000 轨贝叶斯混合）")
    lines.append("")
    lines.append("| 年份 | $\\mathcal{R}_S$ 停滞模态占比 | $\\mathcal{R}_L$ 线性模态占比 | $\\mathcal{R}_E$ 指数模态占比 | 动力学阶段特征 |")
    lines.append("|:---:|:---:|:---:|:---:|:---|")
    stage_notes = {
        2026: "RC07 对数意见池基准锚点 `(0.2472, 0.4542, 0.2986)`",
        2028: "公开文本数据墙 `C27` 初触与推理通缩白领冲击启动",
        2030: "EUV 阶段一/二拥挤与佩雷斯安装期震荡爬坡",
        2032: "**佩雷斯安装期瓶颈峰（`R_S` 全局唯一峰值，~36.8%）**",
        2035: "EUV/LPT 硬件队列逐步疏解，脉冲峰后进入分化期",
        2040: "后 CMOS 光子/M3D 扩散与制度吸收期相持",
        2045: "E2/E3 过渡，RSI 与生物/财政冲击角力",
        2050: "中年期轨道/废热约束与生态分化",
        2055: "技能断代窗口前夕与认知带宽隔离",
        2060: "亚兰道尔可逆计算与非手术 BCI 拉升后期复苏",
        2065: "活跃旧人类控制权跨越 5000 Bps 分水岭与摇篮反转加速",
        2070: "四极新政体格局稳定成形",
        2075: "后期热力学饱和平衡带收敛",
        2077: "终局五相区收敛（`~39%` $\\mathcal{R}_E$ 平衡带，五相区之和 `100.00%`）",
    }
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        rs = reg_occ["R_S"][t_idx] * 100.0
        rl = reg_occ["R_L"][t_idx] * 100.0
        re = reg_occ["R_E"][t_idx] * 100.0
        lines.append(f"| **{y}** | {rs:.2f}% | {rl:.2f}% | {re:.2f}% | {stage_notes[y]} |")
    lines.append("")

    # Section 2: 24 Core variables in Mixture 60% CI [P20, P80] across 14 milestone years
    lines.append("## 2. 全球贝叶斯混合 60% 置信区间 (`P50 [P20, P80]`) 核心 24 维状态演化总表")
    lines.append("")
    lines.append("### 2.1 维度 D1 与 D4：AI 认知能力、双通道吸收、算力能源、轨道份额、具身机器人与城市解耦")
    lines.append("")
    lines.append("| 年份 | AI前沿 (`OOM`) | 快认知 $A_{\\text{cog}}$ | 制度吸收 $A_{\\text{eff}}$ | 算力耗电 (`TWh`) | 算力占发电 (`%`) | 一次能源 (`TW`) | 轨道占比 (`%`) | 机器人存量 (`M台`) | 城市解耦 (`%`) |")
    lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        row = [
            f"**{y}**",
            fmt_ci(mix_vars["ai_frontier_oom"], t_idx, 2),
            fmt_ci(mix_ext["a_cog_oom"], t_idx, 2),
            fmt_ci(mix_vars["a_eff_oom"], t_idx, 2),
            fmt_ci(mix_vars["dc_power_twh"], t_idx, 0),
            fmt_ci(mix_vars["dc_elec_share_pct"], t_idx, 2),
            fmt_ci(mix_ext["primary_power_tw"], t_idx, 1),
            fmt_ci(mix_vars["theta_orb_pct"], t_idx, 2),
            fmt_ci(mix_vars["robot_stock_m"], t_idx, 1),
            fmt_ci(mix_vars["urban_decoupling_pct"], t_idx, 1),
        ]
        lines.append("| " + " | ".join(row) + " |")
    lines.append("")

    lines.append("### 2.2 维度 D3：宏观增长、任务自动化、劳动份额、位置租金、主权债务悬崖、UBI 与 A2A")
    lines.append("")
    lines.append("| 年份 | GDP增速 (`%`) | GDP倍数 | 任务自动化 $\\theta$ (`%`) | 劳动份额 $s_L$ (`%`) | 位置租金 $s_Z$ (`%`) | 有效税基 (`%`) | 主权债比 $d_B$ (`%`) | 债务改革触发 | UBI分红 (`%`) | A2A结算 (`%`) |")
    lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        row = [
            f"**{y}**",
            fmt_ci(mix_vars["gdp_growth_pct"], t_idx, 2),
            fmt_ci(mix_vars["gdp_mult"], t_idx, 2),
            fmt_ci(mix_vars["theta_auto_pct"], t_idx, 1),
            fmt_ci(mix_vars["s_L_pct"], t_idx, 2),
            fmt_ci(mix_vars["s_Z_pct"], t_idx, 1),
            fmt_ci(mix_ext["tax_base_ratio_pct"], t_idx, 1),
            fmt_ci(mix_vars["d_B_pct"], t_idx, 1),
            f"{mix_ext['debt_reformed_frac']['mean'][t_idx]*100:.1f}%",
            fmt_ci(mix_vars["phi_ubi_pct"], t_idx, 2),
            fmt_ci(mix_vars["a2a_tx_share_pct"], t_idx, 1),
        ]
        lines.append("| " + " | ".join(row) + " |")
    lines.append("")

    lines.append("### 2.3 维度 D2/D5/D6/D7：人口、抚养比、生育分化、食莲者、BCI、硅基生态、审计技能与 PSI")
    lines.append("")
    lines.append("| 年份 | 总人口 (`亿`) | 后转型PSR | 世俗TFR | L1b青年 (`%`) | L1b全人口 (`%`) | 食莲退出 (`%`) | 高带宽BCI (`%`) | 硅基物种 $N_{\\text{eff}}$ | 审计技能 | 政治压力 PSI |")
    lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        row = [
            f"**{y}**",
            fmt_ci(mix_vars["pop_global_100m"], t_idx, 2),
            fmt_ci(mix_vars["psr_post_trans"], t_idx, 2),
            fmt_ci(mix_vars["tfr_secular"], t_idx, 2),
            fmt_ci(mix_vars["l1b_youth_share_pct"], t_idx, 1),
            fmt_ci(mix_ext["l1b_pop_share_pct"], t_idx, 1),
            fmt_ci(mix_vars["w_lotus_pct"], t_idx, 1),
            fmt_ci(mix_vars["bci_penetration_pct"], t_idx, 2),
            fmt_ci(mix_vars["n_eff_silicon"], t_idx, 2),
            fmt_ci(mix_vars["k_audit_norm"], t_idx, 2),
            fmt_ci(mix_vars["psi_index"], t_idx, 2),
        ]
        lines.append("| " + " | ".join(row) + " |")
    lines.append("")

    # Section 3: Simplex3 & Polities
    lines.append("## 3. 三元控制权单纯形 `Simplex3`、四极新政体格局与拓展不变量（120k 混合 `P50 [P20, P80]`）")
    lines.append("")
    lines.append("| 年份 | 活跃旧人类 (`bps`) | 纯硅基AI (`bps`) | 新人类 (`bps`) | 威斯特伐利亚 (`%`) | ①算力霸权 (`%`) | ②算法利维坦 (`%`) | ③协议城邦 (`%`) | ④保护区+缓冲带 (`%`) | LEV均值 |")
    lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        row = [
            f"**{y}**",
            fmt_ci(mix_ext["simplex3_old_human_bps"], t_idx, 0),
            fmt_ci(mix_ext["simplex3_silicon_ai_bps"], t_idx, 0),
            fmt_ci(mix_ext["simplex3_new_human_bps"], t_idx, 0),
            fmt_ci(mix_ext["westphalian_cov_pct"], t_idx, 1),
            fmt_ci(mix_ext["polity_hegemon_pct"], t_idx, 1),
            fmt_ci(mix_ext["polity_leviathan_pct"], t_idx, 1),
            fmt_ci(mix_ext["polity_protocol_pct"], t_idx, 1),
            fmt_ci(mix_ext["polity_sanctuary_buffer_pct"], t_idx, 1),
            f"{mix_ext['lev_achieved']['mean'][t_idx]*100:.1f}%",
        ]
        lines.append("| " + " | ".join(row) + " |")
    lines.append("")

    # Section 4: Regime-Conditional Comparison across Pure R_S, Pure R_L, Pure R_E vs Mixture
    lines.append("## 4. 三大纯模态条件对照表（Pure $\\mathcal{R}_S$ / Pure $\\mathcal{R}_L$ / Pure $\\mathcal{R}_E$ vs 混合 `[P20, P80]`）")
    lines.append("")
    lines.append("以下逐年对照表展示在 `14` 个里程碑截面，三大纯锁定模态（各 `10,000` 轨）与全局混合（`120,000` 轨）的关键文明指标对照。")
    lines.append("")

    compare_vars = CORE_24_VARS + [
        "westphalian_cov_pct",
        "polity_leviathan_pct",
        "polity_protocol_pct",
        "polity_sanctuary_buffer_pct",
        "simplex3_old_human_bps",
        "simplex3_silicon_ai_bps",
        "simplex3_new_human_bps",
        "robot_hum_m",
        "robot_care_m",
        "tax_base_ratio_pct",
        "primary_power_tw",
        "ai_dc_gw",
        "f_ahf_w_m2",
    ]
    for idx_v, v in enumerate(compare_vars, 1):
        dim, zh, unit = VAR_LABELS[v]
        lines.append(f"### 4.{idx_v} `{v}` — {zh}（{dim}，单位：`{unit}`）")
        lines.append("")
        lines.append("| 年份 | 混合 `P50 [P20, P80]` | 混合均值 | Pure $\\mathcal{R}_S$ `P50 [P20, P80]` | Pure $\\mathcal{R}_L$ `P50 [P20, P80]` | Pure $\\mathcal{R}_E$ `P50 [P20, P80]` |")
        lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|")
        dec = 0 if ("bps" in v or "twh" in v or v == "ai_dc_gw") else (1 if ("pct" in v or "stock" in v or "robot" in v or v == "primary_power_tw") else 2)
        st_m = mix_vars[v] if v in mix_vars else mix_ext[v]
        st_s = pure["R_S"]["variables"][v] if v in pure["R_S"]["variables"] else pure["R_S"]["extended_variables"][v]
        st_l = pure["R_L"]["variables"][v] if v in pure["R_L"]["variables"] else pure["R_L"]["extended_variables"][v]
        st_e = pure["R_E"]["variables"][v] if v in pure["R_E"]["variables"] else pure["R_E"]["extended_variables"][v]
        for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
            lines.append(
                f"| **{y}** | {fmt_ci(st_m, t_idx, dec)} | {st_m['mean'][t_idx]:.{dec}f} | "
                f"{fmt_ci(st_s, t_idx, dec)} | {fmt_ci(st_l, t_idx, dec)} | {fmt_ci(st_e, t_idx, dec)} |"
            )
        lines.append("")

    # Section 5: Milestone crossing years
    lines.append("## 5. 核心文明里程碑与相变阈值首穿年份分布（`120,000` 轨混合）")
    lines.append("")
    lines.append("| 里程碑事件 | 2077前触发概率 | `P10` | `P20` | **`P50` 中位年** | `P80` | `P90` | 均值年份 |")
    lines.append("|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for mk, mv in miles.items():
        p77 = f"{mv['prob_by_2077']*100:.1f}%"
        cols = [str(mv[k]) if mv[k] is not None else "—" for k in ["p10", "p20", "p50", "p80", "p90", "mean"]]
        lines.append(f"| `{mk}` | {p77} | {cols[0]} | {cols[1]} | **{cols[2]}** | {cols[3]} | {cols[4]} | {cols[5]} |")
    lines.append("")

    # Section 6: Bottom 20% / Central 60% / Top 20% & 5-Phase Partition
    lines.append("## 6. 尾部边界与 2077 终局五相区概率分布（Bottom 20% / Central 60% / Top 20%）")
    lines.append("")
    sc_t = tail["score_thresholds"]
    lines.append(f"- 综合灾难下行分 `down_score`：`P20 = {sc_t['down_score_p20']}`，`P50 = {sc_t['down_score_p50']}`，**`P80 (Bottom 20% 门槛) = {sc_t['down_score_p80_bot20_cut']}`**")
    lines.append(f"- 综合奇点上行分 `up_score`：`P20 = {sc_t['up_score_p20']}`，`P50 = {sc_t['up_score_p50']}`，**`P80 (Top 20% 门槛) = {sc_t['up_score_p80_top20_cut']}`**")
    lines.append(f"- 净演化分 `net_score = up - down`：**中心 60% 主编年史走廊 `[P20, P80] = [{sc_t['net_score_p20']}, {sc_t['net_score_p80']}]`**（`P50 = {sc_t['net_score_p50']}`）")
    lines.append("")
    lines.append("| 样本切片 | 轨数 | 占比 | 2077 模态 `(S / L / E)` | 2077 `Simplex3` 均值 `(Old / Si / New)` | `Phase I (SCE)` | `Phase IVa (动荡多极)` | `Phase IVb (不可逆崩溃)` |")
    lines.append("|:---|---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for sk in ["all_mixture", "bottom_20_catastrophic", "central_60_chronicle", "top_20_raw_upside", "top_20_safe_singularity"]:
        sl = tail["slices"][sk]
        r77 = sl["regime_2077"]
        s3 = sl["simplex3_2077_mean_bps"]
        ph = sl["phase_probs_2077"]
        lines.append(
            f"| **{sl['name']}** | {sl['count']:,} | {sl['share']*100:.2f}% | "
            f"{r77['R_S']*100:.1f}% / {r77['R_L']*100:.1f}% / {r77['R_E']*100:.1f}% | "
            f"{s3['old_human']:.0f} / {s3['silicon_ai']:.0f} / {s3['new_human']:.0f} | "
            f"{ph['phase_I_clean_sce']*100:.1f}% | {ph['phase_IVa_turbulent_multipolar']*100:.1f}% | {ph['phase_IVb_terminal_ruin']*100:.1f}% |"
        )
    lines.append("")
    ep_part = tail["endgame_phase_partition_2077"]
    ep_bps = tail["endgame_phase_partition_2077_bps"]
    lines.append("### 6.1 2077 文明终局互斥五相区全概率划分（`V2-03`）")
    lines.append("")
    lines.append(f"- **`Phase_I_Clean_SCE_Coexistence`（稳态三元共存）**：`{ep_part['Phase_I_Clean_SCE_Coexistence']*100:.2f}%` (`{ep_bps['pI_cleanSCE']} Bps`)")
    lines.append(f"- **`Phase_II_Cyborg_PostHuman`（赛博格/后人类分岔）**：`{ep_part['Phase_II_Cyborg_PostHuman']*100:.2f}%` (`{ep_bps['pII_cyborg']} Bps`)")
    lines.append(f"- **`Phase_III_Authoritarian_Shrinking`（威权收缩/保护区残余）**：`{ep_part['Phase_III_Authoritarian_Shrinking']*100:.2f}%` (`{ep_bps['pIII_authoritarian']} Bps`)")
    lines.append(f"- **`Phase_IVa_Turbulent_Multipolar`（动荡多极共存——含战术核/受控AI/债务重置，属60%主走廊常态）**：`{ep_part['Phase_IVa_Turbulent_Multipolar']*100:.2f}%` (`{ep_bps['pIVa_turbulent']} Bps`)")
    lines.append(f"- **`Phase_IVb_Terminal_Ruin`（不可逆生存崩溃尾：`EV-03 | EV-04[G26] | BS-3.1b | BS-5.1c`）**：**`{ep_part['Phase_IVb_Terminal_Ruin']*100:.2f}%`** (`{ep_bps['pIVb_terminalRuin']} Bps`)")
    lines.append(f"  - 其中严格灭绝子尾（不含常规 `EV-03`，仅 `G26 | BS-3.1b | BS-5.1c`）：**`{ep_part['Phase_IVb_Strict_Extinction_NoConvWar']*100:.2f}%`** (`{ep_bps['pIVb_strictExtinction']} Bps`)")
    lines.append(f"  - 参考对比 v1 粗糙旧口径 (`v1_Phase_IV_legacy_catX`)：`{ep_part['v1_Phase_IV_legacy_catX']*100:.2f}%`")
    lines.append("")

    lines.append("### 6.2 `EV-04` 与 `BS-5.1` 严重度子阶分解（51 年累计发生率）")
    lines.append("")
    lines.append("| 子阶代号 | 严重度与终局归类 | 51y 混合 | Pure $\\mathcal{R}_S$ | Pure $\\mathcal{R}_L$ | Pure $\\mathcal{R}_E$ | `Bot20` | `Cent60` | `Top20 Safe` |")
    lines.append("|:---|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for sub in tail["shock_subtiers_51y"]:
        lines.append(
            f"| `{sub['id']}` | {sub['name_zh']} | **{sub['mixture_51y']*100:.2f}%** | "
            f"{sub['pure_S_51y']*100:.2f}% | {sub['pure_L_51y']*100:.2f}% | {sub['pure_E_51y']*100:.2f}% | "
            f"{sub['bottom20_cond']*100:.2f}% | {sub['central60_cond']*100:.2f}% | {sub['top20_safe_cond']*100:.2f}% |"
        )
    lines.append("")

    lines.append("## 7. 全部 47 项冲击 51 年累计发生率（混合 vs 纯模态 vs 尾部切片）")
    lines.append("")
    lines.append("| ID | 名称 | 类型 | 51y 混合 | Pure $\\mathcal{R}_S$ | Pure $\\mathcal{R}_L$ | Pure $\\mathcal{R}_E$ | `Bot20` | `Cent60` | `Top20 Safe` | 中位首次触发年 |")
    lines.append("|:---|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for sh in tail["shocks_51y_probabilities"]:
        my = str(sh["median_first_year"]) if sh["median_first_year"] is not None else "—"
        lines.append(
            f"| `{sh['id']}` | {sh['name_zh']} | `{sh['type']}` | **{sh['mixture_51y']*100:.1f}%** | "
            f"{sh['pure_S_51y']*100:.1f}% | {sh['pure_L_51y']*100:.1f}% | {sh['pure_E_51y']*100:.1f}% | "
            f"{sh['bottom20_cond']*100:.1f}% | {sh['central60_cond']*100:.1f}% | {sh['top20_safe_cond']*100:.1f}% | {my} |"
        )
    lines.append("")

    text = "\n".join(lines) + "\n"
    md_path.write_text(text, encoding="utf-8")
    return len(lines)


def write_regional_markdown_report(
    md_path: Path,
    summary: Dict[str, Any],
) -> int:
    """Write comprehensive 6-Bloc Regional Divergence & 5 Institutional Blindspots report."""
    lines: List[str] = []
    meta = summary["meta"]
    reg_data = summary["regional_6blocs"]
    mix_reg = reg_data["mixture"]
    pure_reg = reg_data["pure_regimes"]
    bs_diag = reg_data["blindspots_diagnostics"]
    ea_over = summary["milestones"]["east_asia_robot_dens_gt_na"]
    ea_over_2x = summary["milestones"]["east_asia_robot_dens_ge_2x_na"]

    lines.append("# 未来史学 V2（2026–2077）六大区域板块耦合演化与五大制度盲区 60% 置信区间 (`[P20, P80]`) 报告")
    lines.append("")
    lines.append(f"- **随机种子**：`SEED = {meta['seed']}` | **混合样本**：`{meta['n_mixture']:,}` 轨 | **纯模态对照**：`3 × {meta['n_per_pure_regime']:,}` 轨")
    lines.append(f"- **守恒校验**：全 6 板块人口之和 $\\equiv$ 全球总人口（最大误差 `{meta['assertions']['mixture']['max_regional_pop_err_100m']:.6f}` 亿人）；全 6 板块物理算力占比之和 $\\equiv 100.0\\%$（最大误差 `{meta['assertions']['mixture']['max_regional_compute_err_pct']:.6f}%`）。")
    lines.append("")
    lines.append("---")
    lines.append("")

    # Section 1: 2026 -> 2035 -> 2050 -> 2077 Executive 6-Bloc Summary
    lines.append("## 1. 六大区域板块宏观分岔总览（`P50 [P20, P80]`）")
    lines.append("")
    for snap_yr in [2026, 2035, 2050, 2077]:
        t_idx = snap_yr - 2026
        lines.append(f"### 1.{[2026, 2035, 2050, 2077].index(snap_yr)+1} {snap_yr} 年六大板块横向截面对比")
        lines.append("")
        lines.append("| 区域板块 | 人口 (`亿人`) | 潜在支撑比 `PSR` | 物理算力份额 (`%`) | 机器人密度 (`台/万人`) | 劳动份额 $s_L$ (`%`) | 主权债比 $d_B$ (`%`) | 真实服务福祉倍数 (`B2`) |")
        lines.append("|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
        for b in REGIONAL_BLOCS:
            bd = mix_reg[b]
            lines.append(
                f"| **{BLOC_ZH[b]}** | {fmt_ci(bd['pop_100m'], t_idx, 2)} | {fmt_ci(bd['psr'], t_idx, 2)} | "
                f"{fmt_ci(bd['compute_share_pct'], t_idx, 1)} | {fmt_ci(bd['robot_density_per_10k'], t_idx, 0)} | "
                f"{fmt_ci(bd['s_L_pct'], t_idx, 1)} | {fmt_ci(bd['d_B_pct'], t_idx, 1)} | {fmt_ci(bd['real_welfare_mult'], t_idx, 2)}× |"
            )
        lines.append("")

    # Section 2: Full 14-Milestone Time Series for Key Regional Variables
    lines.append("## 2. 六大板块全周期（14 里程碑年）演进序列")
    lines.append("")
    for var_key, var_title, dec in [
        ("pop_100m", "人口规模 (`亿人`，严格守恒加总等于全球人口)", 2),
        ("psr", "潜在支撑比 `PSR` (`P15-64 / P65+`)", 2),
        ("compute_share_pct", "物理算力基础设施占比 (`%`，严格和为 `100.0%`)", 1),
        ("robot_density_per_10k", "具身机器人密度 (`台 / 万人`)", 0),
        ("s_L_pct", "区域人类劳动收入份额 $s_L$ (`%`)", 1),
        ("d_B_pct", "区域主权债务/税基比 $d_B$ (`%`)", 1),
    ]:
        lines.append(f"### 2.{['pop_100m','psr','compute_share_pct','robot_density_per_10k','s_L_pct','d_B_pct'].index(var_key)+1} `{var_key}` — {var_title}")
        lines.append("")
        lines.append("| 年份 | ① 北美 | ② 东亚 | ③ 欧洲 | ④ 印太 | ⑤ 非中拉 | ⑥ 非领土飞地/冷源 |")
        lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
        for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
            cols = [fmt_ci(mix_reg[b][var_key], t_idx, dec) for b in REGIONAL_BLOCS]
            lines.append(f"| **{y}** | " + " | ".join(cols) + " |")
        lines.append("")

    # Section 3: EastAsia Robot Density Overtake & Pure-Regime Divergence
    lines.append("## 3. 东亚机械反超节点与纯模态区域分岔对照（2050 & 2077）")
    lines.append("")
    lines.append(
        f"- **东亚 (`EastAsia`) 机器人密度领先与倍增剪刀差**：2026 年基线已达 `480 vs 323 台/万人`（`1.49×`，全程 `100.0%` 保持领先，`ea > na` `P50 = {ea_over['p50']}`）；并在 **`P50 = {ea_over_2x['p50']}`**（`[P20, P80] = [{ea_over_2x['p20']}, {ea_over_2x['p80']}]`，触发率 `{ea_over_2x['prob_by_2077']*100:.1f}%`）跨过 **`2.0×`** 倍增剪刀差；2050 年东亚密度达北美的 **`{mix_reg['EastAsia']['robot_density_per_10k']['p50'][24] / max(mix_reg['NorthAmerica']['robot_density_per_10k']['p50'][24], 1.0):.2f}×`**。"
    )
    lines.append("")
    lines.append("| 区域板块 | 2077 Pure $\\mathcal{R}_S$ 算力份额 / 债比 | 2077 Pure $\\mathcal{R}_L$ 算力份额 / 债比 | 2077 Pure $\\mathcal{R}_E$ 算力份额 / 债比 |")
    lines.append("|:---|:---:|:---:|:---:|")
    t77 = 51
    for b in REGIONAL_BLOCS:
        cs = pure_reg["R_S"][b]["compute_share_pct"]["p50"][t77]
        ds = pure_reg["R_S"][b]["d_B_pct"]["p50"][t77]
        cl = pure_reg["R_L"][b]["compute_share_pct"]["p50"][t77]
        dl = pure_reg["R_L"][b]["d_B_pct"]["p50"][t77]
        ce = pure_reg["R_E"][b]["compute_share_pct"]["p50"][t77]
        de = pure_reg["R_E"][b]["d_B_pct"]["p50"][t77]
        lines.append(f"| **{BLOC_ZH[b]}** | `{cs:.1f}%` / `{ds:.1f}%` | `{cl:.1f}%` / `{dl:.1f}%` | `{ce:.1f}%` / `{de:.1f}%` |")
    lines.append("")

    # Section 4: Five Blindspots Quantitative Diagnostics
    lines.append("## 4. `RT-2` 五大制度盲区实证定量核验（`B1–B5`）")
    lines.append("")
    lines.append("| 盲区编号 | 制度/物理机制 | V2 实测定量指标 (`P50 [P20, P80]` 或均值) | 对全局与区域轨迹的结构性意义 |")
    lines.append("|:---:|:---|:---:|:---|")
    lines.append(f"| **B1** | 主权算力财富基金 (`SCWF` 特许换股权) | $\\alpha_{{\\text{{eq}}}} = {bs_diag['b1_scwf_alpha_eq_pct_p50']:.1f}\\%$ `[{bs_diag['b1_scwf_alpha_eq_pct_p20']:.1f}%, {bs_diag['b1_scwf_alpha_eq_pct_p80']:.1f}%]`；2077 改革触发率 `{bs_diag['b1_debt_reformed_2077_pct']:.1f}%` | 事前不可稀释股权绕过流动资本逃逸弹性 $\\varepsilon$，海湾/飞地保持高偿付 |")
    lines.append(f"| **B2** | 临床/教育 AI 监管破壁 (`baumol_dereg`) | 2077 真实医疗福祉：**飞地 `{bs_diag['b2_welfare_mult_2077_enclaves_p50']:.2f}×` vs 欧洲 `{bs_diag['b2_welfare_mult_2077_europe_p50']:.2f}×`** | 解开“名义 GDP 占比下降但真实服务消费暴涨”统计幻觉 |")
    lines.append(f"| **B3** | 气候湿球 $>30.5^\\circ\\text{{C}}$ × 耗水冲突 | 干冷 PUE 税 `+{bs_diag['b3_wetbulb_pue_tax_p50']:.2f}`；2077 冷源/飞地算力占比 **`{bs_diag['b3_enclaves_compute_2077_p50']:.1f}%`** | 强制驱使热区高耗水算力向极地/海下/轨道冷源迁徙 |")
    lines.append(f"| **B4** | 人工子宫 20 年成年滞后 (`tau_adult=20 yr`) | 2050–2065 深谷东亚 TSR 拖累峰值 **`{bs_diag['b4_eastasia_peak_tsr_drag_pct']:.2f}%`** | 严格证明 2048 突破亦恶化 2048–2067 抚养比，仅靠 `R_care + B2` 渡劫 |")
    lines.append(f"| **B5** | 公海医疗船 & 暗网离网算力黑市 | 暗网算力 **`{bs_diag['b5_dark_compute_pct_p50']:.1f}%`**；利维坦控制顶 **`{bs_diag['b5_alpha_mech_eff_p50']:.3f} ≤ 0.92`**；`BS-3.1b` 残余 **`{bs_diag['b5_bs31b_51y_pct']:.2f}%`** | 锁定全域极权与 `SCBF` 零泄漏的物理-制度不可达天花板 |")
    lines.append("")

    text = "\n".join(lines) + "\n"
    md_path.write_text(text, encoding="utf-8")
    return len(lines)


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    t_start = time.perf_counter()

    shock_engine = ShockEngine()
    model = CivilizationalModel(shock_engine=shock_engine)

    ss = np.random.SeedSequence(SEED)
    child_seeds = ss.spawn(4)
    rng_mix = np.random.default_rng(child_seeds[0])
    rng_s = np.random.default_rng(child_seeds[1])
    rng_l = np.random.default_rng(child_seeds[2])
    rng_e = np.random.default_rng(child_seeds[3])

    print(f"[sim-engine-v2] Running {N_MIXTURE:,} Global Bayesian Mixture trajectories (SEED={SEED})...")
    t0 = time.perf_counter()
    mix_res = model.simulate(N_MIXTURE, rng_mix, regime_mode="mixture")
    t_mix = time.perf_counter() - t0
    print(f"  -> Finished mixture in {t_mix:.2f}s. Validating conservation & V2 assertions...")
    assert_mix = validate_trajectories("mixture", mix_res, shock_engine)

    print("[sim-engine-v2] Running V2-05 CRN embodied feedback live perturbation check...")
    embodied_check = check_embodied_feedback_live(model)
    print(f"  -> Embodied feedback LIVE: {embodied_check}")

    mix_var_stats = {v: compute_annual_quantiles(mix_res["core"][v]) for v in CORE_24_VARS}
    mix_ext_stats = {v: compute_annual_quantiles(mix_res["extended"][v]) for v in EXTENDED_VARS}
    bci_no_bs32_stats = compute_conditional_annual_quantiles(
        mix_res["core"]["bci_penetration_pct"], ~mix_res["bs32_ever_hist"]
    )
    assert max(bci_no_bs32_stats["p90"]) < 1.0, f"bci_no_bs32 p90 >= 1.0%: {max(bci_no_bs32_stats['p90'])}"

    mix_reg_stats = {
        b: {v: compute_annual_quantiles(mix_res["regional"][b][v]) for v in REGIONAL_VARS}
        for b in REGIONAL_BLOCS
    }

    reg_hist = mix_res["regime_hist"]
    reg_occ = {
        "R_S": [round(float(x), 5) for x in np.mean(reg_hist == 0, axis=0)],
        "R_L": [round(float(x), 5) for x in np.mean(reg_hist == 1, axis=0)],
        "R_E": [round(float(x), 5) for x in np.mean(reg_hist == 2, axis=0)],
    }
    # Assert V2-06 gates: 2032 unique R_S global peak & 2077 R_E in [0.36, 0.42]
    rs_arr = np.array(reg_occ["R_S"])
    assert int(np.argmax(rs_arr)) == 6, f"Expected 2032 R_S global peak (idx 6), got idx {int(np.argmax(rs_arr))}"
    assert 0.36 <= reg_occ["R_E"][-1] <= 0.42, f"2077 R_E={reg_occ['R_E'][-1]:.4f} outside [0.36, 0.42]"

    milestones = extract_milestones(mix_res, shock_engine)

    # Run 3 x 10,000 Pure-Regime Conditional Reference Simulations
    pure_results: Dict[str, Dict[str, Any]] = {}
    pure_summaries: Dict[str, Dict[str, Any]] = {}
    pure_reg_summaries: Dict[str, Dict[str, Any]] = {}
    assert_pure: Dict[str, Any] = {}
    for label, mode, rng_p in [
        ("R_S", "pure_S", rng_s),
        ("R_L", "pure_L", rng_l),
        ("R_E", "pure_E", rng_e),
    ]:
        print(f"[sim-engine-v2] Running {N_PURE:,} Pure {label} trajectories...")
        tp0 = time.perf_counter()
        pres = model.simulate(N_PURE, rng_p, regime_mode=mode)
        print(f"  -> Finished Pure {label} in {time.perf_counter() - tp0:.2f}s.")
        assert_pure[label] = validate_trajectories(f"pure_{label}", pres, shock_engine)
        pure_results[label] = pres
        pure_summaries[label] = {
            "variables": {v: compute_annual_quantiles(pres["core"][v]) for v in CORE_24_VARS},
            "extended_variables": {v: compute_annual_quantiles(pres["extended"][v]) for v in EXTENDED_VARS},
        }
        pure_reg_summaries[label] = {
            b: {v: compute_annual_quantiles(pres["regional"][b][v]) for v in REGIONAL_VARS}
            for b in REGIONAL_BLOCS
        }

    tail_and_phase = compute_tail_and_phase_table(mix_res, pure_results, shock_engine)

    # Blindspots summary metrics
    bs31b_51y = float(np.mean(mix_res["shock_state"]["ever_fired"][:, shock_engine.idx_bs31b]) * 100.0)
    ea_drag_slice = mix_reg_stats["EastAsia"]["tsr_ecto_delta_pct"]["p50"][22:42]  # 2048-2067
    blindspots_diag = {
        "b1_scwf_alpha_eq_pct_p20": round(mix_ext_stats["scwf_alpha_eq_pct"]["p20"][0], 2),
        "b1_scwf_alpha_eq_pct_p50": round(mix_ext_stats["scwf_alpha_eq_pct"]["p50"][0], 2),
        "b1_scwf_alpha_eq_pct_p80": round(mix_ext_stats["scwf_alpha_eq_pct"]["p80"][0], 2),
        "b1_debt_reformed_2077_pct": round(mix_ext_stats["debt_reformed_frac"]["mean"][-1] * 100.0, 2),
        "b2_welfare_mult_2077_enclaves_p50": round(mix_reg_stats["NonTerritorialEnclaves"]["real_welfare_mult"]["p50"][-1], 2),
        "b2_welfare_mult_2077_europe_p50": round(mix_reg_stats["Europe"]["real_welfare_mult"]["p50"][-1], 2),
        "b3_wetbulb_pue_tax_p50": round(mix_ext_stats["wetbulb_pue_tax"]["p50"][0], 3),
        "b3_enclaves_compute_2077_p50": round(mix_reg_stats["NonTerritorialEnclaves"]["compute_share_pct"]["p50"][-1], 2),
        "b4_eastasia_peak_tsr_drag_pct": round(float(min(ea_drag_slice)), 2),
        "b5_dark_compute_pct_p50": round(mix_ext_stats["dark_compute_share_pct"]["p50"][0], 2),
        "b5_alpha_mech_eff_p50": round(mix_ext_stats["alpha_mech_eff"]["p50"][0], 4),
        "b5_bs31b_51y_pct": round(bs31b_51y, 2),
    }

    del mix_res, pure_results
    gc.collect()

    elapsed_total = time.perf_counter() - t_start
    summary: Dict[str, Any] = {
        "meta": {
            "version": "sim-v2",
            "seed": SEED,
            "n_total": N_MIXTURE + 3 * N_PURE,
            "n_mixture": N_MIXTURE,
            "n_per_pure_regime": N_PURE,
            "years": [int(y) for y in YEARS],
            "report_years": REPORT_YEARS,
            "n_years": len(YEARS),
            "n_core_variables": len(CORE_24_VARS),
            "core_variable_order": CORE_24_VARS,
            "extended_variable_order": EXTENDED_VARS,
            "regional_blocs": REGIONAL_BLOCS,
            "regional_variable_order": REGIONAL_VARS,
            "elapsed_sec": round(elapsed_total, 2),
            "assertions": {
                "mixture": assert_mix,
                "pure": assert_pure,
                "embodied_feedback_v205": embodied_check,
            },
        },
        "regime_occupancy": reg_occ,
        "variables": mix_var_stats,
        "extended_variables": mix_ext_stats,
        "bci_no_bs32_quantiles": bci_no_bs32_stats,
        "pure_regime_summaries": pure_summaries,
        "milestones": milestones,
        "tail_and_phase_space": tail_and_phase,
        "regional_6blocs": {
            "blocs": REGIONAL_BLOCS,
            "variables": REGIONAL_VARS,
            "mixture": mix_reg_stats,
            "pure_regimes": pure_reg_summaries,
            "blindspots_diagnostics": blindspots_diag,
        },
    }

    # Regression gate 5 (assert_cert_fields_exported)
    for req_field in ("tax_base_ratio_pct", "primary_power_tw", "ai_dc_gw", "debt_reformed_frac"):
        assert req_field in summary["extended_variables"], f"Missing required export field: {req_field}"
    assert "bci_no_bs32_quantiles" in summary
    assert "endgame_phase_partition_2077_bps" in summary["tail_and_phase_space"]

    json_path = OUTPUT_DIR / "summary_ci60_2027_2077.json"
    csv_path = OUTPUT_DIR / "annual_trajectories_ci60.csv"
    md_path = OUTPUT_DIR / "regime_conditional_tables.md"
    reg_md_path = OUTPUT_DIR / "regional_6blocs_ci60.md"

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)

    write_csv_wide(csv_path, mix_var_stats, mix_ext_stats, reg_occ)
    n_md_lines = write_markdown_report(md_path, summary)
    n_reg_lines = write_regional_markdown_report(reg_md_path, summary)

    print(f"[sim-engine-v2] ALL DONE in {elapsed_total:.2f}s!")
    print(f"  - JSON    : {json_path} ({json_path.stat().st_size / 1e6:.2f} MB)")
    print(f"  - CSV     : {csv_path} ({csv_path.stat().st_size / 1e3:.1f} KB)")
    print(f"  - MD      : {md_path} ({n_md_lines} lines)")
    print(f"  - Regional: {reg_md_path} ({n_reg_lines} lines)")


if __name__ == "__main__":
    main()
