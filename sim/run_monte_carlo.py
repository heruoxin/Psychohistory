"""
120,000-Trajectory Monte Carlo Runner & 60% Credible Interval [P20, P80] Synthesizer
for Formal Psychohistory (2026-2077).

Runs:
  - 90,000 trajectories: Global Bayesian Mixture (Dirichlet(6.724, 12.352, 8.120) + 3-Epoch Markov + Shock Jumps)
  - 3 x 10,000 trajectories: Pure Regime Conditional Reference Runs (Pure R_S, Pure R_L, Pure R_E)

Validates all conservation & physical invariants, then writes:
  - sim/outputs/summary_ci60_2027_2077.json
  - sim/outputs/annual_trajectories_ci60.csv
  - sim/outputs/regime_conditional_tables.md
"""

from __future__ import annotations

import csv
import gc
import json
import time
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np

from sim.model import CORE_24_VARS, EXTENDED_VARS, YEARS, CivilizationalModel
from sim.shocks import ShockEngine


SEED = 20261229
N_MIXTURE = 90_000
N_PURE = 10_000
OUTPUT_DIR = Path(__file__).resolve().parent / "outputs"

QUANTILE_PROBS = [0.10, 0.20, 0.50, 0.80, 0.90]
QUANTILE_KEYS = ["p10", "p20", "p50", "p80", "p90"]

REPORT_YEARS = [2026, 2030, 2035, 2040, 2045, 2050, 2055, 2060, 2065, 2070, 2077]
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
    "l1b_youth_share_pct": ("D6", "<25岁青年中L1b保护区占比", "%"),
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
}


def compute_annual_quantiles(arr: np.ndarray) -> Dict[str, List[float]]:
    """Compute p10, p20, p50, p80, p90, mean across trajectories for all 52 years."""
    qs = np.quantile(arr.astype(np.float64), QUANTILE_PROBS, axis=0)  # (5, 52)
    means = np.mean(arr.astype(np.float64), axis=0)
    # Enforce monotonicity within float precision & check no inversion
    for k in range(4):
        assert np.all(qs[k] <= qs[k + 1] + 1e-12), f"Quantile inversion at level {k}"
    out: Dict[str, List[float]] = {}
    for idx, key in enumerate(QUANTILE_KEYS):
        out[key] = [round(float(x), 6) for x in qs[idx]]
    out["mean"] = [round(float(x), 6) for x in means]
    return out


def validate_trajectories(label: str, res: Dict[str, Any], shock_engine: ShockEngine) -> Dict[str, Any]:
    """Run hard physical, statistical, and simplex conservation assertions."""
    core = res["core"]
    ext = res["extended"]
    ef = res["shock_state"]["ever_fired"]
    n_traj = ef.shape[0]

    # 1. Zero NaN / Inf across all core & extended variables
    for name, arr in {**core, **ext}.items():
        if not np.all(np.isfinite(arr)):
            raise AssertionError(f"[{label}] Non-finite values detected in {name}")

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

    return {
        "n_trajectories": int(n_traj),
        "zero_nan_inf": True,
        "simplex3_exact_10000_all_cells": True,
        "max_polity_sum_err_pct": round(max_pol_err, 6),
        "max_bci_pct_without_BS32": round(max_bci_no32, 4),
        "max_theta_orb_pct_under_kessler": round(max_orb_kess, 4),
        "max_dy_humanoid_M_without_RTSC": round(max_hum_no_rtsc, 2),
    }


