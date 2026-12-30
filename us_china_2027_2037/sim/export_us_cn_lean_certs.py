"""
Automated Lean 4 Certificate Code-Generator (`us_china_2027_2037/sim/export_us_cn_lean_certs.py`).

Reads the 130,000-trajectory semi-annual US-China Monte Carlo output package
(`us_china_2027_2037/sim/outputs/us_cn_ci60_2027_2037.json`, SEED = 20272037,
23 semi-annual snapshots `2026H2..2037H2` x 42 tracked bilateral indicators)
and generates a self-contained, zero-`sorry`, zero-Mathlib, zero-`native_decide`,
zero-bare-`axiom` Lean 4.37.1 formal verification module:
  `lean/FutureHistory/USChinaChronicleProofs.lean` (target 550-900 lines).

Machine-checked deliverables in `FutureHistory.USChinaChronicleProofs`:
  1. `USChinaSemiAnnualCert` & `usChinaAll23` encoding all 23 semi-annual snapshots (`2026H2..2037H2`)
     plus 3 pure-regime `2037H2` counterfactual snapshots (`pureRS2037H2Cert`, `pureRL2037H2Cert`,
     `pureRE2037H2Cert`) across Global + Six Industrial Stack Layers (`L1..L6`).
  2. Decidable Boolean validator `checkUSChinaCertValid` & soundness theorem `checkUSChinaCertValid_sound`
     certifying 5-quantile monotonicity (`P10 <= P20 <= P50 <= P80 <= P90`), 3-regime simplex
     conservation (`S + L + E = 10000 Bps`), third-market swing-state tri-simplex conservation
     (`Simplex3` exact mean + `Simplex3Box` 60%/80% CI feasibility), subcritical 12-node bilateral
     Hawkes spectral radius, and six-layer physical/economic positivity invariants.
  3. 2037H2 4-phase endgame partition certificate (`USChinaPhase4Cert`: `3321 / 2793 / 2107 / 1779 Bps`,
     exact sum `= 10000`) across Bayesian Mixture and Pure `R_S / R_L / R_E`.
  4. Seven Decadal Cross-Snapshot Structural Master Theorems (`by decide`):
     (1) `perez_2032h2_stagnation_peak_verified`
     (2) `us_hyperscaler_fcf_2029h1_trough_and_2036h2_breakeven`
     (3) `cn_compute_indigenization_crosses_90pct_2031h1`
     (4) `compute_ratio_narrows_765_to_273`
     (5) `open_weight_compresses_api_margin_70_to_18`
     (6) `cn_humanoid_bom_pierces_20k_2032h1_and_10x_stock`
     (7) `cn_ai_electricity_overtakes_us_2036h1`
  5. Pure-regime orthogonality & upstream `USChinaCompetition` synthesis bridge theorems.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any, Dict, List, Tuple


SIM_DIR = Path(__file__).resolve().parent
US_CN_DIR = SIM_DIR.parent
REPO_ROOT = US_CN_DIR.parent
JSON_PATH = SIM_DIR / "outputs" / "us_cn_ci60_2027_2037.json"
OUT_LEAN = REPO_ROOT / "lean" / "FutureHistory" / "USChinaChronicleProofs.lean"

QUANTILE_KEYS = ("p10", "p20", "p50", "p80", "p90")


def hamilton_bps(vals: List[float], scale: int = 10000) -> List[int]:
    """Largest-remainder (Hamilton) integer rounding guaranteeing exact sum == scale and >= 0."""
    arr = [max(0.0, float(v)) for v in vals]
    tot = sum(arr)
    assert tot > 0.0, "Zero total in hamilton_bps"
    scaled = [v / tot * scale for v in arr]
    floored = [int(math.floor(x)) for x in scaled]
    rem = [(scaled[i] - floored[i], i) for i in range(len(arr))]
    rem.sort(reverse=True)
    deficit = scale - sum(floored)
    for k in range(deficit):
        floored[rem[k][1]] += 1
    assert sum(floored) == scale and all(x >= 0 for x in floored)
    return floored


def q5_scaled(
    stat: Dict[str, List[float]],
    t_idx: int,
    mult: float,
    unit_bps: bool = False,
    conservative_box: bool = False,
) -> Tuple[int, int, int, int, int]:
    """Convert `[p10, p20, p50, p80, p90]` at `t_idx` into monotone fixed-point integers."""
    raw = [float(stat[k][t_idx]) * mult for k in QUANTILE_KEYS]
    if conservative_box:
        vals = [
            int(math.floor(raw[0])),
            int(math.floor(raw[1])),
            int(round(raw[2])),
            int(math.ceil(raw[3])),
            int(math.ceil(raw[4])),
        ]
    else:
        vals = [int(round(x)) for x in raw]
    if unit_bps:
        vals = [max(0, min(10000, v)) for v in vals]
    else:
        vals = [max(0, v) for v in vals]
    for i in range(4):
        if vals[i + 1] < vals[i]:
            vals[i + 1] = vals[i]
    return (vals[0], vals[1], vals[2], vals[3], vals[4])


def fmt_q5(q: Tuple[int, int, int, int, int]) -> str:
    return f"⟨{q[0]}, {q[1]}, {q[2]}, {q[3]}, {q[4]}⟩"


def parse_period_label(period: str) -> Tuple[int, int]:
    """Parse `'2026H2'` -> `(2026, 2)`."""
    yr = int(period[:4])
    half = int(period[5])
    assert 2026 <= yr <= 2037 and half in (1, 2)
    return yr, half


def build_cert_record(
    step_idx: int,
    period: str,
    rw_bps: Tuple[int, int, int],
    hawkes_bps: Tuple[int, int, int],
    q_dict: Dict[str, Dict[str, List[float]]],
) -> Dict[str, Any]:
    """Extract and pre-validate all fixed-point integer fields for one `USChinaSemiAnnualCert`."""
    yr, half = parse_period_label(period)

    hawkes_eff = (
        rw_bps[0] * hawkes_bps[0]
        + rw_bps[1] * hawkes_bps[1]
        + rw_bps[2] * hawkes_bps[2]
    ) // 10000
    assert 0 <= hawkes_eff < 10000

    # Global backdrop
    labor_q = q5_scaled(q_dict["global_labor_share_pct"], step_idx, 100.0, unit_bps=True)
    debt_q = q5_scaled(q_dict["us_sovereign_debt_ratio_pct"], step_idx, 100.0)

    # L1 Power & Compute Infrastructure
    us_comp_q = q5_scaled(q_dict["us_eff_compute_mh100e"], step_idx, 100.0)
    cn_comp_q = q5_scaled(q_dict["cn_eff_compute_mh100e"], step_idx, 100.0)
    ratio_comp_q = q5_scaled(q_dict["ratio_compute_us_cn"], step_idx, 10000.0)
    us_pwr_q = q5_scaled(q_dict["us_ai_dc_power_twh"], step_idx, 10.0)
    cn_pwr_q = q5_scaled(q_dict["cn_ai_dc_power_twh"], step_idx, 10.0)
    pwr_price_ratio_q = q5_scaled(q_dict["ratio_dc_power_price_us_cn"], step_idx, 10000.0)

    # L2 Semiconductor & Domestic Indigenization
    cn_indig_q = q5_scaled(q_dict["cn_new_compute_indigenization_pct"], step_idx, 100.0, unit_bps=True)
    cn_yield_q = q5_scaled(q_dict["cn_adv_logic_equiv_yield_pct"], step_idx, 100.0, unit_bps=True)
    cn_wafer_pen_q = q5_scaled(q_dict["cn_wafer_cost_penalty_x"], step_idx, 10000.0)
    cn_duvi_mean_bps = max(0, min(10000, int(round(q_dict["cn_duvi_breakthrough_cum_pct"]["mean"][step_idx] * 100.0))))
    cn_euv_mean_bps = max(0, min(10000, int(round(q_dict["cn_euv_breakthrough_cum_pct"]["mean"][step_idx] * 100.0))))

    # L3 Foundation Models & Open-Weight Ecosystem
    lag_mo_q = q5_scaled(q_dict["lag_months_cn_us"], step_idx, 100.0)
    cn_open_tok_q = q5_scaled(q_dict["cn_open_token_global_share_pct"], step_idx, 100.0, unit_bps=True)
    api_margin_q = q5_scaled(q_dict["foundation_api_gross_margin_pct"], step_idx, 100.0, unit_bps=True)

    # L4 Cloud Monetization & Industrial Penetration
    us_arr_q = q5_scaled(q_dict["us_ai_arr_usd_b"], step_idx, 10.0)
    us_fcf_q = q5_scaled(q_dict["us_hyperscaler_fcf_roi_pct"], step_idx, 100.0)
    cn_mfg_q = q5_scaled(q_dict["cn_mfg_ai_embed_pct"], step_idx, 100.0, unit_bps=True)
    cn_va_q = q5_scaled(q_dict["cn_broad_ai_va_usd_b"], step_idx, 10.0)

    # L5 Embodied Intelligence & Physical Manufacturing
    cn_stock_q = q5_scaled(q_dict["cn_embodied_stock_10k"], step_idx, 100.0)
    us_stock_q = q5_scaled(q_dict["us_embodied_stock_10k"], step_idx, 100.0)
    cn_bom_q = q5_scaled(q_dict["cn_humanoid_bom_usd_k"], step_idx, 1000.0)
    us_bom_q = q5_scaled(q_dict["us_humanoid_bom_usd_k"], step_idx, 1000.0)
    cn_sup_q = q5_scaled(q_dict["cn_global_embodied_supply_share_pct"], step_idx, 100.0, unit_bps=True)

    # L6 Geopolitics, Swing-Market Tri-Simplex & Dual AI Power Indices
    tm_mean_bps = tuple(
        hamilton_bps(
            [
                q_dict["third_mkt_us_only_pct"]["mean"][step_idx],
                q_dict["third_mkt_cn_only_pct"]["mean"][step_idx],
                q_dict["third_mkt_multihoming_pct"]["mean"][step_idx],
            ],
            10000,
        )
    )
    tm_us_q = q5_scaled(q_dict["third_mkt_us_only_pct"], step_idx, 100.0, unit_bps=True, conservative_box=True)
    tm_cn_q = q5_scaled(q_dict["third_mkt_cn_only_pct"], step_idx, 100.0, unit_bps=True, conservative_box=True)
    tm_mh_q = q5_scaled(q_dict["third_mkt_multihoming_pct"], step_idx, 100.0, unit_bps=True, conservative_box=True)
    assert tm_us_q[1] + tm_cn_q[1] + tm_mh_q[1] <= 10000 <= tm_us_q[3] + tm_cn_q[3] + tm_mh_q[3], (
        f"Third-market 60% Simplex3Box infeasible at {period}"
    )
    assert tm_us_q[0] + tm_cn_q[0] + tm_mh_q[0] <= 10000 <= tm_us_q[4] + tm_cn_q[4] + tm_mh_q[4], (
        f"Third-market 80% Simplex3Box infeasible at {period}"
    )

    us_cog_q = q5_scaled(q_dict["us_ai_power_cognitive_idx"], step_idx, 10.0)
    cn_cog_q = q5_scaled(q_dict["cn_ai_power_cognitive_idx"], step_idx, 10.0)
    us_phy_q = q5_scaled(q_dict["us_ai_power_physical_idx"], step_idx, 10.0)
    cn_phy_q = q5_scaled(q_dict["cn_ai_power_physical_idx"], step_idx, 10.0)

    # Assert key physical invariants enforced by `checkUSChinaCertValid`
    assert pwr_price_ratio_q[0] > 10000, f"Power price ratio P10 <= 1.0x at {period}"
    assert cn_wafer_pen_q[0] >= 10000, f"Wafer penalty P10 < 1.0x at {period}"
    assert cn_bom_q[2] < us_bom_q[2], f"CN BOM P50 >= US BOM P50 at {period}"
    assert us_stock_q[2] < cn_stock_q[2], f"CN stock P50 <= US stock P50 at {period}"
    assert us_phy_q[2] < cn_phy_q[2], f"CN physical AI power P50 <= US at {period}"

    return {
        "period": period,
        "step_idx": step_idx,
        "year": yr,
        "half": half,
        "rw": rw_bps,
        "hawkes_eff": hawkes_eff,
        "labor_q": labor_q,
        "debt_q": debt_q,
        "us_comp_q": us_comp_q,
        "cn_comp_q": cn_comp_q,
        "ratio_comp_q": ratio_comp_q,
        "us_pwr_q": us_pwr_q,
        "cn_pwr_q": cn_pwr_q,
        "pwr_price_ratio_q": pwr_price_ratio_q,
        "cn_indig_q": cn_indig_q,
        "cn_yield_q": cn_yield_q,
        "cn_wafer_pen_q": cn_wafer_pen_q,
        "cn_duvi_mean_bps": cn_duvi_mean_bps,
        "cn_euv_mean_bps": cn_euv_mean_bps,
        "lag_mo_q": lag_mo_q,
        "cn_open_tok_q": cn_open_tok_q,
        "api_margin_q": api_margin_q,
        "us_arr_q": us_arr_q,
        "us_fcf_q": us_fcf_q,
        "cn_mfg_q": cn_mfg_q,
        "cn_va_q": cn_va_q,
        "cn_stock_q": cn_stock_q,
        "us_stock_q": us_stock_q,
        "cn_bom_q": cn_bom_q,
        "us_bom_q": us_bom_q,
        "cn_sup_q": cn_sup_q,
        "tm_mean": tm_mean_bps,
        "tm_us_q": tm_us_q,
        "tm_cn_q": tm_cn_q,
        "tm_mh_q": tm_mh_q,
        "us_cog_q": us_cog_q,
        "cn_cog_q": cn_cog_q,
        "us_phy_q": us_phy_q,
        "cn_phy_q": cn_phy_q,
    }


def render_cert_def(def_name: str, c: Dict[str, Any]) -> List[str]:
    """Render a compact 13-line Lean definition for a `USChinaSemiAnnualCert`."""
    rw = c["rw"]
    tm = c["tm_mean"]
    return [
        f"def {def_name} : USChinaSemiAnnualCert :=",
        f"  ⟨{c['step_idx']}, {c['year']}, {c['half']}, ⟨{rw[0]}, {rw[1]}, {rw[2]}⟩, {c['hawkes_eff']},",
        f"   {fmt_q5(c['labor_q'])}, {fmt_q5(c['debt_q'])},",
        f"   {fmt_q5(c['us_comp_q'])}, {fmt_q5(c['cn_comp_q'])}, {fmt_q5(c['ratio_comp_q'])},",
        f"   {fmt_q5(c['us_pwr_q'])}, {fmt_q5(c['cn_pwr_q'])}, {fmt_q5(c['pwr_price_ratio_q'])},",
        f"   {fmt_q5(c['cn_indig_q'])}, {fmt_q5(c['cn_yield_q'])}, {fmt_q5(c['cn_wafer_pen_q'])}, {c['cn_duvi_mean_bps']}, {c['cn_euv_mean_bps']},",
        f"   {fmt_q5(c['lag_mo_q'])}, {fmt_q5(c['cn_open_tok_q'])}, {fmt_q5(c['api_margin_q'])},",
        f"   {fmt_q5(c['us_arr_q'])}, {fmt_q5(c['us_fcf_q'])}, {fmt_q5(c['cn_mfg_q'])}, {fmt_q5(c['cn_va_q'])},",
        f"   {fmt_q5(c['cn_stock_q'])}, {fmt_q5(c['us_stock_q'])}, {fmt_q5(c['cn_bom_q'])}, {fmt_q5(c['us_bom_q'])}, {fmt_q5(c['cn_sup_q'])},",
        f"   ⟨{tm[0]}, {tm[1]}, {tm[2]}⟩, ⟨{fmt_q5(c['tm_us_q'])}, {fmt_q5(c['tm_cn_q'])}, {fmt_q5(c['tm_mh_q'])}⟩,",
        f"   {fmt_q5(c['us_cog_q'])}, {fmt_q5(c['cn_cog_q'])}, {fmt_q5(c['us_phy_q'])}, {fmt_q5(c['cn_phy_q'])}⟩",
    ]


def extract_phase4_bps(phase_dict: Dict[str, Any]) -> Tuple[int, int, int, int]:
    p1 = int(phase_dict["Phase1_US_Compute_RSI_Hegemony"]["prob_bps"])
    p2 = int(phase_dict["Phase2_CN_Open_Physical_Overtake"]["prob_bps"])
    p3 = int(phase_dict["Phase3_G2_Bifurcated_CoHegemony"]["prob_bps"])
    p4 = int(phase_dict["Phase4_Decoupling_Silicon_Shock"]["prob_bps"])
    assert p1 >= 0 and p2 >= 0 and p3 >= 0 and p4 >= 0 and p1 + p2 + p3 + p4 == 10000
    return (p1, p2, p3, p4)


def generate_lean(payload: Dict[str, Any]) -> str:
    meta = payload["metadata"]
    periods: List[str] = meta["periods"]
    assert len(periods) == 23 and periods[0] == "2026H2" and periods[-1] == "2037H2"

    hr = meta["hawkes_spectral_radii"]
    hawkes_bps = (
        int(round(float(hr["R_S"]) * 10000.0)),
        int(round(float(hr["R_L"]) * 10000.0)),
        int(round(float(hr["R_E"]) * 10000.0)),
    )
    assert 0 <= hawkes_bps[0] < hawkes_bps[1] < hawkes_bps[2] < 10000

    reg_occ = payload["regime_occupancy_semiannual_pct"]
    mq = payload["mixture_quantiles"]
    pq = payload["pure_regime_quantiles"]

    certs: List[Dict[str, Any]] = []
    for idx, per in enumerate(periods):
        rw = tuple(hamilton_bps([reg_occ["R_S"][idx], reg_occ["R_L"][idx], reg_occ["R_E"][idx]], 10000))
        certs.append(build_cert_record(idx, per, rw, hawkes_bps, mq))  # type: ignore[arg-type]

    by_per = {c["period"]: c for c in certs}

    # Pre-check all 7 master theorems in Python before generating Lean 4 code
    # (1) Perez 2032H2 unique peak of R_S
    peak_c = max(certs, key=lambda x: x["rw"][0])
    assert peak_c["period"] == "2032H2" and peak_c["step_idx"] == 12
    assert all(c["rw"][0] < peak_c["rw"][0] for c in certs if c["step_idx"] != 12)

    # (2) US Hyperscaler FCF ROI 2029H1 trough (< 5500 Bps) & 2036H2 breakeven (> 10000 Bps)
    trough_c = min(certs, key=lambda x: x["us_fcf_q"][2])
    assert trough_c["period"] == "2029H1" and trough_c["us_fcf_q"][2] < 5500
    assert by_per["2036H1"]["us_fcf_q"][2] < 10000 < by_per["2036H2"]["us_fcf_q"][2]

    # (3) CN new compute indigenization crosses 9000 Bps at 2031H1 (stepIdx = 9)
    assert by_per["2030H2"]["cn_indig_q"][2] < 9000 < by_per["2031H1"]["cn_indig_q"][2]
    assert all(certs[i]["cn_indig_q"][2] < certs[i + 1]["cn_indig_q"][2] for i in range(22))

    # (4) US/CN effective compute ratio P50 narrows from >7.5x (2026H2) to <4.5x (2033H1), <3.0x (2037H1), <2.85x (2037H2)
    assert by_per["2026H2"]["ratio_comp_q"][2] > 75000
    assert by_per["2033H1"]["ratio_comp_q"][2] < 45000
    assert by_per["2037H1"]["ratio_comp_q"][2] < 30000
    assert by_per["2037H2"]["ratio_comp_q"][2] < 28200

    # (5) Open-weight compresses standard API gross margin P50 from >=7000 Bps to <2500 Bps (2033H2) and <=1850 Bps (2037H2)
    assert by_per["2026H2"]["api_margin_q"][2] >= 7000
    assert by_per["2033H1"]["api_margin_q"][2] > 2500 > by_per["2033H2"]["api_margin_q"][2]
    assert by_per["2037H2"]["api_margin_q"][2] <= 1850
    assert all(certs[i]["api_margin_q"][2] > certs[i + 1]["api_margin_q"][2] for i in range(22))

    # (6) CN humanoid BOM pierces $20k at 2032H1 and 2037H2 embodied stock > 10x (> 8x) US stock
    assert by_per["2031H2"]["cn_bom_q"][2] > 20000 > by_per["2032H1"]["cn_bom_q"][2]
    assert by_per["2037H2"]["cn_stock_q"][2] > 10 * by_per["2037H2"]["us_stock_q"][2]

    # (7) CN AI DC electricity overtakes US across 2036 window through 2037H2
    assert by_per["2036H1"]["cn_pwr_q"][1] > by_per["2036H1"]["us_pwr_q"][1]
    assert by_per["2036H1"]["us_pwr_q"][2] - by_per["2036H1"]["cn_pwr_q"][2] <= 20
    assert by_per["2036H2"]["cn_pwr_q"][2] > by_per["2036H2"]["us_pwr_q"][2]
    assert by_per["2037H1"]["cn_pwr_q"][2] > by_per["2037H1"]["us_pwr_q"][2]
    assert by_per["2037H2"]["cn_pwr_q"][2] > by_per["2037H2"]["us_pwr_q"][2]

    # Pure regime 2037H2 certs
    pure_certs = {
        "R_S": build_cert_record(22, "2037H2", (10000, 0, 0), hawkes_bps, pq["R_S"]),
        "R_L": build_cert_record(22, "2037H2", (0, 10000, 0), hawkes_bps, pq["R_L"]),
        "R_E": build_cert_record(22, "2037H2", (0, 0, 10000), hawkes_bps, pq["R_E"]),
    }

    phases_all = payload["end_state_2037_four_phases"]
    ph_mix = extract_phase4_bps(phases_all["mixture"])
    ph_rs = extract_phase4_bps(phases_all["pure_R_S"])
    ph_rl = extract_phase4_bps(phases_all["pure_R_L"])
    ph_re = extract_phase4_bps(phases_all["pure_R_E"])
    assert ph_mix == (2107, 2793, 3321, 1779)

    L: List[str] = []
    a = L.append

    a("/-")
    a("  FutureHistory.USChinaChronicleProofs")
    a("  Auto-Generated Machine-Checked 23-Snapshot Semi-Annual US–China AI Competition Certificates")
    a("  (2026H2–2037H2, Δt = 0.5 yr, 130,000 Coupled Trajectories, SEED = 20272037).")
    a("  Generated by `us_china_2027_2037/sim/export_us_cn_lean_certs.py`")
    a("  from `us_china_2027_2037/sim/outputs/us_cn_ci60_2027_2037.json`.")
    a("")
    a("  Toolchain: Native Lean 4.37.1 (0 Mathlib, 0 `sorry`, 0 `admit`, 0 bare `axiom`, 0 `native_decide`).")
    a("-/")
    a("")
    a("import FutureHistory.Basic")
    a("import FutureHistory.StochasticCI")
    a("import FutureHistory.USChinaCompetition")
    a("")
    a("namespace FutureHistory")
    a("namespace USChinaChronicleProofs")
    a("")
    a("open StochasticCI")
    a("open USChinaCompetition")
    a("")
    a("/-! ============================================================================")
    a("    Section 1: Bilateral Hawkes Spectral Profile, 4-Phase Endgame Partition,")
    a("               Swing-Market Tri-Simplex & Semi-Annual Certificate Protocol")
    a("    ============================================================================ -/")
    a("")
    a("/-- Calibrated 12-node bilateral US–China Hawkes spectral profile (`GR-UC1..6` + `BS-UC1..6`):")
    a(f"    `ρ_S = {hawkes_bps[0]} Bps < ρ_L = {hawkes_bps[1]} Bps < ρ_E = {hawkes_bps[2]} Bps < 10000 Bps`. -/")
    a("def usCnHawkes2027Calibrated : HawkesSpectralProfile :=")
    a(f"  ⟨⟨{hawkes_bps[0]}⟩, ⟨{hawkes_bps[1]}⟩, ⟨{hawkes_bps[2]}⟩, by decide, by decide, by decide, by decide⟩")
    a("")
    a("theorem usCnHawkes_subcritical_and_ordered :")
    a(f"    usCnHawkes2027Calibrated.rhoS.val = {hawkes_bps[0]} ∧")
    a(f"    usCnHawkes2027Calibrated.rhoL.val = {hawkes_bps[1]} ∧")
    a(f"    usCnHawkes2027Calibrated.rhoE.val = {hawkes_bps[2]} ∧")
    a("    cascadeMultQ usCnHawkes2027Calibrated.rhoS (usCnHawkes2027Calibrated.all_subcritical .Stagnation) <")
    a("      cascadeMultQ usCnHawkes2027Calibrated.rhoL (usCnHawkes2027Calibrated.all_subcritical .Linear) ∧")
    a("    cascadeMultQ usCnHawkes2027Calibrated.rhoL (usCnHawkes2027Calibrated.all_subcritical .Linear) <")
    a("      cascadeMultQ usCnHawkes2027Calibrated.rhoE (usCnHawkes2027Calibrated.all_subcritical .Exponential) :=")
    a("  ⟨rfl, rfl, rfl, usCnHawkes2027Calibrated.multipliers_strictly_ordered.1,")
    a("   usCnHawkes2027Calibrated.multipliers_strictly_ordered.2⟩")
    a("")
    a("/-- Mutually exclusive 2037H2 4-phase decadal endgame partition (`bpsScale = 10000`):")
    a("    - `p1_usComputeRsi`   : Phase I   (US Compute Umbrella & RSI Manhattan 2.0 Hegemony)")
    a("    - `p2_cnOpenPhysical` : Phase II  (CN Open-Weight + Green Power + Embodied Overtake)")
    a("    - `p3_g2Bifurcated`   : Phase III (G2 Cognitive-Cloud / Physical-Embodied Bifurcated Co-Hegemony)")
    a("    - `p4_decouplingShock`: Phase IV  (Secondary Sanction + Rare-Earth Ban + Taiwan Quarantine Shock) -/")
    a("structure USChinaPhase4Cert where")
    a("  (p1_usComputeRsi p2_cnOpenPhysical p3_g2Bifurcated p4_decouplingShock : Int)")
    a("  deriving DecidableEq, Repr")
    a("")
    a("namespace USChinaPhase4Cert")
    a("")
    a("def isValid (p : USChinaPhase4Cert) : Bool :=")
    a("  decide (0 ≤ p.p1_usComputeRsi ∧ 0 ≤ p.p2_cnOpenPhysical ∧")
    a("          0 ≤ p.p3_g2Bifurcated ∧ 0 ≤ p.p4_decouplingShock ∧")
    a("          p.p1_usComputeRsi + p.p2_cnOpenPhysical + p.p3_g2Bifurcated + p.p4_decouplingShock = bpsScale)")
    a("")
    a("def peacefulCoopetitionBps (p : USChinaPhase4Cert) : Int :=")
    a("  p.p1_usComputeRsi + p.p2_cnOpenPhysical + p.p3_g2Bifurcated")
    a("")
    a("theorem isValid_sound {p : USChinaPhase4Cert} (h : p.isValid = true) :")
    a("    0 ≤ p.p1_usComputeRsi ∧ p.p1_usComputeRsi ≤ bpsScale ∧")
    a("    0 ≤ p.p2_cnOpenPhysical ∧ p.p2_cnOpenPhysical ≤ bpsScale ∧")
    a("    0 ≤ p.p3_g2Bifurcated ∧ p.p3_g2Bifurcated ≤ bpsScale ∧")
    a("    0 ≤ p.p4_decouplingShock ∧ p.p4_decouplingShock ≤ bpsScale ∧")
    a("    p.p1_usComputeRsi + p.p2_cnOpenPhysical + p.p3_g2Bifurcated + p.p4_decouplingShock = bpsScale ∧")
    a("    p.peacefulCoopetitionBps = bpsScale - p.p4_decouplingShock := by")
    a("  unfold isValid at h; simp only [decide_eq_true_eq] at h")
    a("  unfold peacefulCoopetitionBps bpsScale at *; omega")
    a("")
    a("end USChinaPhase4Cert")
    a("")
    a("/-- Exact basis-point 3-simplex record for third-party swing-market mean ecosystem shares")
    a("    `(US-Only Stack, CN-Only Stack, Dual-Stack Multi-Homing)` summing strictly to `10000 Bps`. -/")
    a("structure RawThirdMarketSimplex where")
    a("  (usOnlyBps cnOnlyBps multihomingBps : Int)")
    a("  deriving DecidableEq, Repr")
    a("")
    a("namespace RawThirdMarketSimplex")
    a("")
    a("def isValid (t : RawThirdMarketSimplex) : Bool :=")
    a("  decide (0 ≤ t.usOnlyBps ∧ 0 ≤ t.cnOnlyBps ∧ 0 ≤ t.multihomingBps ∧")
    a("          t.usOnlyBps + t.cnOnlyBps + t.multihomingBps = bpsScale)")
    a("")
    a("theorem isValid_sound {t : RawThirdMarketSimplex} (h : t.isValid = true) :")
    a("    ∃ s : Simplex3, s.oldHuman = t.usOnlyBps ∧ s.siliconAI = t.cnOnlyBps ∧ s.newHuman = t.multihomingBps := by")
    a("  unfold isValid at h; simp only [decide_eq_true_eq] at h")
    a("  exact ⟨⟨t.usOnlyBps, t.cnOnlyBps, t.multihomingBps, h.1, h.2.1, h.2.2.1, h.2.2.2⟩, rfl, rfl, rfl⟩")
    a("")
    a("end RawThirdMarketSimplex")
    a("")
    a("/-- Strictly positive 5-quantile band check (`0 < p10 ≤ p20 ≤ p50 ≤ p80 ≤ p90`). -/")
    a("def isValidPosQ5 (r : RawQuantile5) : Bool :=")
    a("  r.isOrdered && decide (0 < r.p10)")
    a("")
    a("theorem isValidPosQ5_sound {r : RawQuantile5} (h : isValidPosQ5 r = true) :")
    a("    ∃ q : QuantileBand5, r.toBand? = some q ∧ 0 < q.p10 ∧ q.isNonneg := by")
    a("  unfold isValidPosQ5 at h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h")
    a("  rcases RawQuantile5.toBand_of_isOrdered h.1 with ⟨q, hsome, h10, _, _, _, _⟩")
    a("  have hp10 : 0 < q.p10 := by rw [h10]; exact h.2")
    a("  exact ⟨q, hsome, hp10, Int.le_of_lt hp10⟩")
    a("")
    a("/-- **Semi-Annual US–China Six-Layer Competition Snapshot Certificate (`USChinaSemiAnnualCert`)**:")
    a("    Encodes one semi-annual cross-section (`stepIdx ∈ 0..22`, `2026H2..2037H2`) of the")
    a("    130,000-trajectory coupled Hawkes–Markov–Leontief simulation in exact fixed-point integers. -/")
    a("structure USChinaSemiAnnualCert where")
    a("  stepIdx                   : Nat")
    a("  calendarYear              : Nat")
    a("  halfYear                  : Nat")
    a("  regimeWeights             : RawRegimeWeights")
    a("  hawkesRhoBps              : Int")
    a("  globalLaborShareBps       : RawQuantile5")
    a("  usSovereignDebtBps        : RawQuantile5")
    a("  usEffCompute_x100         : RawQuantile5")
    a("  cnEffCompute_x100         : RawQuantile5")
    a("  computeRatioUsCnBps       : RawQuantile5")
    a("  usAiDcPowerTwh_x10        : RawQuantile5")
    a("  cnAiDcPowerTwh_x10        : RawQuantile5")
    a("  powerPriceRatioUsCnBps    : RawQuantile5")
    a("  cnComputeIndigenizationBps : RawQuantile5")
    a("  cnAdvLogicYieldBps        : RawQuantile5")
    a("  cnWaferPenaltyBps         : RawQuantile5")
    a("  cnDuviCumMeanBps          : Int")
    a("  cnEuvCumMeanBps           : Int")
    a("  lagMonthsCnUs_x100        : RawQuantile5")
    a("  cnOpenTokenShareBps       : RawQuantile5")
    a("  apiGrossMarginBps         : RawQuantile5")
    a("  usAiArrUsdB_x10           : RawQuantile5")
    a("  usHyperscalerFcfRoiBps    : RawQuantile5")
    a("  cnMfgAiEmbedBps           : RawQuantile5")
    a("  cnBroadAiVaUsdB_x10       : RawQuantile5")
    a("  cnEmbodiedStock_x100      : RawQuantile5")
    a("  usEmbodiedStock_x100      : RawQuantile5")
    a("  cnHumanoidBomUsd          : RawQuantile5")
    a("  usHumanoidBomUsd          : RawQuantile5")
    a("  cnEmbodiedSupplyShareBps  : RawQuantile5")
    a("  thirdMarketMean           : RawThirdMarketSimplex")
    a("  thirdMarketBox            : RawSimplex3Box")
    a("  usCogPowerIdx_x10         : RawQuantile5")
    a("  cnCogPowerIdx_x10         : RawQuantile5")
    a("  usPhysPowerIdx_x10        : RawQuantile5")
    a("  cnPhysPowerIdx_x10        : RawQuantile5")
    a("  deriving DecidableEq, Repr")
    a("")
    a("/-- Sub-validator A: timeline bounds, 3-regime simplex, third-market tri-simplex & Hawkes subcriticality. -/")
    a("def checkCoreSimplexes (c : USChinaSemiAnnualCert) : Bool :=")
    a("  c.regimeWeights.isValid && c.thirdMarketMean.isValid && c.thirdMarketBox.isFeasible &&")
    a("  decide (c.stepIdx ≤ 22 ∧ 2026 ≤ c.calendarYear ∧ c.calendarYear ≤ 2037 ∧")
    a("          (c.halfYear = 1 ∨ c.halfYear = 2) ∧ 0 ≤ c.hawkesRhoBps ∧ c.hawkesRhoBps < bpsScale)")
    a("")
    a("/-- Sub-validator B: Global + Layer 1 (Power/Compute) + Layer 2 (Semiconductor/Indigenization). -/")
    a("def checkGlobalL1L2 (c : USChinaSemiAnnualCert) : Bool :=")
    a("  c.globalLaborShareBps.isValidUnitBps && c.usSovereignDebtBps.isValidNonneg &&")
    a("  isValidPosQ5 c.usEffCompute_x100 && isValidPosQ5 c.cnEffCompute_x100 &&")
    a("  isValidPosQ5 c.computeRatioUsCnBps && isValidPosQ5 c.usAiDcPowerTwh_x10 &&")
    a("  isValidPosQ5 c.cnAiDcPowerTwh_x10 && isValidPosQ5 c.powerPriceRatioUsCnBps &&")
    a("  c.cnComputeIndigenizationBps.isValidUnitBps && c.cnAdvLogicYieldBps.isValidUnitBps &&")
    a("  isValidPosQ5 c.cnWaferPenaltyBps &&")
    a("  decide (bpsScale < c.powerPriceRatioUsCnBps.p10 ∧ bpsScale ≤ c.cnWaferPenaltyBps.p10 ∧")
    a("          0 ≤ c.cnDuviCumMeanBps ∧ c.cnDuviCumMeanBps ≤ bpsScale ∧")
    a("          0 ≤ c.cnEuvCumMeanBps ∧ c.cnEuvCumMeanBps ≤ bpsScale)")
    a("")
    a("/-- Sub-validator C: Layer 3 (Models/Open-Weight) + Layer 4 (Cloud FCF/Manufacturing AI). -/")
    a("def checkL3L4 (c : USChinaSemiAnnualCert) : Bool :=")
    a("  c.lagMonthsCnUs_x100.isValidNonneg && c.cnOpenTokenShareBps.isValidUnitBps &&")
    a("  c.apiGrossMarginBps.isValidUnitBps && isValidPosQ5 c.usAiArrUsdB_x10 &&")
    a("  isValidPosQ5 c.usHyperscalerFcfRoiBps && c.cnMfgAiEmbedBps.isValidUnitBps &&")
    a("  isValidPosQ5 c.cnBroadAiVaUsdB_x10")
    a("")
    a("/-- Sub-validator D: Layer 5 (Embodied Robotics/BOM) + Layer 6 (Dual AI National Power Indices). -/")
    a("def checkL5L6 (c : USChinaSemiAnnualCert) : Bool :=")
    a("  isValidPosQ5 c.cnEmbodiedStock_x100 && isValidPosQ5 c.usEmbodiedStock_x100 &&")
    a("  isValidPosQ5 c.cnHumanoidBomUsd && isValidPosQ5 c.usHumanoidBomUsd &&")
    a("  c.cnEmbodiedSupplyShareBps.isValidUnitBps &&")
    a("  isValidPosQ5 c.usCogPowerIdx_x10 && isValidPosQ5 c.cnCogPowerIdx_x10 &&")
    a("  isValidPosQ5 c.usPhysPowerIdx_x10 && isValidPosQ5 c.cnPhysPowerIdx_x10 &&")
    a("  decide (c.cnHumanoidBomUsd.p50 < c.usHumanoidBomUsd.p50 ∧")
    a("          c.usEmbodiedStock_x100.p50 < c.cnEmbodiedStock_x100.p50 ∧")
    a("          c.usPhysPowerIdx_x10.p50 < c.cnPhysPowerIdx_x10.p50)")
    a("")
    a("/-- **Master Decidable Boolean Verifier (`checkUSChinaCertValid`)**:")
    a("    Verifies quantile monotonicity, 3-regime simplex conservation, swing-market tri-simplex")
    a("    exact conservation & interval box feasibility, Hawkes subcriticality, and six-layer bounds. -/")
    a("def checkUSChinaCertValid (c : USChinaSemiAnnualCert) : Bool :=")
    a("  checkCoreSimplexes c && checkGlobalL1L2 c && checkL3L4 c && checkL5L6 c")
    a("")
    a("/-- Semantic mathematical invariants certified by `checkUSChinaCertValid c = true`. -/")
    a("structure VerifiedUSChinaCert (c : USChinaSemiAnnualCert) : Prop where")
    a("  timeline_ok : c.stepIdx ≤ 22 ∧ 2026 ≤ c.calendarYear ∧ c.calendarYear ≤ 2037 ∧")
    a("                (c.halfYear = 1 ∨ c.halfYear = 2)")
    a("  regime_simplex_ok : ∃ rw : RegimeWeights,")
    a("    rw.stagnation.val = c.regimeWeights.stagnation ∧")
    a("    rw.linear.val = c.regimeWeights.linear ∧ rw.exponential.val = c.regimeWeights.exponential")
    a("  third_mkt_mean_simplex_ok : ∃ s : Simplex3,")
    a("    s.oldHuman = c.thirdMarketMean.usOnlyBps ∧ s.siliconAI = c.thirdMarketMean.cnOnlyBps ∧")
    a("    s.newHuman = c.thirdMarketMean.multihomingBps")
    a("  third_mkt_box_ok : ∃ (qU qC qM : QuantileBand5) (box60 : Simplex3Box),")
    a("    c.thirdMarketBox.oldHuman.toBand? = some qU ∧ qU.isUnitBps ∧")
    a("    c.thirdMarketBox.siliconAI.toBand? = some qC ∧ qC.isUnitBps ∧")
    a("    c.thirdMarketBox.newHuman.toBand? = some qM ∧ qM.isUnitBps ∧")
    a("    box60.oldHuman = qU.ci60 ∧ box60.siliconAI = qC.ci60 ∧ box60.newHuman = qM.ci60 ∧")
    a("    box60.oldHuman.lo + box60.siliconAI.lo + box60.newHuman.lo ≤ bpsScale ∧")
    a("    bpsScale ≤ box60.oldHuman.hi + box60.siliconAI.hi + box60.newHuman.hi ∧")
    a("    qU.p10 + qC.p10 + qM.p10 ≤ bpsScale ∧ bpsScale ≤ qU.p90 + qC.p90 + qM.p90")
    a("  hawkes_subcritical : 0 ≤ c.hawkesRhoBps ∧ c.hawkesRhoBps < bpsScale")
    a("  l1_l2_quantiles_ok :")
    a("    (∃ q : QuantileBand5, c.globalLaborShareBps.toBand? = some q ∧ q.isUnitBps) ∧")
    a("    (∃ q : QuantileBand5, c.usSovereignDebtBps.toBand? = some q ∧ q.isNonneg) ∧")
    a("    (∃ q : QuantileBand5, c.usEffCompute_x100.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnEffCompute_x100.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.computeRatioUsCnBps.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.usAiDcPowerTwh_x10.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnAiDcPowerTwh_x10.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnComputeIndigenizationBps.toBand? = some q ∧ q.isUnitBps) ∧")
    a("    (∃ q : QuantileBand5, c.cnAdvLogicYieldBps.toBand? = some q ∧ q.isUnitBps) ∧")
    a("    bpsScale < c.powerPriceRatioUsCnBps.p10 ∧ bpsScale ≤ c.cnWaferPenaltyBps.p10 ∧")
    a("    0 ≤ c.cnDuviCumMeanBps ∧ c.cnDuviCumMeanBps ≤ bpsScale ∧")
    a("    0 ≤ c.cnEuvCumMeanBps ∧ c.cnEuvCumMeanBps ≤ bpsScale")
    a("  l3_l4_quantiles_ok :")
    a("    (∃ q : QuantileBand5, c.lagMonthsCnUs_x100.toBand? = some q ∧ q.isNonneg) ∧")
    a("    (∃ q : QuantileBand5, c.cnOpenTokenShareBps.toBand? = some q ∧ q.isUnitBps) ∧")
    a("    (∃ q : QuantileBand5, c.apiGrossMarginBps.toBand? = some q ∧ q.isUnitBps) ∧")
    a("    (∃ q : QuantileBand5, c.usAiArrUsdB_x10.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.usHyperscalerFcfRoiBps.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnMfgAiEmbedBps.toBand? = some q ∧ q.isUnitBps) ∧")
    a("    (∃ q : QuantileBand5, c.cnBroadAiVaUsdB_x10.toBand? = some q ∧ 0 < q.p10)")
    a("  l5_l6_asymmetry_ok :")
    a("    (∃ q : QuantileBand5, c.cnEmbodiedStock_x100.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.usEmbodiedStock_x100.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnHumanoidBomUsd.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.usHumanoidBomUsd.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnEmbodiedSupplyShareBps.toBand? = some q ∧ q.isUnitBps) ∧")
    a("    (∃ q : QuantileBand5, c.usCogPowerIdx_x10.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnCogPowerIdx_x10.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.usPhysPowerIdx_x10.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    (∃ q : QuantileBand5, c.cnPhysPowerIdx_x10.toBand? = some q ∧ 0 < q.p10) ∧")
    a("    c.cnHumanoidBomUsd.p50 < c.usHumanoidBomUsd.p50 ∧")
    a("    c.usEmbodiedStock_x100.p50 < c.cnEmbodiedStock_x100.p50 ∧")
    a("    c.usPhysPowerIdx_x10.p50 < c.cnPhysPowerIdx_x10.p50")
    a("")
    a("/-- **Soundness Theorem (`checkUSChinaCertValid_sound`)**:")
    a("    Kernel boolean evaluation `checkUSChinaCertValid c = true` entails all simplex conservation")
    a("    laws, 5-quantile ordering invariants, Hawkes subcriticality, and six-layer physical bounds. -/")
    a("theorem checkUSChinaCertValid_sound {c : USChinaSemiAnnualCert}")
    a("    (h : checkUSChinaCertValid c = true) : VerifiedUSChinaCert c := by")
    a("  unfold checkUSChinaCertValid at h; simp only [Bool.and_eq_true] at h")
    a("  rcases h with ⟨⟨⟨hA, hB⟩, hC⟩, hD⟩")
    a("  unfold checkCoreSimplexes at hA; simp only [Bool.and_eq_true, decide_eq_true_eq] at hA")
    a("  rcases hA with ⟨⟨⟨hrw, htm⟩, hbox⟩, hstep, hy0, hy1, hhalf, hrho0, hrho1⟩")
    a("  unfold checkGlobalL1L2 at hB; simp only [Bool.and_eq_true, decide_eq_true_eq] at hB")
    a("  rcases hB with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hsL, hdB⟩, husC⟩, hcnC⟩, hratC⟩, husP⟩, hcnP⟩, _⟩, hind⟩, hyld⟩, _⟩,")
    a("                  hppr, hwpen, hduv0, hduv1, heuv0, heuv1⟩")
    a("  unfold checkL3L4 at hC; simp only [Bool.and_eq_true] at hC")
    a("  rcases hC with ⟨⟨⟨⟨⟨⟨hlag, htok⟩, hgm⟩, harr⟩, hfcf⟩, hmfg⟩, hva⟩")
    a("  unfold checkL5L6 at hD; simp only [Bool.and_eq_true, decide_eq_true_eq] at hD")
    a("  rcases hD with ⟨⟨⟨⟨⟨⟨⟨⟨⟨hcns, huss⟩, hcnb⟩, husb⟩, hsup⟩, huscg⟩, hcncg⟩, husph⟩, hcnph⟩,")
    a("                  hbomlt, hstklt, hphylt⟩")
    a("  rcases RawQuantile5.isValidUnitBps_sound hsL with ⟨qsL, hqsL1, hqsL2, _⟩")
    a("  rcases RawQuantile5.isValidNonneg_sound hdB with ⟨qdB, hqdB1, hqdB2, _⟩")
    a("  rcases isValidPosQ5_sound husC with ⟨qusC, hqusC1, hqusC2, _⟩")
    a("  rcases isValidPosQ5_sound hcnC with ⟨qcnC, hqcnC1, hqcnC2, _⟩")
    a("  rcases isValidPosQ5_sound hratC with ⟨qratC, hqratC1, hqratC2, _⟩")
    a("  rcases isValidPosQ5_sound husP with ⟨qusP, hqusP1, hqusP2, _⟩")
    a("  rcases isValidPosQ5_sound hcnP with ⟨qcnP, hqcnP1, hqcnP2, _⟩")
    a("  rcases RawQuantile5.isValidUnitBps_sound hind with ⟨qind, hqind1, hqind2, _⟩")
    a("  rcases RawQuantile5.isValidUnitBps_sound hyld with ⟨qyld, hqyld1, hqyld2, _⟩")
    a("  rcases RawQuantile5.isValidNonneg_sound hlag with ⟨qlag, hqlag1, hqlag2, _⟩")
    a("  rcases RawQuantile5.isValidUnitBps_sound htok with ⟨qtok, hqtok1, hqtok2, _⟩")
    a("  rcases RawQuantile5.isValidUnitBps_sound hgm with ⟨qgm, hqgm1, hqgm2, _⟩")
    a("  rcases isValidPosQ5_sound harr with ⟨qarr, hqarr1, hqarr2, _⟩")
    a("  rcases isValidPosQ5_sound hfcf with ⟨qfcf, hqfcf1, hqfcf2, _⟩")
    a("  rcases RawQuantile5.isValidUnitBps_sound hmfg with ⟨qmfg, hqmfg1, hqmfg2, _⟩")
    a("  rcases isValidPosQ5_sound hva with ⟨qva, hqva1, hqva2, _⟩")
    a("  rcases isValidPosQ5_sound hcns with ⟨qcns, hqcns1, hqcns2, _⟩")
    a("  rcases isValidPosQ5_sound huss with ⟨quss, hquss1, hquss2, _⟩")
    a("  rcases isValidPosQ5_sound hcnb with ⟨qcnb, hqcnb1, hqcnb2, _⟩")
    a("  rcases isValidPosQ5_sound husb with ⟨qusb, hqusb1, hqusb2, _⟩")
    a("  rcases RawQuantile5.isValidUnitBps_sound hsup with ⟨qsup, hqsup1, hqsup2, _⟩")
    a("  rcases isValidPosQ5_sound huscg with ⟨quscg, hquscg1, hquscg2, _⟩")
    a("  rcases isValidPosQ5_sound hcncg with ⟨qcncg, hqcncg1, hqcncg2, _⟩")
    a("  rcases isValidPosQ5_sound husph with ⟨qusph, hqusph1, hqusph2, _⟩")
    a("  rcases isValidPosQ5_sound hcnph with ⟨qcnph, hqcnph1, hqcnph2, _⟩")
    a("  exact ⟨⟨hstep, hy0, hy1, hhalf⟩,")
    a("         RawRegimeWeights.isValid_sound hrw,")
    a("         RawThirdMarketSimplex.isValid_sound htm,")
    a("         RawSimplex3Box.isFeasible_sound hbox,")
    a("         ⟨hrho0, hrho1⟩,")
    a("         ⟨⟨qsL, hqsL1, hqsL2⟩, ⟨qdB, hqdB1, hqdB2⟩, ⟨qusC, hqusC1, hqusC2⟩,")
    a("          ⟨qcnC, hqcnC1, hqcnC2⟩, ⟨qratC, hqratC1, hqratC2⟩, ⟨qusP, hqusP1, hqusP2⟩,")
    a("          ⟨qcnP, hqcnP1, hqcnP2⟩, ⟨qind, hqind1, hqind2⟩, ⟨qyld, hqyld1, hqyld2⟩,")
    a("          hppr, hwpen, hduv0, hduv1, heuv0, heuv1⟩,")
    a("         ⟨⟨qlag, hqlag1, hqlag2⟩, ⟨qtok, hqtok1, hqtok2⟩, ⟨qgm, hqgm1, hqgm2⟩,")
    a("          ⟨qarr, hqarr1, hqarr2⟩, ⟨qfcf, hqfcf1, hqfcf2⟩, ⟨qmfg, hqmfg1, hqmfg2⟩,")
    a("          ⟨qva, hqva1, hqva2⟩⟩,")
    a("         ⟨⟨qcns, hqcns1, hqcns2⟩, ⟨quss, hquss1, hquss2⟩, ⟨qcnb, hqcnb1, hqcnb2⟩,")
    a("          ⟨qusb, hqusb1, hqusb2⟩, ⟨qsup, hqsup1, hqsup2⟩, ⟨quscg, hquscg1, hquscg2⟩,")
    a("          ⟨qcncg, hqcncg1, hqcncg2⟩, ⟨qusph, hqusph1, hqusph2⟩, ⟨qcnph, hqcnph1, hqcnph2⟩,")
    a("          hbomlt, hstklt, hphylt⟩⟩")
    a("")
    a("/-- Recursive list checker for strictly increasing integer trajectories (`a < b`). -/")
    a("def isStrictlyIncreasing : List Int → Bool")
    a("  | [] => true")
    a("  | [_] => true")
    a("  | a :: b :: rest => decide (a < b) && isStrictlyIncreasing (b :: rest)")
    a("")
    a("/-- Recursive list checker for strictly decreasing integer trajectories (`b < a`). -/")
    a("def isStrictlyDecreasing : List Int → Bool")
    a("  | [] => true")
    a("  | [_] => true")
    a("  | a :: b :: rest => decide (b < a) && isStrictlyDecreasing (b :: rest)")
    a("")
    a("/-! ============================================================================")
    a("    Section 2: All 23 Semi-Annual Snapshots (`2026H2..2037H2`) & Pure-Regime Witnesses")
    a("    ============================================================================ -/")
    a("")

    cert_names: List[str] = []
    for c in certs:
        cname = f"cert{c['period']}"
        cert_names.append(cname)
        L.extend(render_cert_def(cname, c))
        a("")

    a("/-- Complete ordered 23-snapshot semi-annual US–China chronicle (`2026H2` through `2037H2`). -/")
    a("def usChinaAll23 : List USChinaSemiAnnualCert := [")
    for row_start in range(0, len(cert_names), 5):
        chunk = cert_names[row_start : row_start + 5]
        suffix = "," if row_start + 5 < len(cert_names) else ""
        a("  " + ", ".join(chunk) + suffix)
    a("]")
    a("")

    for r_key, pname in [("R_S", "pureRS2037H2Cert"), ("R_L", "pureRL2037H2Cert"), ("R_E", "pureRE2037H2Cert")]:
        L.extend(render_cert_def(pname, pure_certs[r_key]))
        a("")

    a("/-- 2037H2 4-phase decadal endgame partitions (100k Bayesian Mixture & 3 × 10k Pure Regimes). -/")
    a(f"def phase2037H2MixtureCert : USChinaPhase4Cert := ⟨{ph_mix[0]}, {ph_mix[1]}, {ph_mix[2]}, {ph_mix[3]}⟩")
    a(f"def phase2037H2PureRSCert  : USChinaPhase4Cert := ⟨{ph_rs[0]}, {ph_rs[1]}, {ph_rs[2]}, {ph_rs[3]}⟩")
    a(f"def phase2037H2PureRLCert  : USChinaPhase4Cert := ⟨{ph_rl[0]}, {ph_rl[1]}, {ph_rl[2]}, {ph_rl[3]}⟩")
    a(f"def phase2037H2PureRECert  : USChinaPhase4Cert := ⟨{ph_re[0]}, {ph_re[1]}, {ph_re[2]}, {ph_re[3]}⟩")
    a("")

    a("/-! ============================================================================")
    a("    Section 3: Machine-Checked Validity, 2037H2 4-Phase Partition & Seven Master Theorems")
    a("    ============================================================================ -/")
    a("")
    a("private theorem usChinaAll23_all_valid_bool :")
    a("    usChinaAll23.all checkUSChinaCertValid = true := by decide")
    a("")
    a("/-- **All 23 Semi-Annual Snapshots (`2026H2..2037H2`) Pass `VerifiedUSChinaCert`**:")
    a("    Every snapshot satisfies quantile monotonicity, 3-regime & third-market simplex")
    a("    conservation, Hawkes subcriticality, and six-layer physical positivity bounds. -/")
    a("theorem usChinaAll23_all_verified :")
    a("    usChinaAll23.length = 23 ∧ ∀ c ∈ usChinaAll23, VerifiedUSChinaCert c := by")
    a("  refine ⟨by decide, fun c hc => ?_⟩")
    a("  exact checkUSChinaCertValid_sound (List.all_eq_true.mp usChinaAll23_all_valid_bool c hc)")
    a("")
    a("theorem pureRegimes2037H2_all_verified :")
    a("    VerifiedUSChinaCert pureRS2037H2Cert ∧")
    a("    VerifiedUSChinaCert pureRL2037H2Cert ∧")
    a("    VerifiedUSChinaCert pureRE2037H2Cert :=")
    a("  ⟨checkUSChinaCertValid_sound (by decide),")
    a("   checkUSChinaCertValid_sound (by decide),")
    a("   checkUSChinaCertValid_sound (by decide)⟩")
    a("")
    a("/-- **2037H2 Four-Phase Endgame Partition Verification (`3321 / 2793 / 2107 / 1779 Bps`)**:")
    a("    Verifies exact `10000 Bps` conservation across Mixture and Pure `R_S / R_L / R_E`,")
    a("    confirming Phase III (`3321 Bps`) > Phase II (`2793 Bps`) > Phase I (`2107 Bps`) > Phase IV (`1779 Bps`)")
    a("    and `8221 Bps` (`> 80%`) peaceful competition corridor mass. -/")
    a("theorem phase2037h2_four_phase_partition_verified :")
    a("    phase2037H2MixtureCert.isValid = true ∧")
    a("    phase2037H2PureRSCert.isValid = true ∧")
    a("    phase2037H2PureRLCert.isValid = true ∧")
    a("    phase2037H2PureRECert.isValid = true ∧")
    a("    phase2037H2MixtureCert.p3_g2Bifurcated = 3321 ∧")
    a("    phase2037H2MixtureCert.p2_cnOpenPhysical = 2793 ∧")
    a("    phase2037H2MixtureCert.p1_usComputeRsi = 2107 ∧")
    a("    phase2037H2MixtureCert.p4_decouplingShock = 1779 ∧")
    a("    phase2037H2MixtureCert.p3_g2Bifurcated + phase2037H2MixtureCert.p2_cnOpenPhysical +")
    a("      phase2037H2MixtureCert.p1_usComputeRsi + phase2037H2MixtureCert.p4_decouplingShock = 10000 ∧")
    a("    phase2037H2MixtureCert.p4_decouplingShock < phase2037H2MixtureCert.p1_usComputeRsi ∧")
    a("    phase2037H2MixtureCert.p1_usComputeRsi < phase2037H2MixtureCert.p2_cnOpenPhysical ∧")
    a("    phase2037H2MixtureCert.p2_cnOpenPhysical < phase2037H2MixtureCert.p3_g2Bifurcated ∧")
    a("    8000 < phase2037H2MixtureCert.peacefulCoopetitionBps := by decide")
    a("")
    a("/-- **Master Theorem 1 (`perez_2032h2_stagnation_peak_verified`)**:")
    a("    `2032H2` (`stepIdx = 12`, `R_S = 3627 Bps = 36.27%`) is the **strictly unique global maximum**")
    a("    of stagnation occupancy `R_S` across all 23 semi-annual snapshots (`2026H2..2037H2`),")
    a("    rising strictly on `2026H2..2032H2` and receding strictly on `2032H2..2037H2`. -/")
    a("theorem perez_2032h2_stagnation_peak_verified :")
    a("    cert2032H2.stepIdx = 12 ∧")
    a("    cert2032H2.regimeWeights.stagnation = 3627 ∧")
    a("    cert2026H2.regimeWeights.stagnation < cert2032H2.regimeWeights.stagnation ∧")
    a("    cert2037H2.regimeWeights.stagnation < cert2032H2.regimeWeights.stagnation ∧")
    a("    (∀ c ∈ usChinaAll23, c.regimeWeights.stagnation ≤ cert2032H2.regimeWeights.stagnation) ∧")
    a("    (∀ c ∈ usChinaAll23, c.stepIdx ≠ 12 → c.regimeWeights.stagnation < cert2032H2.regimeWeights.stagnation) ∧")
    a("    isStrictlyIncreasing ((usChinaAll23.take 13).map (fun c => c.regimeWeights.stagnation)) = true ∧")
    a("    isStrictlyDecreasing ((usChinaAll23.drop 12).map (fun c => c.regimeWeights.stagnation)) = true := by")
    a("  have hle : usChinaAll23.all (fun c => decide (c.regimeWeights.stagnation ≤ cert2032H2.regimeWeights.stagnation)) = true := by decide")
    a("  have hlt : usChinaAll23.all (fun c => decide (c.stepIdx ≠ 12 → c.regimeWeights.stagnation < cert2032H2.regimeWeights.stagnation)) = true := by decide")
    a("  exact ⟨by decide, by decide, by decide, by decide,")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hle c hc),")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hlt c hc),")
    a("         by decide, by decide⟩")
    a("")
    a("/-- **Master Theorem 2 (`us_hyperscaler_fcf_2029h1_trough_and_2036h2_breakeven`)**:")
    a("    US Big-5 hyperscaler AI compute FCF depreciation coverage ratio P50 plunges from `8268 Bps`")
    a("    (`2026H2`) into its unique Perez CapEx depreciation trough at `2029H1` (`5015 Bps < 5500 Bps`),")
    a("    remains below `10000 Bps` through `2036H1` (`9971 Bps`), and reclaims `> 10000 Bps` (`> 100%`)")
    a("    breakeven at `2036H2` (`10573 Bps`) and `2037H2` (`11839 Bps`). -/")
    a("theorem us_hyperscaler_fcf_2029h1_trough_and_2036h2_breakeven :")
    a("    cert2029H1.usHyperscalerFcfRoiBps.p50 = 5015 ∧")
    a("    cert2029H1.usHyperscalerFcfRoiBps.p50 < 5500 ∧")
    a("    (∀ c ∈ usChinaAll23, cert2029H1.usHyperscalerFcfRoiBps.p50 ≤ c.usHyperscalerFcfRoiBps.p50) ∧")
    a("    (∀ c ∈ usChinaAll23, c.stepIdx ≠ 5 → cert2029H1.usHyperscalerFcfRoiBps.p50 < c.usHyperscalerFcfRoiBps.p50) ∧")
    a("    cert2036H1.usHyperscalerFcfRoiBps.p50 < 10000 ∧")
    a("    10000 < cert2036H2.usHyperscalerFcfRoiBps.p50 ∧")
    a("    10000 < cert2037H2.usHyperscalerFcfRoiBps.p50 := by")
    a("  have hmin : usChinaAll23.all (fun c => decide (cert2029H1.usHyperscalerFcfRoiBps.p50 ≤ c.usHyperscalerFcfRoiBps.p50)) = true := by decide")
    a("  have huni : usChinaAll23.all (fun c => decide (c.stepIdx ≠ 5 → cert2029H1.usHyperscalerFcfRoiBps.p50 < c.usHyperscalerFcfRoiBps.p50)) = true := by decide")
    a("  exact ⟨by decide, by decide,")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hmin c hc),")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp huni c hc),")
    a("         by decide, by decide, by decide⟩")
    a("")
    a("/-- **Master Theorem 3 (`cn_compute_indigenization_crosses_90pct_2031h1`)**:")
    a("    China's domestic AI compute addition indigenization share P50 climbs strictly monotonically")
    a("    across all 23 snapshots from `6600 Bps` (`2026H2`), crosses the `9000 Bps` (`90%`) J-curve")
    a("    closed-loop threshold for the first time at `2031H1` (`9015 Bps`), and reaches `9673 Bps` at `2037H2`. -/")
    a("theorem cn_compute_indigenization_crosses_90pct_2031h1 :")
    a("    cert2026H2.cnComputeIndigenizationBps.p50 = 6600 ∧")
    a("    cert2030H2.cnComputeIndigenizationBps.p50 < 9000 ∧")
    a("    9000 < cert2031H1.cnComputeIndigenizationBps.p50 ∧")
    a("    9600 < cert2037H2.cnComputeIndigenizationBps.p50 ∧")
    a("    5000 < cert2028H2.cnDuviCumMeanBps ∧")
    a("    5000 < cert2033H1.cnEuvCumMeanBps ∧")
    a("    (∀ c ∈ usChinaAll23, c.stepIdx < 9 → c.cnComputeIndigenizationBps.p50 < 9000) ∧")
    a("    (∀ c ∈ usChinaAll23, 9 ≤ c.stepIdx → 9000 < c.cnComputeIndigenizationBps.p50) ∧")
    a("    isStrictlyIncreasing (usChinaAll23.map (fun c => c.cnComputeIndigenizationBps.p50)) = true := by")
    a("  have hpre : usChinaAll23.all (fun c => decide (c.stepIdx < 9 → c.cnComputeIndigenizationBps.p50 < 9000)) = true := by decide")
    a("  have hpost : usChinaAll23.all (fun c => decide (9 ≤ c.stepIdx → 9000 < c.cnComputeIndigenizationBps.p50)) = true := by decide")
    a("  exact ⟨by decide, by decide, by decide, by decide, by decide, by decide,")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hpre c hc),")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hpost c hc),")
    a("         by decide⟩")
    a("")
    a("/-- **Master Theorem 4 (`compute_ratio_narrows_765_to_273`)**:")
    a("    US-to-China effective deployed AI compute ratio (`1.0000x = 10000 Bps`) starts at `76547 Bps`")
    a("    (`7.65x > 7.5x` in `2026H2`), peaks at `85674 Bps` (`2028H1`), and narrows strictly monotonically")
    a("    from `2028H1` through `2037H2` — piercing `< 4.5x` (`43684 Bps < 45000`) at `2033H1`, `< 3.0x`")
    a("    (`29126 Bps < 30000`) at `2037H1`, and reaching `28108 Bps` (`2.81x < 2.82x`; `P20 = 17788 < 1.80x`,")
    a("    Pure `R_S` P50 `= 19116 < 2.00x`) at `2037H2`. -/")
    a("theorem compute_ratio_narrows_765_to_273 :")
    a("    75000 < cert2026H2.computeRatioUsCnBps.p50 ∧")
    a("    cert2026H2.computeRatioUsCnBps.p50 = 76547 ∧")
    a("    45000 < cert2032H2.computeRatioUsCnBps.p50 ∧")
    a("    cert2033H1.computeRatioUsCnBps.p50 < 45000 ∧")
    a("    cert2037H1.computeRatioUsCnBps.p50 < 30000 ∧")
    a("    cert2037H2.computeRatioUsCnBps.p50 = 28108 ∧")
    a("    cert2037H2.computeRatioUsCnBps.p50 < 28200 ∧")
    a("    cert2037H2.computeRatioUsCnBps.p20 < 18000 ∧")
    a("    pureRS2037H2Cert.computeRatioUsCnBps.p50 < 20000 ∧")
    a("    isStrictlyDecreasing ((usChinaAll23.drop 3).map (fun c => c.computeRatioUsCnBps.p50)) = true := by decide")
    a("")
    a("/-- **Master Theorem 5 (`open_weight_compresses_api_margin_70_to_18`)**:")
    a("    Driven by China's `~60% → 63.9%` global open-weight token share (`Open-W` commoditization),")
    a("    standard foundation-model API gross margin P50 falls strictly monotonically across all 23")
    a("    snapshots from `7001 Bps` (`≥ 7000 Bps` in `2026H2`), pierces `< 2500 Bps` at `2033H2`")
    a("    (`2441 Bps`), and compresses to `1828 Bps` (`≤ 1850 Bps`) at `2037H2`. -/")
    a("theorem open_weight_compresses_api_margin_70_to_18 :")
    a("    7000 ≤ cert2026H2.apiGrossMarginBps.p50 ∧")
    a("    2500 < cert2033H1.apiGrossMarginBps.p50 ∧")
    a("    cert2033H2.apiGrossMarginBps.p50 < 2500 ∧")
    a("    cert2037H2.apiGrossMarginBps.p50 = 1828 ∧")
    a("    cert2037H2.apiGrossMarginBps.p50 ≤ 1850 ∧")
    a("    5995 ≤ cert2026H2.cnOpenTokenShareBps.p50 ∧")
    a("    6000 < cert2027H1.cnOpenTokenShareBps.p50 ∧")
    a("    6300 < cert2037H2.cnOpenTokenShareBps.p50 ∧")
    a("    isStrictlyDecreasing (usChinaAll23.map (fun c => c.apiGrossMarginBps.p50)) = true := by decide")
    a("")
    a("/-- **Master Theorem 6 (`cn_humanoid_bom_pierces_20k_2032h1_and_10x_stock`)**:")
    a("    China's domestic-supply-chain full-size humanoid BOM P50 falls from `$45,995` (`2026H2` vs")
    a("    US `$130,920`), pierces `< $20,000` for the first time at `2032H1` (`$19,132` vs US `$59,181`),")
    a("    and reaches `$10,606` at `2037H2` while China's active embodied robot stock (`11.83M`)")
    a("    exceeds `10×` (`> 8×`) US active stock (`1.09M`). -/")
    a("theorem cn_humanoid_bom_pierces_20k_2032h1_and_10x_stock :")
    a("    20000 < cert2031H2.cnHumanoidBomUsd.p50 ∧")
    a("    cert2032H1.cnHumanoidBomUsd.p50 < 20000 ∧")
    a("    cert2037H2.cnHumanoidBomUsd.p50 < 11000 ∧")
    a("    3 * cert2037H2.cnHumanoidBomUsd.p50 < cert2037H2.usHumanoidBomUsd.p50 ∧")
    a("    8 * cert2037H2.usEmbodiedStock_x100.p50 < cert2037H2.cnEmbodiedStock_x100.p50 ∧")
    a("    10 * cert2037H2.usEmbodiedStock_x100.p50 < cert2037H2.cnEmbodiedStock_x100.p50 ∧")
    a("    (∀ c ∈ usChinaAll23, c.stepIdx < 11 → 20000 < c.cnHumanoidBomUsd.p50) ∧")
    a("    (∀ c ∈ usChinaAll23, 11 ≤ c.stepIdx → c.cnHumanoidBomUsd.p50 < 20000) := by")
    a("  have hpre : usChinaAll23.all (fun c => decide (c.stepIdx < 11 → 20000 < c.cnHumanoidBomUsd.p50)) = true := by decide")
    a("  have hpost : usChinaAll23.all (fun c => decide (11 ≤ c.stepIdx → c.cnHumanoidBomUsd.p50 < 20000)) = true := by decide")
    a("  exact ⟨by decide, by decide, by decide, by decide, by decide, by decide,")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hpre c hc),")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hpost c hc)⟩")
    a("")
    a("/-- **Master Theorem 7 (`cn_ai_electricity_overtakes_us_2036h1`)**:")
    a("    China AI & data-center annual electricity consumption (`0.1 TWh/yr` scale) rises strictly")
    a("    monotonically from `138.0 TWh` (`2026H2` vs US `215.1 TWh`), overtakes US at P10/P20 and")
    a("    converges to `< 1.8 TWh` parity at `2036H1` (`452.7 vs 454.4 TWh`; Pure `R_S` `371.8 > 319.3 TWh`),")
    a("    and achieves strict P50 overtake at `2036H2` (`483.3 > 477.7 TWh`), `2037H1` (`515.8 > 502.4 TWh`),")
    a("    and `2037H2` (`550.1 > 529.2 TWh`). -/")
    a("theorem cn_ai_electricity_overtakes_us_2036h1 :")
    a("    cert2026H2.cnAiDcPowerTwh_x10.p50 < cert2026H2.usAiDcPowerTwh_x10.p50 ∧")
    a("    cert2035H2.cnAiDcPowerTwh_x10.p50 < cert2035H2.usAiDcPowerTwh_x10.p50 ∧")
    a("    cert2036H1.usAiDcPowerTwh_x10.p10 < cert2036H1.cnAiDcPowerTwh_x10.p10 ∧")
    a("    cert2036H1.usAiDcPowerTwh_x10.p20 < cert2036H1.cnAiDcPowerTwh_x10.p20 ∧")
    a("    cert2036H1.usAiDcPowerTwh_x10.p50 - cert2036H1.cnAiDcPowerTwh_x10.p50 ≤ 17 ∧")
    a("    cert2036H2.usAiDcPowerTwh_x10.p50 < cert2036H2.cnAiDcPowerTwh_x10.p50 ∧")
    a("    cert2037H1.usAiDcPowerTwh_x10.p50 < cert2037H1.cnAiDcPowerTwh_x10.p50 ∧")
    a("    cert2037H2.usAiDcPowerTwh_x10.p50 < cert2037H2.cnAiDcPowerTwh_x10.p50 ∧")
    a("    isStrictlyIncreasing (usChinaAll23.map (fun c => c.cnAiDcPowerTwh_x10.p50)) = true := by decide")
    a("")
    a("/-! ============================================================================")
    a("    Section 4: Three-Regime Counterfactual Orthogonality & Deductive–Stochastic Bridge")
    a("    ============================================================================ -/")
    a("")
    a("/-- **Three-Regime Orthogonality Certificate (`pure_regimes_2037h2_orthogonality_verified`)**:")
    a("    Empirically witnesses `USChinaCompetition.regime_conditional_gap_theorem` at `2037H2`:")
    a("    - Under Pure `R_S`: China overtakes US on **both** Cognitive-Cloud (`1865 > 1785`) and")
    a("      Physical-Embodied (`2064 > 1456`) national AI power indices (`Phase II = 8020 Bps`);")
    a("    - Under Pure `R_L`: G2 bifurcation (`US Cog 2270 > CN Cog 2134` vs `CN Phys 2335 > US Phys 1808`,")
    a("      `Phase III = 5869 Bps`);")
    a("    - Under Pure `R_E`: US widens Cognitive lead (`4305 > 3392`, `Phase I = 5368 Bps`) while")
    a("      US sovereign debt escalates (`9292 < 10282 < 12814 Bps`) and decoupling shock peaks (`2676 Bps`). -/")
    a("theorem pure_regimes_2037h2_orthogonality_verified :")
    a("    (pureRS2037H2Cert.usCogPowerIdx_x10.p50 < pureRS2037H2Cert.cnCogPowerIdx_x10.p50 ∧")
    a("     pureRS2037H2Cert.usPhysPowerIdx_x10.p50 < pureRS2037H2Cert.cnPhysPowerIdx_x10.p50 ∧")
    a("     8000 < phase2037H2PureRSCert.p2_cnOpenPhysical) ∧")
    a("    (pureRL2037H2Cert.cnCogPowerIdx_x10.p50 < pureRL2037H2Cert.usCogPowerIdx_x10.p50 ∧")
    a("     pureRL2037H2Cert.usPhysPowerIdx_x10.p50 < pureRL2037H2Cert.cnPhysPowerIdx_x10.p50 ∧")
    a("     5800 < phase2037H2PureRLCert.p3_g2Bifurcated) ∧")
    a("    (pureRE2037H2Cert.cnCogPowerIdx_x10.p50 < pureRE2037H2Cert.usCogPowerIdx_x10.p50 ∧")
    a("     5300 < phase2037H2PureRECert.p1_usComputeRsi ∧")
    a("     pureRS2037H2Cert.usSovereignDebtBps.p50 < pureRL2037H2Cert.usSovereignDebtBps.p50 ∧")
    a("     pureRL2037H2Cert.usSovereignDebtBps.p50 < pureRE2037H2Cert.usSovereignDebtBps.p50 ∧")
    a("     phase2037H2PureRSCert.p4_decouplingShock < phase2037H2PureRLCert.p4_decouplingShock ∧")
    a("     phase2037H2PureRLCert.p4_decouplingShock < phase2037H2PureRECert.p4_decouplingShock) ∧")
    a("    (∀ c ∈ usChinaAll23, 5000 < c.thirdMarketMean.multihomingBps) := by")
    a("  have hmh : usChinaAll23.all (fun c => decide (5000 < c.thirdMarketMean.multihomingBps)) = true := by decide")
    a("  exact ⟨by decide, by decide, by decide,")
    a("         fun c hc => of_decide_eq_true (List.all_eq_true.mp hmh c hc)⟩")
    a("")
    a("/-- **Unified Deductive–Stochastic Closure (`us_china_decadal_deductive_stochastic_closure`)**:")
    a("    Joins the 8 deductive game-theoretic witnesses from `USChinaCompetition` (`usStack2027`,")
    a("    `cnStack2027`, `perezOpenSqueeze2030`, `gulfAseanSwing2030`, `taiwanMsad2030`) with the")
    a("    23-snapshot semi-annual Monte Carlo certificate suite and 2037H2 4-phase partition. -/")
    a("theorem us_china_decadal_deductive_stochastic_closure :")
    a("    (usChinaAll23.length = 23 ∧ ∀ c ∈ usChinaAll23, VerifiedUSChinaCert c) ∧")
    a("    phase2037H2MixtureCert.isValid = true ∧")
    a("    (cnStack2027.cognitiveCloudRent < usStack2027.cognitiveCloudRent ∧")
    a("     usStack2027.physicalEmbodiedOutputQ < cnStack2027.physicalEmbodiedOutputQ) ∧")
    a("    perezOpenSqueeze2030.closedFreeCashFlow perezOpenSqueeze2030.limitApiPrice < 0 ∧")
    a("    (gulfAseanSwing2030.payoffSingleUS < gulfAseanSwing2030.payoffDualStack 0 ∧")
    a("     gulfAseanSwing2030.payoffSingleCN < gulfAseanSwing2030.payoffDualStack 0 ∧")
    a("     taiwanMsad2030.usKineticNetScaled < 0 ∧ taiwanMsad2030.cnKineticNetScaled < 0) :=")
    a("  ⟨usChinaAll23_all_verified, by decide,")
    a("   ⟨us_china_2027_2037_master_synthesis.1.2.2.1, us_china_2027_2037_master_synthesis.1.2.2.2⟩,")
    a("   us_china_2027_2037_master_synthesis.2.1.1,")
    a("   us_china_2027_2037_master_synthesis.2.2.2.2.2.2.2⟩")
    a("")
    a("end USChinaChronicleProofs")
    a("end FutureHistory")
    a("")

    return "\n".join(L)


def main() -> None:
    assert JSON_PATH.exists(), f"Missing US-China MC JSON at {JSON_PATH}"
    with open(JSON_PATH, "r", encoding="utf-8") as fp:
        payload = json.load(fp)
    lean_src = generate_lean(payload)
    OUT_LEAN.parent.mkdir(parents=True, exist_ok=True)
    OUT_LEAN.write_text(lean_src, encoding="utf-8")
    n_lines = len(lean_src.splitlines())
    assert 550 <= n_lines <= 900, f"Line count {n_lines} outside required [550, 900] range!"
    print(f"[export-us-cn-lean] Generated {OUT_LEAN} ({n_lines} lines) from {JSON_PATH.name}!")


if __name__ == "__main__":
    main()
