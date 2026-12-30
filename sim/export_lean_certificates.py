"""
Automated Lean 4 Certificate Code-Generator (`sim/export_lean_certificates.py`).

Reads V2 Monte Carlo outputs (`sim/outputs/summary_ci60_2027_2077.json`) and generates
a self-contained, zero-`sorry`, zero-Mathlib Lean 4.37.1 module:
  `lean/FutureHistory/ChronicleProofs.lean` (target 500-900 lines).

Verifies all 52 annual civilizational snapshots (2026..2077), 14 milestone certificates,
3 pure-regime 2077 counterfactual certificates, 5-phase endgame partition (`PhasePartition5Cert`),
6-bloc regional compute conservation & EastAsia robot overtake, and cross-epoch structural theorems.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any, Dict, List, Tuple


ROOT = Path(__file__).resolve().parent.parent
SUMMARY_PATH = ROOT / "sim" / "outputs" / "summary_ci60_2027_2077.json"
OUT_LEAN = ROOT / "lean" / "FutureHistory" / "ChronicleProofs.lean"

MILESTONE_YEARS = [2026, 2028, 2030, 2032, 2035, 2040, 2045, 2050, 2055, 2060, 2065, 2070, 2075, 2077]
HAWKES_WEIGHTS = (2951, 4099, 5246)  # Matches StochasticCI.hawkes2026Calibrated


def hamilton_bps(vals: List[float], scale: int = 10000) -> List[int]:
    """Largest-remainder integer rounding guaranteeing sum == scale and >= 0."""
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


def q5_from_pct(stat: Dict[str, List[float]], t_idx: int, unit_bps: bool = True, conservative_bounds: bool = False) -> Tuple[int, int, int, int, int]:
    """Convert percentage quantiles at year index `t_idx` into monotone basis points (1% = 100 bps)."""
    raw = [stat[k][t_idx] * 100.0 for k in ("p10", "p20", "p50", "p80", "p90")]
    if conservative_bounds:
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
    return tuple(vals)  # type: ignore[return-value]


def q5_from_bps(stat: Dict[str, List[float]], t_idx: int) -> Tuple[int, int, int, int, int]:
    """Convert bps quantiles at `t_idx` into conservative monotone integer bounds in [0, 10000]."""
    raw = [stat[k][t_idx] for k in ("p10", "p20", "p50", "p80", "p90")]
    vals = [
        int(math.floor(raw[0])),
        int(math.floor(raw[1])),
        int(round(raw[2])),
        int(math.ceil(raw[3])),
        int(math.ceil(raw[4])),
    ]
    vals = [max(0, min(10000, v)) for v in vals]
    for i in range(4):
        if vals[i + 1] < vals[i]:
            vals[i + 1] = vals[i]
    return tuple(vals)  # type: ignore[return-value]


def fmt_q5(q: Tuple[int, int, int, int, int]) -> str:
    return f"⟨{q[0]}, {q[1]}, {q[2]}, {q[3]}, {q[4]}⟩"


def build_snapshot_dict(
    year: int,
    t_idx: int,
    rw_tuple: Tuple[int, int, int],
    vars_dict: Dict[str, Any],
    ext_dict: Dict[str, Any],
    bci_no32_dict: Dict[str, Any] | None,
) -> Dict[str, Any]:
    """Extract and validate all integer fields for a CivilizationalSnapshotCert + SnapshotV2Extras."""
    dc_q = q5_from_pct(vars_dict["dc_elec_share_pct"], t_idx, unit_bps=True)
    sl_q = q5_from_pct(vars_dict["s_L_pct"], t_idx, unit_bps=True)
    db_q = q5_from_pct(vars_dict["d_B_pct"], t_idx, unit_bps=False)
    tb_q = q5_from_pct(ext_dict["tax_base_ratio_pct"], t_idx, unit_bps=True)
    bci_q = q5_from_pct(vars_dict["bci_penetration_pct"], t_idx, unit_bps=True)
    l1b_q = q5_from_pct(vars_dict["l1b_youth_share_pct"], t_idx, unit_bps=True)

    old_q = q5_from_bps(ext_dict["simplex3_old_human_bps"], t_idx)
    si_q = q5_from_bps(ext_dict["simplex3_silicon_ai_bps"], t_idx)
    new_q = q5_from_bps(ext_dict["simplex3_new_human_bps"], t_idx)

    # Assert RawSimplex3Box feasibility
    assert old_q[1] + si_q[1] + new_q[1] <= 10000 <= old_q[3] + si_q[3] + new_q[3], f"Simplex3 P20/P80 infeasible at {year}"
    assert old_q[0] + si_q[0] + new_q[0] <= 10000 <= old_q[4] + si_q[4] + new_q[4], f"Simplex3 P10/P90 infeasible at {year}"

    prim_tw_x100 = int(round(ext_dict["primary_power_tw"]["p50"][t_idx] * 100.0))
    ai_dc_gw = max(1, int(round(ext_dict["ai_dc_gw"]["p50"][t_idx])))
    bio_crit_x100 = 51000
    sanc_floor = 2500
    assert 0 < ai_dc_gw and 0 < prim_tw_x100
    assert ai_dc_gw * 100 <= prim_tw_x100 * 1000, f"aiDcPowerGW > primaryPowerTW at {year}"
    assert prim_tw_x100 < bio_crit_x100, f"primaryPowerTW >= 510 TW at {year}"
    assert sanc_floor <= old_q[3], f"oldHuman.p80 < sanctuaryFloorBps at {year}: {old_q[3]}"

    hawkes_rho = (
        rw_tuple[0] * HAWKES_WEIGHTS[0]
        + rw_tuple[1] * HAWKES_WEIGHTS[1]
        + rw_tuple[2] * HAWKES_WEIGHTS[2]
    ) // 10000
    assert 0 <= hawkes_rho < 10000

    bci_no32_p90_bps = (
        int(math.ceil(bci_no32_dict["p90"][t_idx] * 100.0))
        if bci_no32_dict is not None
        else min(99, bci_q[4])
    )
    assert 0 <= bci_no32_p90_bps < 100, f"Surgical wall breached at {year}: {bci_no32_p90_bps}"
    debt_reset_bps = max(0, min(10000, int(round(ext_dict["debt_reformed_frac"]["mean"][t_idx] * 10000.0))))
    l1b_pop_p50_bps = max(0, min(10000, int(round(ext_dict["l1b_pop_share_pct"]["p50"][t_idx] * 100.0))))

    return {
        "year": year,
        "year_offset": 0 if year == 2026 else (year - 2027),
        "is_base2026": "true" if year == 2026 else "false",
        "rw": rw_tuple,
        "dc_q": dc_q,
        "sl_q": sl_q,
        "db_q": db_q,
        "tb_q": tb_q,
        "bci_q": bci_q,
        "l1b_q": l1b_q,
        "old_q": old_q,
        "si_q": si_q,
        "new_q": new_q,
        "prim_tw_x100": prim_tw_x100,
        "ai_dc_gw": ai_dc_gw,
        "bio_crit_x100": bio_crit_x100,
        "sanc_floor": sanc_floor,
        "hawkes_rho": hawkes_rho,
        "bci_no32_p90_bps": bci_no32_p90_bps,
        "debt_reset_bps": debt_reset_bps,
        "l1b_pop_p50_bps": l1b_pop_p50_bps,
    }


def render_cert_expr(s: Dict[str, Any]) -> str:
    yo = "YearOffset.first" if s["year"] == 2026 else f"⟨{s['year_offset']}, by decide⟩"
    rw = s["rw"]
    return (
        f"{{ yearOffset := {yo}, isBaseline2026 := {s['is_base2026']},\n"
        f"    regimeWeights := ⟨{rw[0]}, {rw[1]}, {rw[2]}⟩,\n"
        f"    dcElecShareBps := {fmt_q5(s['dc_q'])},\n"
        f"    laborShareBps := {fmt_q5(s['sl_q'])},\n"
        f"    debtToGdpBps := {fmt_q5(s['db_q'])},\n"
        f"    taxBaseRatioBps := {fmt_q5(s['tb_q'])},\n"
        f"    bciPenetrationBps := {fmt_q5(s['bci_q'])},\n"
        f"    youthShareL1bBps := {fmt_q5(s['l1b_q'])},\n"
        f"    tripartiteCtrl := ⟨{fmt_q5(s['old_q'])}, {fmt_q5(s['si_q'])}, {fmt_q5(s['new_q'])}⟩,\n"
        f"    primaryPowerTW_x100 := {s['prim_tw_x100']}, aiDcPowerGW := {s['ai_dc_gw']}, bioHeatCritTW_x100 := {s['bio_crit_x100']},\n"
        f"    sanctuaryFloorBps := {s['sanc_floor']}, hawkesRhoBps := {s['hawkes_rho']} }}"
    )


def render_compact_entry(s: Dict[str, Any]) -> str:
    yo = "YearOffset.first" if s["year"] == 2026 else f"⟨{s['year_offset']}, by decide⟩"
    rw = s["rw"]
    return (
        f"  ⟨⟨{yo}, {s['is_base2026']}, ⟨{rw[0]}, {rw[1]}, {rw[2]}⟩,\n"
        f"    {fmt_q5(s['dc_q'])}, {fmt_q5(s['sl_q'])}, {fmt_q5(s['db_q'])},\n"
        f"    {fmt_q5(s['tb_q'])}, {fmt_q5(s['bci_q'])}, {fmt_q5(s['l1b_q'])},\n"
        f"    ⟨{fmt_q5(s['old_q'])}, {fmt_q5(s['si_q'])}, {fmt_q5(s['new_q'])}⟩,\n"
        f"    {s['prim_tw_x100']}, {s['ai_dc_gw']}, {s['bio_crit_x100']}, {s['sanc_floor']}, {s['hawkes_rho']}⟩,\n"
        f"   {s['year']}, {s['bci_no32_p90_bps']}, {s['debt_reset_bps']}, {s['l1b_pop_p50_bps']}⟩"
    )


def generate_lean(summary: Dict[str, Any]) -> str:
    years = summary["meta"]["years"]
    reg_occ = summary["regime_occupancy"]
    vars_m = summary["variables"]
    ext_m = summary["extended_variables"]
    bci_no32 = summary["bci_no_bs32_quantiles"]
    pure_s = summary["pure_regime_summaries"]
    tail = summary["tail_and_phase_space"]
    ph_bps = tail["endgame_phase_partition_2077_bps"]
    reg_blocs = summary["regional_6blocs"]

    snapshots: List[Dict[str, Any]] = []
    for t_idx, yr in enumerate(years):
        rw = tuple(hamilton_bps([reg_occ["R_S"][t_idx], reg_occ["R_L"][t_idx], reg_occ["R_E"][t_idx]], 10000))
        snapshots.append(build_snapshot_dict(int(yr), t_idx, rw, vars_m, ext_m, bci_no32))  # type: ignore[arg-type]

    # Verify cross-epoch empirical properties before code generation
    snap_by_yr = {s["year"]: s for s in snapshots}
    peak_rs_yr = max(snapshots, key=lambda s: s["rw"][0])["year"]
    assert peak_rs_yr == 2032, f"Expected 2032 R_S peak, got {peak_rs_yr}"
    assert snap_by_yr[2035]["sl_q"][2] + 350 <= snap_by_yr[2026]["sl_q"][2]
    assert snap_by_yr[2077]["sl_q"][2] + 1800 < snap_by_yr[2026]["sl_q"][2]
    assert snap_by_yr[2055]["old_q"][2] > 5000 and snap_by_yr[2065]["old_q"][2] < 5000, (
        f"Old human 5000 watershed missed in 2055-2065: 2055={snap_by_yr[2055]['old_q'][2]}, 2065={snap_by_yr[2065]['old_q'][2]}"
    )

    # Check post-2032 dcElecShareBps.p50 monotone non-decreasing across all 2032..2077
    dc_post32_mono = all(
        snapshots[i]["dc_q"][2] <= snapshots[i + 1]["dc_q"][2] for i in range(6, len(snapshots) - 1)
    )
    assert dc_post32_mono, "Post-2032 dcElecShareBps.p50 is not monotone!"
    l1b_all_mono = all(
        snapshots[i]["l1b_q"][2] <= snapshots[i + 1]["l1b_q"][2] for i in range(len(snapshots) - 1)
    )
    assert l1b_all_mono, "l1b youthShareL1bBps.p50 is not monotone!"
    assert snap_by_yr[2055]["l1b_q"][2] < 2500 and snap_by_yr[2077]["l1b_q"][2] >= 3500

    # Find exact milestone years bracketing 2500 and 3500 for L1b youth share
    first_ge_25 = next(y for y in MILESTONE_YEARS if snap_by_yr[y]["l1b_q"][2] >= 2500)
    first_ge_35 = next(y for y in MILESTONE_YEARS if snap_by_yr[y]["l1b_q"][2] >= 3500)

    # Pure regime 2077 snapshots
    pure_2077: Dict[str, Dict[str, Any]] = {}
    for label, rw_pure in [("R_S", (10000, 0, 0)), ("R_L", (0, 10000, 0)), ("R_E", (0, 0, 10000))]:
        pure_2077[label] = build_snapshot_dict(
            2077, 51, rw_pure, pure_s[label]["variables"], pure_s[label]["extended_variables"], None
        )

    # Regional 6-bloc compute simplex + robot density witnesses for 2026, 2035, 2050, 2077
    reg_mix = reg_blocs["mixture"]
    reg_rows: List[Tuple[int, List[int], int, int]] = []
    for yr in (2026, 2035, 2050, 2077):
        ti = yr - 2026
        comp_bps = hamilton_bps([reg_mix[b]["compute_share_pct"]["p50"][ti] for b in reg_blocs["blocs"]], 10000)
        na_dens = int(round(reg_mix["NorthAmerica"]["robot_density_per_10k"]["p50"][ti]))
        ea_dens = int(round(reg_mix["EastAsia"]["robot_density_per_10k"]["p50"][ti]))
        reg_rows.append((yr, comp_bps, na_dens, ea_dens))

    lines: List[str] = []
    lines.append("/-")
    lines.append("  FutureHistory.ChronicleProofs")
    lines.append("  Auto-Generated Machine-Checked 52-Year Chronicle & CI60 Certificates (sim-v2, SEED=20261229)")
    lines.append("  Generated by `sim/export_lean_certificates.py` from `sim/outputs/summary_ci60_2027_2077.json`.")
    lines.append("")
    lines.append("  Native Lean 4.37.1 (zero Mathlib, zero `sorry`, zero `native_decide`, zero bare `axiom`).")
    lines.append("-/")
    lines.append("")
    lines.append("import FutureHistory.Basic")
    lines.append("import FutureHistory.Axioms")
    lines.append("import FutureHistory.Regimes")
    lines.append("import FutureHistory.StochasticCI")
    lines.append("")
    lines.append("namespace FutureHistory")
    lines.append("namespace ChronicleProofs")
    lines.append("")
    lines.append("open StochasticCI")
    lines.append("")
    lines.append("/-! ============================================================================")
    lines.append("    Section 1: V2 5-Phase Endgame Partition, Surgical Wall & Corridor Verifiers")
    lines.append("    ============================================================================ -/")
    lines.append("")
    lines.append("/-- Mutually exclusive 2077 5-phase endgame partition certificate (V2-03, `bpsScale = 10000`). -/")
    lines.append("structure PhasePartition5Cert where")
    lines.append("  (pI_cleanSCE pII_cyborg pIII_authoritarian pIVa_turbulent pIVb_terminalRuin : Int)")
    lines.append("  (pIVb_strictExtinction : Int)")
    lines.append("  deriving DecidableEq, Repr")
    lines.append("")
    lines.append("def PhasePartition5Cert.isValid (p : PhasePartition5Cert) : Bool :=")
    lines.append("  decide (0 ≤ p.pI_cleanSCE ∧ 0 ≤ p.pII_cyborg ∧ 0 ≤ p.pIII_authoritarian ∧")
    lines.append("          0 ≤ p.pIVa_turbulent ∧ 0 ≤ p.pIVb_terminalRuin ∧")
    lines.append("          0 ≤ p.pIVb_strictExtinction ∧ p.pIVb_strictExtinction ≤ p.pIVb_terminalRuin ∧")
    lines.append("          p.pI_cleanSCE + p.pII_cyborg + p.pIII_authoritarian +")
    lines.append("            p.pIVa_turbulent + p.pIVb_terminalRuin = bpsScale ∧")
    lines.append("          p.pIVb_terminalRuin ≤ 2500 ∧")
    lines.append("          p.pIVb_strictExtinction ≤ 1500)")
    lines.append("")
    lines.append("def PhasePartition5Cert.civilizationalSurvivalBps (p : PhasePartition5Cert) : Int :=")
    lines.append("  p.pI_cleanSCE + p.pII_cyborg + p.pIII_authoritarian + p.pIVa_turbulent")
    lines.append("")
    lines.append("theorem phasePartition5_survival_ge_75pct {p : PhasePartition5Cert}")
    lines.append("    (h : p.isValid = true) : 7500 ≤ p.civilizationalSurvivalBps := by")
    lines.append("  unfold PhasePartition5Cert.isValid at h")
    lines.append("  simp only [decide_eq_true_eq] at h")
    lines.append("  unfold PhasePartition5Cert.civilizationalSurvivalBps bpsScale at *")
    lines.append("  omega")
    lines.append("")
    lines.append("/-- V2 Chronicle entry bundling `CivilizationalSnapshotCert` with Catch L1-L5 diagnostics. -/")
    lines.append("structure ChronicleEntry where")
    lines.append("  cert             : CivilizationalSnapshotCert")
    lines.append("  calendarYear     : Nat")
    lines.append("  bciNoBs32P90Bps  : Int")
    lines.append("  debtResetEverBps : Int")
    lines.append("  l1bPopShareP50Bps : Int")
    lines.append("  deriving DecidableEq, Repr")
    lines.append("")
    lines.append("/-- Extended V2 validator enforcing Catch L5 redlines (non-clip debt + <1% surgical wall). -/")
    lines.append("def ChronicleEntry.isValidV2 (e : ChronicleEntry) : Bool :=")
    lines.append("  checkSnapshotValid e.cert &&")
    lines.append("  decide (2026 ≤ e.calendarYear ∧ e.calendarYear ≤ 2077 ∧")
    lines.append("          e.cert.debtToGdpBps.p50 < 35000 ∧ e.cert.debtToGdpBps.p80 < 40000 ∧")
    lines.append("          0 ≤ e.bciNoBs32P90Bps ∧ e.bciNoBs32P90Bps < 100 ∧")
    lines.append("          0 ≤ e.debtResetEverBps ∧ e.debtResetEverBps ≤ bpsScale ∧")
    lines.append("          0 ≤ e.l1bPopShareP50Bps ∧ e.l1bPopShareP50Bps ≤ bpsScale)")
    lines.append("")
    lines.append("structure VerifiedChronicleEntry (e : ChronicleEntry) : Prop where")
    lines.append("  snapshot_ok      : VerifiedSnapshot e.cert")
    lines.append("  debt_no_clip_p50 : e.cert.debtToGdpBps.p50 < 35000")
    lines.append("  debt_no_clip_p80 : e.cert.debtToGdpBps.p80 < 40000")
    lines.append("  surgical_wall_ok : 0 ≤ e.bciNoBs32P90Bps ∧ e.bciNoBs32P90Bps < 100")
    lines.append("")
    lines.append("theorem ChronicleEntry.isValidV2_sound {e : ChronicleEntry}")
    lines.append("    (h : e.isValidV2 = true) : VerifiedChronicleEntry e := by")
    lines.append("  unfold ChronicleEntry.isValidV2 at h")
    lines.append("  simp only [Bool.and_eq_true, decide_eq_true_eq] at h")
    lines.append("  rcases h with ⟨hchk, _, _, hd50, hd80, hb0, hb1, _⟩")
    lines.append("  exact ⟨checkSnapshotValid_sound hchk, hd50, hd80, ⟨hb0, hb1⟩⟩")
    lines.append("")
    lines.append("/-- Cross-epoch corridor verifier (`rt1` Appendix A specification). -/")
    lines.append("def checkChronicleCorridor")
    lines.append("    (c2026 c2032 c2035 c2050 c2077 : CivilizationalSnapshotCert)")
    lines.append("    (ph77 : PhasePartition5Cert) : Bool :=")
    lines.append("  checkSnapshotValid c2026 && checkSnapshotValid c2032 &&")
    lines.append("  checkSnapshotValid c2035 && checkSnapshotValid c2050 &&")
    lines.append("  checkSnapshotValid c2077 && ph77.isValid &&")
    lines.append("  decide (c2026.regimeWeights.stagnation < c2032.regimeWeights.stagnation ∧")
    lines.append("          c2035.laborShareBps.p50 + 350 ≤ c2026.laborShareBps.p50 ∧")
    lines.append("          c2077.laborShareBps.p50 + 1800 < c2026.laborShareBps.p50 ∧")
    lines.append("          c2077.debtToGdpBps.p50 < 35000 ∧")
    lines.append("          2500 ≤ c2077.youthShareL1bBps.p50)")
    lines.append("")
    lines.append("theorem checkChronicleCorridor_sound")
    lines.append("    {c2026 c2032 c2035 c2050 c2077 : CivilizationalSnapshotCert} {ph77 : PhasePartition5Cert}")
    lines.append("    (h : checkChronicleCorridor c2026 c2032 c2035 c2050 c2077 ph77 = true) :")
    lines.append("    VerifiedSnapshot c2026 ∧ VerifiedSnapshot c2032 ∧ VerifiedSnapshot c2035 ∧")
    lines.append("    VerifiedSnapshot c2050 ∧ VerifiedSnapshot c2077 ∧ ph77.isValid = true := by")
    lines.append("  unfold checkChronicleCorridor at h")
    lines.append("  simp only [Bool.and_eq_true] at h")
    lines.append("  rcases h with ⟨⟨⟨⟨⟨⟨h26, h32⟩, h35⟩, h50⟩, h77⟩, hph⟩, _⟩")
    lines.append("  exact ⟨checkSnapshotValid_sound h26, checkSnapshotValid_sound h32,")
    lines.append("         checkSnapshotValid_sound h35, checkSnapshotValid_sound h50,")
    lines.append("         checkSnapshotValid_sound h77, hph⟩")
    lines.append("")
    lines.append("/-- Regional 6-bloc physical compute simplex & EastAsia/NorthAmerica robot-density record. -/")
    lines.append("structure RegionalComputeSimplexCert where")
    lines.append("  year : Nat")
    lines.append("  (naBps eaBps euBps inBps afBps encBps : Int)")
    lines.append("  (naRobotDens eaRobotDens : Int)")
    lines.append("  deriving DecidableEq, Repr")
    lines.append("")
    lines.append("def RegionalComputeSimplexCert.isValid (r : RegionalComputeSimplexCert) : Bool :=")
    lines.append("  decide (0 ≤ r.naBps ∧ 0 ≤ r.eaBps ∧ 0 ≤ r.euBps ∧ 0 ≤ r.inBps ∧ 0 ≤ r.afBps ∧ 0 ≤ r.encBps ∧")
    lines.append("          r.naBps + r.eaBps + r.euBps + r.inBps + r.afBps + r.encBps = bpsScale ∧")
    lines.append("          0 < r.naRobotDens ∧ 0 < r.eaRobotDens)")
    lines.append("")
    lines.append("/-- Recursive list checker for monotone non-decreasing integer series. -/")
    lines.append("def isMonotoneNonDec : List Int → Bool")
    lines.append("  | [] => true")
    lines.append("  | [_] => true")
    lines.append("  | a :: b :: rest => decide (a ≤ b) && isMonotoneNonDec (b :: rest)")
    lines.append("")
    lines.append("/-- Recursive list checker for bounding every element strictly below `ub`. -/")
    lines.append("def allLt (ub : Int) (xs : List Int) : Bool :=")
    lines.append("  xs.all (fun x => decide (x < ub))")
    lines.append("")
    lines.append("/-! ============================================================================")
    lines.append("    Section 2: Complete 52-Year V2 Chronicle Trajectory (`2026..2077`)")
    lines.append("    ============================================================================ -/")
    lines.append("")
    lines.append("/-- All 52 annual V2 snapshots (`2026..2077`) exported from 120,000-trajectory Bayesian Mixture. -/")
    lines.append("def chronicleAll52 : List ChronicleEntry := [")
    for idx, s in enumerate(snapshots):
        comma = "," if idx + 1 < len(snapshots) else ""
        lines.append(render_compact_entry(s) + comma)
    lines.append("]")
    lines.append("")

    # Named 14 milestone certificates extracted from exact indices (or direct defs pointing to exact snapshots)
    lines.append("/-! ============================================================================")
    lines.append("    Section 3: 14 Named Milestone Certificates (`2026..2077`) & Endgame/Pure Witnesses")
    lines.append("    ============================================================================ -/")
    lines.append("")
    for yr in MILESTONE_YEARS:
        s = snap_by_yr[yr]
        lines.append(f"def cert{yr} : CivilizationalSnapshotCert :=")
        lines.append("  " + render_cert_expr(s))
        lines.append("")

    lines.append(f"def phase2077Cert : PhasePartition5Cert :=")
    lines.append(
        f"  ⟨{ph_bps['pI_cleanSCE']}, {ph_bps['pII_cyborg']}, {ph_bps['pIII_authoritarian']}, "
        f"{ph_bps['pIVa_turbulent']}, {ph_bps['pIVb_terminalRuin']}, {ph_bps['pIVb_strictExtinction']}⟩"
    )
    lines.append("")
    for label, cname in [("R_S", "pureRS2077Cert"), ("R_L", "pureRL2077Cert"), ("R_E", "pureRE2077Cert")]:
        lines.append(f"def {cname} : CivilizationalSnapshotCert :=")
        lines.append("  " + render_cert_expr(pure_2077[label]))
        lines.append("")

    lines.append("def regionalComputeMilestones : List RegionalComputeSimplexCert := [")
    for idx, (yr, cb, nad, ead) in enumerate(reg_rows):
        comma = "," if idx + 1 < len(reg_rows) else ""
        lines.append(f"  ⟨{yr}, {cb[0]}, {cb[1]}, {cb[2]}, {cb[3]}, {cb[4]}, {cb[5]}, {nad}, {ead}⟩{comma}")
    lines.append("]")
    lines.append("")
    lines.append("/-! ============================================================================")
    lines.append("    Section 4: Machine-Checked Proofs (`by decide` + Soundness Theorems)")
    lines.append("    ============================================================================ -/")
    lines.append("")
    lines.append("private theorem chronicleAll52_all_valid_bool :")
    lines.append("    chronicleAll52.all ChronicleEntry.isValidV2 = true := by decide")
    lines.append("")
    lines.append("/-- Every single year (`2026..2077`, all 52 snapshots) passes `VerifiedSnapshot`,")
    lines.append("    non-clip debt `< 350%` P50 / `< 400%` P80, and `< 1.0%` surgical BCI wall without BS-3.2. -/")
    lines.append("theorem chronicleAll52_all_verified :")
    lines.append("    chronicleAll52.length = 52 ∧ ∀ e ∈ chronicleAll52, VerifiedChronicleEntry e := by")
    lines.append("  refine ⟨by decide, fun e he => ?_⟩")
    lines.append("  exact ChronicleEntry.isValidV2_sound (List.all_eq_true.mp chronicleAll52_all_valid_bool e he)")
    lines.append("")
    lines.append("theorem milestones14_all_verified :")
    conj_types = " ∧ ".join(f"VerifiedSnapshot cert{yr}" for yr in MILESTONE_YEARS)
    lines.append(f"    {conj_types} := by")
    lines.append("  have h : (" + " && ".join(f"checkSnapshotValid cert{yr}" for yr in MILESTONE_YEARS) + ") = true := by decide")
    lines.append("  simp only [Bool.and_eq_true] at h")
    lines.append("  rcases h with ⟨" + "⟨" * (len(MILESTONE_YEARS) - 2) + "h0, h1⟩" + "".join(f", h{i}⟩" for i in range(2, len(MILESTONE_YEARS))) if False else "")
    # Let's avoid nested rcases tuple patterns and just prove individual milestone theorems cleanly!
    lines.pop()  # remove incomplete rcases line
    lines.pop()  # remove simp
    lines.pop()  # remove have h
    lines.pop()  # remove conj_types
    lines.pop()  # remove theorem header
    for yr in MILESTONE_YEARS:
        lines.append(f"theorem cert{yr}_verified : VerifiedSnapshot cert{yr} :=")
        lines.append("  checkSnapshotValid_sound (by decide)")
    lines.append("")
    lines.append("theorem pure2077_all_verified :")
    lines.append("    VerifiedSnapshot pureRS2077Cert ∧ VerifiedSnapshot pureRL2077Cert ∧ VerifiedSnapshot pureRE2077Cert :=")
    lines.append("  ⟨checkSnapshotValid_sound (by decide), checkSnapshotValid_sound (by decide), checkSnapshotValid_sound (by decide)⟩")
    lines.append("")
    lines.append("theorem phase2077Cert_verified :")
    lines.append("    phase2077Cert.isValid = true ∧ 7500 ≤ phase2077Cert.civilizationalSurvivalBps := by")
    lines.append("  have h : phase2077Cert.isValid = true := by decide")
    lines.append("  exact ⟨h, phasePartition5_survival_ge_75pct h⟩")
    lines.append("")
    lines.append("theorem chronicle_corridor_verified :")
    lines.append("    VerifiedSnapshot cert2026 ∧ VerifiedSnapshot cert2032 ∧ VerifiedSnapshot cert2035 ∧")
    lines.append("    VerifiedSnapshot cert2050 ∧ VerifiedSnapshot cert2077 ∧ phase2077Cert.isValid = true :=")
    lines.append("  checkChronicleCorridor_sound (by decide)")
    lines.append("")
    lines.append("/-- **Cross-Epoch Theorem 1**: 2032 is the unique global peak of `R_S` occupancy across all 52 years,")
    lines.append("    and post-2032 data-center electricity share P50 rises monotonically from 2032 through 2077. -/")
    lines.append("theorem perez_peak_and_post2032_dc_elec_monotone :")
    lines.append("    cert2026.regimeWeights.stagnation < cert2032.regimeWeights.stagnation ∧")
    lines.append("    (∀ e ∈ chronicleAll52, e.cert.regimeWeights.stagnation ≤ cert2032.regimeWeights.stagnation) ∧")
    lines.append("    isMonotoneNonDec ((chronicleAll52.drop 6).map (fun e => e.cert.dcElecShareBps.p50)) = true ∧")
    lines.append("    cert2032.dcElecShareBps.p50 < cert2035.dcElecShareBps.p50 ∧")
    lines.append("    cert2035.dcElecShareBps.p50 < cert2050.dcElecShareBps.p50 ∧")
    lines.append("    cert2050.dcElecShareBps.p50 < cert2077.dcElecShareBps.p50 := by")
    lines.append("  refine ⟨by decide, fun e he => ?_, by decide, by decide, by decide, by decide⟩")
    lines.append("  have hall : chronicleAll52.all (fun x => decide (x.cert.regimeWeights.stagnation ≤ cert2032.regimeWeights.stagnation)) = true := by decide")
    lines.append("  exact of_decide_eq_true (List.all_eq_true.mp hall e he)")
    lines.append("")
    lines.append("/-- **Cross-Epoch Theorem 2**: Human labor share `s_L` P50 exhibits immediate 2026→2035 BLS momentum")
    lines.append("    (`≥ 3.5 pp` drop) and >18 pp cumulative collapse over 50 years (`2026→2077`). -/")
    lines.append("theorem labor_share_50yr_collapse_gt_18pp :")
    lines.append("    cert2035.laborShareBps.p50 + 350 ≤ cert2026.laborShareBps.p50 ∧")
    lines.append("    cert2077.laborShareBps.p50 + 1800 < cert2026.laborShareBps.p50 ∧")
    lines.append("    cert2077.laborShareBps.p50 < cert2060.laborShareBps.p50 ∧")
    lines.append("    cert2060.laborShareBps.p50 < cert2050.laborShareBps.p50 ∧")
    lines.append("    cert2050.laborShareBps.p50 < cert2035.laborShareBps.p50 ∧")
    lines.append("    cert2035.laborShareBps.p50 < cert2032.laborShareBps.p50 ∧")
    lines.append("    cert2032.laborShareBps.p50 < cert2026.laborShareBps.p50 := by")
    lines.append("  decide")
    lines.append("")
    lines.append("/-- **Cross-Epoch Theorem 3**: Cradle Reversal `L1b` <25 youth share P50 rises monotonically")
    lines.append("    across all 52 years from `S22 = 7.0%` and crosses `25%` (`2500 Bps`) → `35%` (`3500 Bps`). -/")
    lines.append("theorem cradle_reversal_monotone_crosses_25_to_35 :")
    lines.append("    isMonotoneNonDec (chronicleAll52.map (fun e => e.cert.youthShareL1bBps.p50)) = true ∧")
    lines.append("    cert2026.youthShareL1bBps.p50 = 700 ∧")
    lines.append(f"    cert2055.youthShareL1bBps.p50 < 2500 ∧")
    lines.append(f"    2500 ≤ cert{first_ge_25}.youthShareL1bBps.p50 ∧")
    lines.append(f"    3500 ≤ cert{first_ge_35}.youthShareL1bBps.p50 ∧")
    lines.append("    3500 ≤ cert2077.youthShareL1bBps.p50 := by")
    lines.append("  decide")
    lines.append("")
    lines.append("/-- **Cross-Epoch Theorem 4**: Active Old-Human `Simplex3` control P50 crosses the 5000 Bps")
    lines.append("    majority watershed strictly inside `2055–2065`, and `oldHuman < siliconAI` under `R_E`. -/")
    lines.append("theorem old_human_crosses_5000_watershed_2055_2065 :")
    lines.append("    5000 < cert2055.tripartiteCtrl.oldHuman.p50 ∧")
    lines.append("    cert2065.tripartiteCtrl.oldHuman.p50 < 5000 ∧")
    lines.append("    cert2077.tripartiteCtrl.oldHuman.p50 < 5000 ∧")
    lines.append("    pureRE2077Cert.tripartiteCtrl.oldHuman.p50 < pureRE2077Cert.tripartiteCtrl.siliconAI.p50 ∧")
    lines.append("    pureRE2077Cert.tripartiteCtrl.oldHuman.p50 < pureRL2077Cert.tripartiteCtrl.oldHuman.p50 ∧")
    lines.append("    pureRL2077Cert.tripartiteCtrl.oldHuman.p50 < pureRS2077Cert.tripartiteCtrl.oldHuman.p50 := by")
    lines.append("  decide")
    lines.append("")
    lines.append("/-- **Cross-Epoch Theorem 5**: Endogenous 280–320% sovereign debt cliff eliminates the 450% clip wall,")
    lines.append("    and surgical-only BCI without `BS-3.2` stays strictly below 1% (`100 Bps`) in all 52 years. -/")
    lines.append("theorem debt_non_clip_and_surgical_wall_all_52_years :")
    lines.append("    (∀ e ∈ chronicleAll52, e.cert.debtToGdpBps.p50 < 35000 ∧ e.cert.debtToGdpBps.p80 < 40000) ∧")
    lines.append("    (∀ e ∈ chronicleAll52, e.bciNoBs32P90Bps < 100) ∧")
    lines.append("    (∀ e ∈ chronicleAll52, e.cert.primaryPowerTW_x100 < 51000 ∧ e.cert.hawkesRhoBps < 10000) := by")
    lines.append("  have h1 : chronicleAll52.all (fun e => decide (e.cert.debtToGdpBps.p50 < 35000 ∧ e.cert.debtToGdpBps.p80 < 40000)) = true := by decide")
    lines.append("  have h2 : chronicleAll52.all (fun e => decide (e.bciNoBs32P90Bps < 100)) = true := by decide")
    lines.append("  have h3 : chronicleAll52.all (fun e => decide (e.cert.primaryPowerTW_x100 < 51000 ∧ e.cert.hawkesRhoBps < 10000)) = true := by decide")
    lines.append("  exact ⟨fun e he => of_decide_eq_true (List.all_eq_true.mp h1 e he),")
    lines.append("         fun e he => of_decide_eq_true (List.all_eq_true.mp h2 e he),")
    lines.append("         fun e he => of_decide_eq_true (List.all_eq_true.mp h3 e he)⟩")
    lines.append("")
    lines.append("/-- **Regional 6-Bloc Theorem**: Physical compute shares across all 6 blocs sum strictly to `10000 Bps`,")
    lines.append("    and EastAsia robot density overtakes NorthAmerica by 2035 and reaches `> 2×` NorthAmerica by 2050. -/")
    lines.append("theorem regional_6blocs_conservation_and_eastasia_overtake :")
    lines.append("    (∀ r ∈ regionalComputeMilestones, r.isValid = true) ∧")
    lines.append(f"    ({reg_rows[1][3]} > {reg_rows[1][2]} ∧ {reg_rows[2][3]} > 2 * {reg_rows[2][2]}) := by")
    lines.append("  have hreg : regionalComputeMilestones.all RegionalComputeSimplexCert.isValid = true := by decide")
    lines.append("  exact ⟨fun r hr => List.all_eq_true.mp hreg r hr, by decide⟩")
    lines.append("")
    lines.append("end ChronicleProofs")
    lines.append("end FutureHistory")
    lines.append("")

    return "\n".join(lines)


def main() -> None:
    assert SUMMARY_PATH.exists(), f"Missing summary JSON at {SUMMARY_PATH}"
    with open(SUMMARY_PATH, "r", encoding="utf-8") as f:
        summary = json.load(f)
    lean_code = generate_lean(summary)
    OUT_LEAN.parent.mkdir(parents=True, exist_ok=True)
    OUT_LEAN.write_text(lean_code, encoding="utf-8")
    n_lines = len(lean_code.splitlines())
    print(f"[export-lean] Generated {OUT_LEAN} ({n_lines} lines) from {SUMMARY_PATH.name}!")


if __name__ == "__main__":
    main()