def extract_milestones(res: Dict[str, Any], shock_engine: ShockEngine) -> Dict[str, Dict[str, Any]]:
    """Compute first-crossing year distributions [p10, p20, p50, p80, p90, mean, prob_by_2077]."""
    core = res["core"]
    ext = res["extended"]
    fy = res["shock_state"]["first_year"]
    N = fy.shape[0]

    def cond_stats(mask_2d: np.ndarray) -> Dict[str, Any]:
        # mask_2d: (N, 52) bool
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
        "w_lotus_ge_25pct": cond_stats(core["w_lotus_pct"] >= 25.0),
        "k_audit_lt_0_25_cliff": cond_stats(core["k_audit_norm"] < 0.25),
        "westphalian_lt_50pct": cond_stats(ext["westphalian_cov_pct"] < 50.0),
        "old_human_ctrl_lt_5000bps": cond_stats(ext["simplex3_old_human_bps"] < 5000),
        "old_human_ctrl_lt_2000bps": cond_stats(ext["simplex3_old_human_bps"] < 2000),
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
    """Compute Bottom 20% / Central 60% / Top 20% tail breakdown and end-state phase probabilities."""
    scores = mix_res["scores"]
    down = scores["down_score"]
    up = scores["up_score"]
    net = scores["net_score"]
    cat_x = scores["catastrophic_x"]

    p20_down, p80_down = np.quantile(down, [0.20, 0.80])
    p80_up = np.quantile(up, 0.80)
    p20_net, p80_net = np.quantile(net, [0.20, 0.80])

    bot20 = down >= p80_down
    top20_raw = up >= p80_up
    top20_safe = top20_raw & (~cat_x)
    # Central 60% of net civilizational outcome
    cent60 = (net >= p20_net) & (net <= p80_net)

    reg_2077 = mix_res["regime_hist"][:, -1]
    ext = mix_res["extended"]
    core = mix_res["core"]
    ef = mix_res["shock_state"]["ever_fired"]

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
                "phase1_sce_coexistence": round(float(np.mean(ext["sce_phase1_ok"][mask, -1])), 4),
                "sc2_orbital_broken": round(float(np.mean(ext["sc2_broken"][mask, -1])), 4),
                "catastrophic_X_war_or_ai": round(float(np.mean(cat_x[mask])), 4),
                "cyborg_10pct_plus": round(float(np.mean(core["bci_penetration_pct"][mask, -1] >= 10.0)), 4),
                "lev_achieved": round(float(np.mean(ext["lev_achieved"][mask, -1])), 4),
            },
        }

    # All 47 shocks conditional probabilities
    shocks_table: List[Dict[str, Any]] = []
    fy = mix_res["shock_state"]["first_year"]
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

    # Endgame phase classification (mutually exclusive 4-phase partition of 2077 outcome)
    # Phase IV: Catastrophic War / Existential Collapse (EV-03 | EV-04 | BS-3.1b | BS-5.1)
    # Phase I: SCE Coexistence (not Phase IV & sce_phase1_ok)
    # Phase II: Cyborg / Post-Human Divergence (not Phase IV, not Phase I, bci >= 3% or new_human >= 1500 bps)
    # Phase III: Shrinking / Authoritarian Leviathan / Residual Equilibrium (rest)
    p4_mask = cat_x
    p1_mask = (~p4_mask) & (ext["sce_phase1_ok"][:, -1] > 0.5)
    p2_mask = (~p4_mask) & (~p1_mask) & ((core["bci_penetration_pct"][:, -1] >= 3.0) | (ext["simplex3_new_human_bps"][:, -1] >= 1500))
    p3_mask = (~p4_mask) & (~p1_mask) & (~p2_mask)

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
            "all_mixture": summarize_slice(np.ones(len(down), dtype=bool), "Global Mixture (90k)"),
            "bottom_20_catastrophic": summarize_slice(bot20, "Bottom 20% Catastrophic Tail"),
            "central_60_chronicle": summarize_slice(cent60, "Central 60% Chronicle Corridor"),
            "top_20_raw_upside": summarize_slice(top20_raw, "Top 20% High-Energy Upside (Unfiltered)"),
            "top_20_safe_singularity": summarize_slice(top20_safe, "Top 20% Safe Hyper-Singularity Tail"),
        },
        "endgame_phase_partition_2077": {
            "Phase_I_SCE_Coexistence": round(float(np.mean(p1_mask)), 4),
            "Phase_II_Cyborg_PostHuman_Bifurcation": round(float(np.mean(p2_mask)), 4),
            "Phase_III_Authoritarian_Shrinking_Sanctuary": round(float(np.mean(p3_mask)), 4),
            "Phase_IV_Catastrophic_War_Bio_AI_Collapse": round(float(np.mean(p4_mask)), 4),
        },
        "shocks_51y_probabilities": shocks_table,
    }


def write_csv_wide(
    csv_path: Path,
    mix_var_stats: Dict[str, Dict[str, List[float]]],
    mix_ext_stats: Dict[str, Dict[str, List[float]]],
    reg_occ: Dict[str, List[float]],
) -> None:
    """Write 52-year x 24-core + Simplex3 + Polity wide quantile CSV."""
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
    """Generate comprehensive >=350-line regime-conditional & 60% CI report."""
    lines: List[str] = []
    meta = summary["meta"]
    reg_occ = summary["regime_occupancy"]
    mix_vars = summary["variables"]
    mix_ext = summary["extended_variables"]
    pure = summary["pure_regime_summaries"]
    tail = summary["tail_and_phase_space"]
    miles = summary["milestones"]

    lines.append("# 未来史学（2026–2077）120,000 轨迹耦合随机动力学与 60% 置信区间 (`[P20, P80]`) 数值总表")
    lines.append("")
    lines.append(f"- **随机种子（100% 确定性可复现）**：`SEED = {meta['seed']}`")
    lines.append(f"- **总仿真规模**：`{meta['n_total']:,}` 条完整 52 年（`2026–2077`）耦合随机轨迹")
    lines.append(f"  - **全局贝叶斯混合主模拟**：`{meta['n_mixture']:,}` 轨（`Dirichlet(6.724, 12.352, 8.120)` 锚定 `2472/4542/2986` 先验 + 3-Epoch `M_RESID` + 47 节点 / 137 边 Hawkes + 22 主导冲击瞬时跳变 + Wave 3 `C1..C5` 二阶耦合补丁）")
    lines.append(f"  - **纯模态锁定条件对照模拟**：`3 × {meta['n_per_pure_regime']:,}` 轨（Pure $\\mathcal{{R}}_S$、Pure $\\mathcal{{R}}_L$、Pure $\\mathcal{{R}}_E$）")
    lines.append(f"- **总运行耗时**：`{meta['elapsed_sec']:.2f} s`（NumPy 向量化 + BLAS 矩阵传播）")
    lines.append(f"- **物理与单纯形守恒校验**：`zero_nan_inf = {meta['assertions']['mixture']['zero_nan_inf']}` | `Simplex3 ≡ 10000 bps`（6,240,000 单元 100% 通过）| 无 `BS-3.2` 轨迹最大 BCI 渗透率 = `{meta['assertions']['mixture']['max_bci_pct_without_BS32']:.4f}%`（`< 1.0%` 外科墙铁律）| 凯斯勒下轨道最大份额 = `{meta['assertions']['mixture']['max_theta_orb_pct_under_kessler']:.4f}%`（`≤ 1.0%`）")
    lines.append("")
    lines.append("---")
    lines.append("")

    # Section 1: Regime occupancy
    lines.append("## 1. 三大 AI 演化模态边际占有率演化轨迹（90,000 轨贝叶斯混合）")
    lines.append("")
    lines.append("| 年份 | $\\mathcal{R}_S$ 停滞模态占比 | $\\mathcal{R}_L$ 线性模态占比 | $\\mathcal{R}_E$ 指数模态占比 | 动力学阶段特征 |")
    lines.append("|:---:|:---:|:---:|:---:|:---|")
    stage_notes = {
        2026: "RC07 对数意见池基准锚点 `(0.2472, 0.4542, 0.2986)`",
        2030: "EUV 阶段一/二拥挤与佩雷斯安装期初期震荡",
        2035: "EUV/LPT 硬件瓶颈 + 台海脉冲峰后停滞峰抬升",
        2040: "后 CMOS 光子/M3D 扩散与制度吸收期相持",
        2045: "E2/E3 过渡，RSI 与生物/财政冲击角力",
        2050: "中年期轨道/废热约束与生态分化",
        2055: "技能断代窗口前夕与认知带宽隔离",
        2060: "亚兰道尔可逆计算与非手术 BCI 拉升后期复苏",
        2065: "U 型指数复活与热力学饱和博弈",
        2070: "四极新政体格局稳定成形",
        2077: "终局相区收敛（安全奇点 vs 失控/热战分岔）",
    }
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        rs = reg_occ["R_S"][t_idx] * 100.0
        rl = reg_occ["R_L"][t_idx] * 100.0
        re = reg_occ["R_E"][t_idx] * 100.0
        lines.append(f"| **{y}** | {rs:.2f}% | {rl:.2f}% | {re:.2f}% | {stage_notes[y]} |")
    lines.append("")

    # Section 2: 24 Core variables in Mixture 60% CI [P20, P80] across 11 key years
    lines.append("## 2. 全球贝叶斯混合 60% 置信区间 (`P50 [P20, P80]`) 核心 24 维状态演化总表")
    lines.append("")
    lines.append("### 2.1 维度 D1 与 D4：AI 认知能力、算力能源、轨道份额、具身机器人与城市解耦")
    lines.append("")
    lines.append("| 年份 | AI前沿 (`OOM`) | 制度吸收 $A_{\\text{eff}}$ | 算力耗电 (`TWh`) | 算力占发电 (`%`) | 轨道占比 $\\theta_{\\text{orb}}$ (`%`) | 机器人存量 (`M台`) | 城市解耦 (`%`) |")
    lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        row = [
            f"**{y}**",
            fmt_ci(mix_vars["ai_frontier_oom"], t_idx, 2),
            fmt_ci(mix_vars["a_eff_oom"], t_idx, 2),
            fmt_ci(mix_vars["dc_power_twh"], t_idx, 0),
            fmt_ci(mix_vars["dc_elec_share_pct"], t_idx, 2),
            fmt_ci(mix_vars["theta_orb_pct"], t_idx, 2),
            fmt_ci(mix_vars["robot_stock_m"], t_idx, 1),
            fmt_ci(mix_vars["urban_decoupling_pct"], t_idx, 1),
        ]
        lines.append("| " + " | ".join(row) + " |")
    lines.append("")

    lines.append("### 2.2 维度 D3：宏观增长、任务自动化、分配份额、主权债务、UBI 与 A2A 交易")
    lines.append("")
    lines.append("| 年份 | GDP年增速 (`%`) | GDP累积倍数 | 任务自动化 $\\theta$ (`%`) | 劳动份额 $s_L$ (`%`) | 位置租金 $s_Z$ (`%`) | 主权债比 $d_B$ (`%`) | UBI分红 $\\varphi$ (`%`) | A2A结算 (`%`) |")
    lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        row = [
            f"**{y}**",
            fmt_ci(mix_vars["gdp_growth_pct"], t_idx, 2),
            fmt_ci(mix_vars["gdp_mult"], t_idx, 2),
            fmt_ci(mix_vars["theta_auto_pct"], t_idx, 1),
            fmt_ci(mix_vars["s_L_pct"], t_idx, 1),
            fmt_ci(mix_vars["s_Z_pct"], t_idx, 1),
            fmt_ci(mix_vars["d_B_pct"], t_idx, 1),
            fmt_ci(mix_vars["phi_ubi_pct"], t_idx, 2),
            fmt_ci(mix_vars["a2a_tx_share_pct"], t_idx, 1),
        ]
        lines.append("| " + " | ".join(row) + " |")
    lines.append("")

    lines.append("### 2.3 维度 D2/D5/D6/D7：人口、抚养比、生育分化、食莲者、BCI、硅基生态、审计技能与 PSI")
    lines.append("")
    lines.append("| 年份 | 总人口 (`亿人`) | 后转型PSR | 世俗TFR | L1b青年占比 (`%`) | 食莲退出 $w$ (`%`) | 高带宽BCI (`%`) | 硅基物种 $N_{\\text{eff}}$ | 审计技能 $K_{\\text{audit}}$ | 政治压力 PSI |")
    lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for t_idx, y in zip(REPORT_YEAR_INDICES, REPORT_YEARS):
        row = [
            f"**{y}**",
            fmt_ci(mix_vars["pop_global_100m"], t_idx, 2),
            fmt_ci(mix_vars["psr_post_trans"], t_idx, 2),
            fmt_ci(mix_vars["tfr_secular"], t_idx, 2),
            fmt_ci(mix_vars["l1b_youth_share_pct"], t_idx, 1),
            fmt_ci(mix_vars["w_lotus_pct"], t_idx, 1),
            fmt_ci(mix_vars["bci_penetration_pct"], t_idx, 2),
            fmt_ci(mix_vars["n_eff_silicon"], t_idx, 2),
            fmt_ci(mix_vars["k_audit_norm"], t_idx, 2),
            fmt_ci(mix_vars["psi_index"], t_idx, 2),
        ]
        lines.append("| " + " | ".join(row) + " |")
    lines.append("")

    # Section 3: Simplex3 & Polities & Extended Indicators
    lines.append("## 3. 三元控制权单纯形 `Simplex3`、四极新政体格局与拓展不变量（90k 混合 `P50 [P20, P80]`）")
    lines.append("")
    lines.append("| 年份 | 活跃旧人类 (`bps`) | 纯硅基AI (`bps`) | 新人类 (`bps`) | 威斯特伐利亚 (`%`) | ①算力霸权 (`%`) | ②算法利维坦 (`%`) | ③协议城邦 (`%`) | ④保护区+缓冲带 (`%`) | LEV达成均值 |")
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
    lines.append("以下逐年对照表展示在 `2026 / 2030 / 2035 / 2040 / 2045 / 2050 / 2055 / 2060 / 2065 / 2070 / 2077` 共 11 个关键年份，三大纯锁定模态（各 `10,000` 轨）与全局混合（`90,000` 轨）的关键文明指标对照。")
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
        "f_ahf_w_m2",
    ]
    for v in compare_vars:
        dim, zh, unit = VAR_LABELS[v]
        lines.append(f"### 4.{compare_vars.index(v)+1} `{v}` — {zh}（{dim}，单位：`{unit}`）")
        lines.append("")
        lines.append("| 年份 | 混合 `P50 [P20, P80]` | 混合均值 | Pure $\\mathcal{R}_S$ `P50 [P20, P80]` | Pure $\\mathcal{R}_L$ `P50 [P20, P80]` | Pure $\\mathcal{R}_E$ `P50 [P20, P80]` |")
        lines.append("|:---:|:---:|:---:|:---:|:---:|:---:|")
        dec = 0 if ("bps" in v or "twh" in v) else (1 if ("pct" in v or "stock" in v or "robot" in v) else 2)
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
    lines.append("## 5. 核心文明里程碑与相变阈值首穿年份分布（`90,000` 轨混合）")
    lines.append("")
    lines.append("| 里程碑事件 | 2077前触发概率 | `P10` | `P20` | **`P50` 中位年** | `P80` | `P90` | 均值年份 |")
    lines.append("|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|")
    for mk, mv in miles.items():
        p77 = f"{mv['prob_by_2077']*100:.1f}%"
        cols = [str(mv[k]) if mv[k] is not None else "—" for k in ["p10", "p20", "p50", "p80", "p90", "mean"]]
        lines.append(f"| `{mk}` | {p77} | {cols[0]} | {cols[1]} | **{cols[2]}** | {cols[3]} | {cols[4]} | {cols[5]} |")
    lines.append("")

    # Section 6: Bottom 20% / Central 60% / Top 20% & 47 Shocks Table
    lines.append("## 6. 尾部边界与 2077 终局相区概率分布（Bottom 20% / Central 60% / Top 20%）")
    lines.append("")
    sc_t = tail["score_thresholds"]
    lines.append(f"- 综合灾难下行分 `down_score`：`P20 = {sc_t['down_score_p20']}`，`P50 = {sc_t['down_score_p50']}`，**`P80 (Bottom 20% 门槛) = {sc_t['down_score_p80_bot20_cut']}`**")
    lines.append(f"- 综合奇点上行分 `up_score`：`P20 = {sc_t['up_score_p20']}`，`P50 = {sc_t['up_score_p50']}`，**`P80 (Top 20% 门槛) = {sc_t['up_score_p80_top20_cut']}`**")
    lines.append(f"- 净演化分 `net_score = up - down`：**中心 60% 主编年史走廊 `[P20, P80] = [{sc_t['net_score_p20']}, {sc_t['net_score_p80']}]`**（`P50 = {sc_t['net_score_p50']}`）")
    lines.append("")
    lines.append("| 样本切片 | 轨数 | 占比 | 2077 模态 `(S / L / E)` | 2077 `Simplex3` 均值 `(Old / Si / New)` | 相区I (SCE) | 凯斯勒破SC-2 | 终局灾难X |")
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
            f"{ph['phase1_sce_coexistence']*100:.1f}% | {ph['sc2_orbital_broken']*100:.1f}% | {ph['catastrophic_X_war_or_ai']*100:.1f}% |"
        )
    lines.append("")
    ep_part = tail["endgame_phase_partition_2077"]
    lines.append("### 6.1 2077 文明终局互斥四相区全概率划分")
    lines.append("")
    for pk, pv in ep_part.items():
        lines.append(f"- **`{pk}`**：`{pv*100:.2f}%`")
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


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    t_start = time.perf_counter()

    shock_engine = ShockEngine()
    model = CivilizationalModel(shock_engine=shock_engine)

    # Deterministic child RNGs spawned from SEED = 20261229
    ss = np.random.SeedSequence(SEED)
    child_seeds = ss.spawn(4)
    rng_mix = np.random.default_rng(child_seeds[0])
    rng_s = np.random.default_rng(child_seeds[1])
    rng_l = np.random.default_rng(child_seeds[2])
    rng_e = np.random.default_rng(child_seeds[3])

    print(f"[sim-engine] Running {N_MIXTURE:,} Global Bayesian Mixture trajectories (SEED={SEED})...")
    t0 = time.perf_counter()
    mix_res = model.simulate(N_MIXTURE, rng_mix, regime_mode="mixture")
    t_mix = time.perf_counter() - t0
    print(f"  -> Finished mixture in {t_mix:.2f}s. Validating conservation assertions...")
    assert_mix = validate_trajectories("mixture", mix_res, shock_engine)

    mix_var_stats = {v: compute_annual_quantiles(mix_res["core"][v]) for v in CORE_24_VARS}
    mix_ext_stats = {v: compute_annual_quantiles(mix_res["extended"][v]) for v in EXTENDED_VARS}
    reg_hist = mix_res["regime_hist"]
    reg_occ = {
        "R_S": [round(float(x), 5) for x in np.mean(reg_hist == 0, axis=0)],
        "R_L": [round(float(x), 5) for x in np.mean(reg_hist == 1, axis=0)],
        "R_E": [round(float(x), 5) for x in np.mean(reg_hist == 2, axis=0)],
    }
    milestones = extract_milestones(mix_res, shock_engine)

    # Run 3 x 10,000 Pure-Regime Conditional Reference Simulations
    pure_results: Dict[str, Dict[str, Any]] = {}
    pure_summaries: Dict[str, Dict[str, Any]] = {}
    assert_pure: Dict[str, Any] = {}
    for label, mode, rng_p in [
        ("R_S", "pure_S", rng_s),
        ("R_L", "pure_L", rng_l),
        ("R_E", "pure_E", rng_e),
    ]:
        print(f"[sim-engine] Running {N_PURE:,} Pure {label} trajectories...")
        tp0 = time.perf_counter()
        pres = model.simulate(N_PURE, rng_p, regime_mode=mode)
        print(f"  -> Finished Pure {label} in {time.perf_counter() - tp0:.2f}s.")
        assert_pure[label] = validate_trajectories(f"pure_{label}", pres, shock_engine)
        pure_results[label] = pres
        pure_summaries[label] = {
            "variables": {v: compute_annual_quantiles(pres["core"][v]) for v in CORE_24_VARS},
            "extended_variables": {v: compute_annual_quantiles(pres["extended"][v]) for v in EXTENDED_VARS},
        }

    tail_and_phase = compute_tail_and_phase_table(mix_res, pure_results, shock_engine)

    # Free heavy trajectory arrays
    del mix_res, pure_results
    gc.collect()

    elapsed_total = time.perf_counter() - t_start
    summary: Dict[str, Any] = {
        "meta": {
            "seed": SEED,
            "n_total": N_MIXTURE + 3 * N_PURE,
            "n_mixture": N_MIXTURE,
            "n_per_pure_regime": N_PURE,
            "years": [int(y) for y in YEARS],
            "n_years": len(YEARS),
            "n_core_variables": len(CORE_24_VARS),
            "core_variable_order": CORE_24_VARS,
            "extended_variable_order": EXTENDED_VARS,
            "elapsed_sec": round(elapsed_total, 2),
            "assertions": {
                "mixture": assert_mix,
                "pure": assert_pure,
            },
        },
        "regime_occupancy": reg_occ,
        "variables": mix_var_stats,
        "extended_variables": mix_ext_stats,
        "pure_regime_summaries": pure_summaries,
        "milestones": milestones,
        "tail_and_phase_space": tail_and_phase,
    }

    json_path = OUTPUT_DIR / "summary_ci60_2027_2077.json"
    csv_path = OUTPUT_DIR / "annual_trajectories_ci60.csv"
    md_path = OUTPUT_DIR / "regime_conditional_tables.md"

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)

    write_csv_wide(csv_path, mix_var_stats, mix_ext_stats, reg_occ)
    n_md_lines = write_markdown_report(md_path, summary)

    print(f"[sim-engine] ALL DONE in {elapsed_total:.2f}s!")
    print(f"  - JSON: {json_path} ({json_path.stat().st_size / 1e6:.2f} MB)")
    print(f"  - CSV : {csv_path} ({csv_path.stat().st_size / 1e3:.1f} KB)")
    print(f"  - MD  : {md_path} ({n_md_lines} lines)")


if __name__ == "__main__":
    main()
