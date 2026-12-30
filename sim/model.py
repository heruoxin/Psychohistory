"""
Coupled Stochastic Civilizational Dynamics Twin V2 (2026-2077, 52 Annual Steps)
for Formal Psychohistory (Dimensions D1-D7, Axioms A1-A16, Wave 3 C1-C5, Wave 5/6 V2-01..V2-08 & RT-2).

Directly loads `../data/calibrated_priors_2026.json` and couples step-by-step
with `ShockEngine` (`sim/shocks.py`), implementing:
  - V2-01: Dual-channel cognitive (tau_cog=4.5y) + institutional (tau_diff~18y) task replacement & BLS momentum
  - V2-02: Persistent EV-04[G25/G26] & BS-5.1a/b/c sub-tier separation + bounded tail Hawkes
  - V2-04: Endogenous sovereign debt market-access cliff (280%-320%) restructuring + repression + Georgist/SCWF
  - V2-05: Closed-loop embodied robot feedback (r_hum/r_care -> theta_auto & aging_drain)
  - V2-06: Calibrated Epoch 3 m_resid[2] balancing late-century R_E occupancy
  - V2-07: Full Lean<->Python certificate exports (S22=7% youth, S21=4% pop, tax_base_ratio_pct, primary_power_tw, ai_dc_gw)
  - RT-2 : 6 Regional Blocs (NorthAmerica, EastAsia, Europe, IndoASEAN, AfricaMENALatAm, NonTerritorialEnclaves)
           + 5 Institutional Blindspots (B1 SCWF, B2 Baumol dereg, B3 wet-bulb PUE, B4 20y ectogenesis lag, B5 darknet/high-seas)
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np

from sim.shocks import ShockEngine, ShockStepOutput


PRIORS_PATH = Path(__file__).resolve().parent.parent / "data" / "calibrated_priors_2026.json"

YEARS = np.arange(2026, 2078, dtype=np.int32)  # 52 points: 2026..2077
N_YEARS = len(YEARS)

# Exact 24 core civilizational state variables across D1-D7
CORE_24_VARS: List[str] = [
    "ai_frontier_oom",       # 1.  D1: AI frontier capability (OOM over 2026)
    "a_eff_oom",             # 2.  D1: Institutional effective absorption A_eff(t) (OOM)
    "dc_power_twh",          # 3.  D4: Global DC & AI electricity consumption (TWh/yr)
    "dc_elec_share_pct",     # 4.  D4: AI/DC share of global electricity (%)
    "theta_orb_pct",         # 5.  D4: Orbital compute share (%)
    "robot_stock_m",         # 6.  D4: Embodied humanoid + autonomous robot stock (M units)
    "urban_decoupling_pct",  # 7.  D4: Urban spatial compute-industrial decoupling (%)
    "gdp_growth_pct",        # 8.  D3: Global real GDP annual growth rate g(t) (%/yr)
    "gdp_mult",              # 9.  D3: Cumulative global real GDP multiple (2026=1.0)
    "theta_auto_pct",        # 10. D3: Economic task automation share (%)
    "s_L_pct",               # 11. D3: Human labor income share s_L(t) (%)
    "s_Z_pct",               # 12. D3: Positional rent share s_Z(t) (%)
    "d_B_pct",               # 13. D3: Taxable-base sovereign debt ratio d_B(t) (%)
    "phi_ubi_pct",           # 14. D3: UBI / Georgist compute dividend share (% GDP)
    "a2a_tx_share_pct",      # 15. D3: A2A agent settlement share of GDP (%)
    "pop_global_100m",       # 16. D6: Global total population (100M / 亿人)
    "psr_post_trans",        # 17. D6: Post-transition Potential Support Ratio (P15-64/P65+)
    "tfr_secular",           # 18. D6: Secular urban Total Fertility Rate (births/woman)
    "l1b_youth_share_pct",   # 19. D6: <25 youth cohort in anti-modern L1b sanctuaries (%, S22=7.0% base)
    "w_lotus_pct",           # 20. D2/D6: Secular Lotus-Eater deep virtual exit rate (%)
    "bci_penetration_pct",   # 21. D5/D6: High-bandwidth BCI (>=10^5-10^6 bit/s) penetration (%)
    "n_eff_silicon",         # 22. D6/D7: Effective silicon species count N_eff (L-W-S)
    "k_audit_norm",          # 23. D2/D4: AI-free cold-start audit skill stock (2026=1.0)
    "psi_index",             # 24. D1/D2: Turchin Political Stress Index PSI(t)
]

EXTENDED_VARS: List[str] = [
    "tfr_enclave",                  # Protective enclave TFR (births/woman)
    "lev_achieved",                 # Top-elite LEV achievement flag (0/1)
    "westphalian_cov_pct",          # Traditional Westphalian nation-state pop coverage (%)
    "polity_hegemon_pct",           # (1) Compute Hegemon pop share (%)
    "polity_leviathan_pct",         # (2) Algorithmic Leviathan pop share (%)
    "polity_protocol_pct",          # (3) Protocol / Charter City-State pop share (%)
    "polity_sanctuary_buffer_pct",  # (4) Natural-Human Sanctuary + Failed Buffer pop share (%)
    "simplex3_old_human_bps",       # Simplex3 OldHuman_active control (bps, sum=10000)
    "simplex3_silicon_ai_bps",      # Simplex3 SiliconAI control (bps, sum=10000)
    "simplex3_new_human_bps",       # Simplex3 NewHuman control (bps, sum=10000)
    "robot_hum_m",                  # Dy-constrained bipedal humanoid stock (M units)
    "robot_care_m",                 # Non-RE indoor/wheeled care-bot stock (M units)
    "f_ahf_w_m2",                   # Planetary anthropogenic waste-heat flux (W/m2)
    "tc_star_consensus",            # Epistemic consensus cost multiplier TC*
    "eps_eff",                      # Endogenous capital flight elasticity (C2)
    "sc2_broken",                   # Kessler SC-2 broken indicator (0/1)
    "sce_phase1_ok",                # H3 Phase I Sanctuary Coexistence Equilibrium flag (0/1)
    # V2-07 & RT-2 additions (Catch L1-L5 & Blindspots B1-B5)
    "a_cog_oom",                    # V2-01: Fast software/API cognitive diffusion channel A_cog(t) (OOM)
    "tax_base_ratio_pct",           # Catch L2: Effective taxable base ratio 100*(1 - erosion_frac) (%)
    "primary_power_tw",             # Catch L3: Planetary primary power (TW, 2026=19.01 TW)
    "ai_dc_gw",                     # Catch L3: Data-center & AI electric power (GW = TWh / 8.76)
    "l1b_pop_share_pct",            # Catch L1: Total-population L1b share (%, S21=4.0% base)
    "debt_reformed_frac",           # V2-04: Cumulative fraction triggering 280-320% cliff reform (0/1)
    "debt_reset_cum_mean",          # V2-04: Cumulative sovereign debt restructuring count
    "scwf_alpha_eq_pct",            # RT-2 B1: SCWF Equity-for-Permits share (%)
    "baumol_dereg_index",           # RT-2 B2: Regulatory deregulation index (0-1)
    "wetbulb_pue_tax",              # RT-2 B3: Low-latitude wet-bulb dry-cooling PUE penalty
    "ecto_tsr_drag_pct",            # RT-2 B4: 20-year ectogenesis TSR dependency drag (%)
    "alpha_mech_eff",               # RT-2 B5: Effective Leviathan mechanical ceiling (<=0.92 under darknet)
    "dark_compute_share_pct",       # RT-2 B5: Unmonitored off-grid/darknet compute share (%)
]

REGIONAL_BLOCS: List[str] = [
    "NorthAmerica",
    "EastAsia",
    "Europe",
    "IndoASEAN",
    "AfricaMENALatAm",
    "NonTerritorialEnclaves",
]

REGIONAL_VARS: List[str] = [
    "pop_100m",
    "psr",
    "compute_share_pct",
    "robot_density_per_10k",
    "s_L_pct",
    "d_B_pct",
    "real_welfare_mult",
    "tsr_ecto_delta_pct",
]

Z_80 = 0.8416212335729143  # Normal 80th percentile z-score


def sample_split_normal(
    p20: float, p50: float, p80: float, n: int, rng: np.random.Generator, positive: bool = False
) -> np.ndarray:
    """Draw N samples matching (p20, p50, p80) via asymmetric split-normal (or log-split-normal)."""
    if positive and p20 > 0 and p50 > 0 and p80 > 0:
        lp20, lp50, lp80 = np.log(p20), np.log(p50), np.log(p80)
        z = rng.standard_normal(n)
        s_lo = max((lp50 - lp20) / Z_80, 1e-6)
        s_hi = max((lp80 - lp50) / Z_80, 1e-6)
        return np.exp(lp50 + np.where(z < 0, z * s_lo, z * s_hi))
    z = rng.standard_normal(n)
    s_lo = max((p50 - p20) / Z_80, 1e-6)
    s_hi = max((p80 - p50) / Z_80, 1e-6)
    return p50 + np.where(z < 0, z * s_lo, z * s_hi)


def to_simplex3_bps(old_w: np.ndarray, si_w: np.ndarray, new_w: np.ndarray) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """
    Convert 3 non-negative arrays into exact integer basis points (int32)
    guaranteed >= 0 and summing strictly to 10000 for every trajectory!
    Uses Hamilton / largest-remainder rounding.
    """
    o = np.maximum(old_w, 0.0)
    s = np.maximum(si_w, 0.0)
    n = np.maximum(new_w, 0.0)
    tot = np.maximum(o + s + n, 1e-12)
    scaled = np.stack([o / tot, s / tot, n / tot], axis=1) * 10000.0  # (N, 3)
    floored = np.floor(scaled).astype(np.int32)
    rem = scaled - floored
    deficit = 10000 - floored.sum(axis=1)  # in {0, 1, 2}

    order = np.argsort(-rem, axis=1)  # (N, 3)
    N = len(o)
    idx_n = np.arange(N)
    mask1 = deficit >= 1
    if np.any(mask1):
        floored[idx_n[mask1], order[mask1, 0]] += 1
    mask2 = deficit >= 2
    if np.any(mask2):
        floored[idx_n[mask2], order[mask2, 1]] += 1

    return floored[:, 0], floored[:, 1], floored[:, 2]


class CivilizationalModel:
    """
    Vectorized coupled stochastic dynamics engine V2 over 2026-2077 (52 annual points),
    coupled with 6 regional blocs and 5 institutional blindspot parameters.
    """

    def __init__(self, priors_path: Path = PRIORS_PATH, shock_engine: ShockEngine | None = None) -> None:
        with open(priors_path, "r", encoding="utf-8") as f:
            self.priors_raw: Dict[str, Any] = json.load(f)
        self.p_by_id: Dict[str, Dict[str, Any]] = {p["id"]: p for p in self.priors_raw["parameters"]}
        self.shocks = shock_engine if shock_engine is not None else ShockEngine()

    def _p(self, pid: str) -> Dict[str, Any]:
        return self.p_by_id[pid]

    def simulate(
        self,
        n_traj: int,
        rng: np.random.Generator,
        regime_mode: str = "mixture",
        param_overrides: Optional[Dict[str, float]] = None,
    ) -> Dict[str, Any]:
        """
        Run N coupled V2 trajectories across 2026..2077 (52 annual snapshots).
        Returns trajectories for 24 core vars, 30 extended vars, 6 regional blocs,
        annual BS-3.2 surgical-wall diagnostics, shock state, and scores.
        """
        N = n_traj
        T = N_YEARS  # 52
        ov = param_overrides or {}

        # Initialize ShockEngine
        sh_state = self.shocks.init_state(N, rng, regime_mode=regime_mode)

        # Sample trajectory-level latent structural parameters from calibrated_priors_2026.json
        tau_diff = np.clip(sample_split_normal(12.0, 18.0, 26.0, N, rng, positive=True), 8.0, 35.0)
        epbt = np.clip(sample_split_normal(1.0, 1.4, 2.5, N, rng, positive=True), 0.8, 3.2)
        robot_wear_delta = np.clip(sample_split_normal(0.09, 0.10, 0.12, N, rng, positive=True), 0.07, 0.15)
        dy_alloc_share = np.clip(sample_split_normal(0.15, 0.30, 0.50, N, rng, positive=True), 0.10, 0.70)
        if "epbt" in ov:
            epbt = np.full(N, float(ov["epbt"]), dtype=np.float64)
        if "dy_alloc_share" in ov:
            dy_alloc_share = np.full(N, float(ov["dy_alloc_share"]), dtype=np.float64)
        if "tau_diff" in ov:
            tau_diff = np.full(N, float(ov["tau_diff"]), dtype=np.float64)

        dy_recycle = np.full(N, 0.30, dtype=np.float64)
        dy_supply_kg_yr = 2_750_000.0  # 2,750 t/yr (E38-E40 / C3-3)
        m_dy_kg = 0.060  # 60 g/unit

        # Neurosurgeon capacity wall (B26): 1.2M - 1.7M implants/yr (72,967 surgeons)
        surg_cap_m_yr = np.clip(sample_split_normal(1.20, 1.46, 1.70, N, rng, positive=True), 1.0, 2.0)

        # Jevons demand elasticity > 1 (A1) & Baumol sigma_Z < 1 (A6)
        eps_jevons = np.clip(sample_split_normal(1.29, 1.41, 1.53, N, rng, positive=True), 1.10, 1.75)
        sigma_z = np.clip(sample_split_normal(0.35, 0.50, 0.68, N, rng, positive=True), 0.25, 0.80)
        p_crit_tw = np.clip(sample_split_normal(255.0, 510.0, 1224.0, N, rng, positive=True), 220.0, 1400.0)

        # C5 A2A threshold correlation priors & C3-1 M4 discounts
        rho_in = np.clip(sample_split_normal(0.76, 0.82, 0.88, N, rng), 0.68, 0.94)
        rho_out = np.clip(sample_split_normal(0.12, 0.18, 0.25, N, rng), 0.06, 0.32)
        m4_hedonic_disc = np.clip(sample_split_normal(0.60, 0.75, 0.90, N, rng), 0.50, 1.00)
        theta_proxy_m4 = np.clip(sample_split_normal(0.15, 0.25, 0.35, N, rng), 0.10, 0.45)

        # C2 orbital tax-base slope eta_orb
        eta_orb_tax = np.clip(sample_split_normal(1.2, 2.0, 3.0, N, rng, positive=True), 0.8, 4.0)
        psi_reshore_uplift = np.clip(sample_split_normal(0.010, 0.015, 0.020, N, rng, positive=True), 0.005, 0.030)

        # Demographic priors (S17, S18, S19, B16, B23)
        tfr_sec_target = np.clip(sample_split_normal(0.82, 1.18, 1.42, N, rng, positive=True), 0.65, 1.65)
        tfr_enc_draw = np.clip(sample_split_normal(4.20, 4.85, 5.80, N, rng, positive=True), 3.60, 6.50)
        rho_ret = np.clip(sample_split_normal(0.76, 0.845, 0.895, N, rng), 0.65, 0.94)

        # RT-2 Five Institutional Blindspot Priors (B1-B5)
        # B1: SCWF Equity-for-Permits share alpha_eq in [0.15, 0.35]
        alpha_eq_scwf = np.clip(sample_split_normal(0.15, 0.25, 0.35, N, rng), 0.10, 0.45)
        # B2: Regulatory deregulation index breaking Baumol cost disease [0.35, 0.85]
        baumol_dereg = np.clip(sample_split_normal(0.35, 0.65, 0.85, N, rng), 0.10, 0.95)
        # B3: Wet-bulb >30.5C & 16.88M m3/GW cooling penalty +0.28 [+0.18, +0.40]
        wetbulb_pue_tax = np.clip(sample_split_normal(0.18, 0.28, 0.40, N, rng), 0.10, 0.55)
        # B4: Complete Ectogenesis breakthrough year (hard 20-year adulthood lag!)
        t_ecto_break = np.clip(sample_split_normal(2045.0, 2048.0, 2058.0, N, rng), 2040.0, 2065.0)
        # B5: High-seas medical ship lag shift (-5 [-7, -3] yr) & darknet compute share (14% [8%, 22%])
        high_seas_lag_shift = np.clip(sample_split_normal(-7.0, -5.0, -3.0, N, rng), -8.0, -1.0)
        dark_compute_share = np.clip(sample_split_normal(0.08, 0.14, 0.22, N, rng), 0.05, 0.30)

        # Regime-conditioned latent targets for LEV & 1Mbps exocortex years
        lev_year_by_reg = np.column_stack([
            sample_split_normal(2075, 2090, 2110, N, rng),
            sample_split_normal(2050, 2058, 2070, N, rng),
            sample_split_normal(2036, 2042, 2052, N, rng),
        ])
        bci_1m_year_by_reg = np.column_stack([
            sample_split_normal(2075, 2085, 2100, N, rng),
            sample_split_normal(2052, 2060, 2070, N, rng),
            sample_split_normal(2038, 2044, 2052, N, rng),
        ])

        # Allocate output storage (N, 52)
        core = {name: np.zeros((N, T), dtype=np.float32) for name in CORE_24_VARS}
        ext = {name: np.zeros((N, T), dtype=np.float32) for name in EXTENDED_VARS}
        regional = {
            bloc: {var: np.zeros((N, T), dtype=np.float32) for var in REGIONAL_VARS}
            for bloc in REGIONAL_BLOCS
        }
        # Exact int32 for Simplex3 bps and annual BS-3.2 mask for surgical wall audit
        s3_old_arr = np.zeros((N, T), dtype=np.int32)
        s3_si_arr = np.zeros((N, T), dtype=np.int32)
        s3_new_arr = np.zeros((N, T), dtype=np.int32)
        regime_hist = np.zeros((N, T), dtype=np.int8)
        bs32_ever_hist = np.zeros((N, T), dtype=bool)
        # Counterfactual surgical-only BCI ceiling path for non-BS3.2 audit
        bci_surgical_cap_pct = np.zeros((N, T), dtype=np.float32)

        # --- Initial conditions at t = 0 (2026) ---
        ai_front = np.zeros(N, dtype=np.float64)
        a_eff = np.zeros(N, dtype=np.float64)
        a_cog = np.zeros(N, dtype=np.float64)  # V2-01 fast cognitive deployment channel (tau_cog = 4.5 yr)
        k_compute = np.full(N, 44.0, dtype=np.float64)         # M H100e
        eta_tflop_j = np.full(N, 6.74, dtype=np.float64)       # Rubin FP8
        dc_power_twh = np.full(N, 520.0, dtype=np.float64)     # 2026 DC TWh
        global_elec_twh = np.full(N, 33300.0, dtype=np.float64)
        primary_power_tw = np.full(N, 19.01, dtype=np.float64) # Catch L3: E01 2026 = 19.01 TW
        theta_orb = np.full(N, 1e-6, dtype=np.float64)         # fraction
        r_hum = np.full(N, 0.055, dtype=np.float64)            # M humanoids
        r_care = np.full(N, 5.080, dtype=np.float64)           # M industrial/care bots
        u_dec = np.full(N, 0.18, dtype=np.float64)             # urban decoupling fraction
        f_ahf = np.full(N, 19.01 / 510.0, dtype=np.float64)    # Catch L3: 0.03727 W/m2

        gdp_g = np.full(N, 0.0334, dtype=np.float64)
        gdp_mult = np.ones(N, dtype=np.float64)
        theta_auto = np.full(N, 0.080, dtype=np.float64)
        s_L = np.full(N, 0.528, dtype=np.float64)
        s_Z = np.full(N, 0.100, dtype=np.float64)
        d_B = np.full(N, 1.006, dtype=np.float64)              # RC03 CBO 2026
        phi_ubi = np.full(N, 0.005, dtype=np.float64)
        a2a_share = np.full(N, 0.015, dtype=np.float64)

        pop_100m = np.full(N, 82.7, dtype=np.float64)
        psr_pt = np.full(N, 2.85, dtype=np.float64)
        tfr_sec = np.full(N, 1.42, dtype=np.float64)
        # Catch L1: S22 <25 youth baseline = 7.0%, S21 total population baseline = 4.0%
        l1b_youth = np.full(N, 0.070, dtype=np.float64)
        l1b_pop = np.full(N, 0.040, dtype=np.float64)
        w_lotus = np.full(N, 0.030, dtype=np.float64)
        bci_pen = np.full(N, 1e-5, dtype=np.float64)           # fraction (0.001%)
        bci_surg_only = np.full(N, 1e-5, dtype=np.float64)
        lev_flag = np.zeros(N, dtype=np.float64)

        # Silicon species simplex (x_L, x_W, x_S) starting (0.93, 0.02, 0.05) -> N_eff = 1.15
        x_L = np.full(N, 0.93, dtype=np.float64)
        x_W = np.full(N, 0.02, dtype=np.float64)
        x_S = np.full(N, 0.05, dtype=np.float64)
        k_audit = np.ones(N, dtype=np.float64)
        psi_idx = np.ones(N, dtype=np.float64)
        tc_star = np.full(N, 2.35, dtype=np.float64)
        l_p_rung = np.full(N, 1.5, dtype=np.float64)

        # 5-way Polity shares (fraction, sum = 1.0)
        p_west = np.full(N, 0.960, dtype=np.float64)
        p_heg = np.full(N, 0.015, dtype=np.float64)
        p_lev = np.full(N, 0.010, dtype=np.float64)
        p_prot = np.full(N, 0.005, dtype=np.float64)
        p_sanc_buf = np.full(N, 0.010, dtype=np.float64)

        # Epistemic / crisis transient counters
        taiwan_outage_left = np.zeros(N, dtype=np.float64)
        lpt_blackout_left = np.zeros(N, dtype=np.float64)

        # V2-04: Endogenous sovereign market-access cliff & reform state
        d_cliff = rng.uniform(2.80, 3.20, size=N)
        debt_reformed = np.zeros(N, dtype=bool)
        debt_reset_count = np.zeros(N, dtype=np.int16)
        repression_years_left = np.zeros(N, dtype=np.int16)
        # Initial eps_eff and erosion_frac at t=0
        eps_eff_cur = np.full(N, 1.3875, dtype=np.float64)
        erosion_frac_cur = np.clip(
            0.28 * np.maximum(0.0, 1.0 - s_L - s_Z) * (eps_eff_cur / (1.0 + eps_eff_cur)) + 0.08 * l1b_youth,
            0.0,
            0.55,
        )
        ecto_tsr_drag_cur = np.zeros(N, dtype=np.float64)

        # --- Regional 6-Bloc initial states (t=0, 2026) anchored strictly to RT-2 Tables 1.1 & 1.2 ---
        # Order: 0=NorthAmerica, 1=EastAsia, 2=Europe, 3=IndoASEAN, 4=AfricaMENALatAm, 5=NonTerritorialEnclaves
        reg_pop = np.broadcast_to(np.array([3.82, 16.05, 5.32, 26.50, 30.85, 0.16], dtype=np.float64), (N, 6)).copy()
        reg_psr = np.broadcast_to(np.array([3.32, 3.45, 2.95, 7.80, 7.40, 4.20], dtype=np.float64), (N, 6)).copy()
        reg_comp = np.broadcast_to(np.array([75.5, 11.5, 5.2, 3.8, 3.2, 0.8], dtype=np.float64), (N, 6)).copy()
        reg_dens = np.broadcast_to(np.array([323.0, 480.0, 295.0, 45.0, 18.0, 450.0], dtype=np.float64), (N, 6)).copy()
        reg_sL = np.broadcast_to(np.array([52.8, 51.0, 55.4, 49.5, 47.5, 45.0], dtype=np.float64), (N, 6)).copy()
        reg_dB = np.broadcast_to(np.array([100.6, 148.0, 88.8, 79.0, 68.0, 18.0], dtype=np.float64), (N, 6)).copy()
        reg_welfare = np.ones((N, 6), dtype=np.float64)
        reg_ecto_drag = np.zeros((N, 6), dtype=np.float64)
        reg_d_reformed = np.zeros((N, 6), dtype=bool)
        reg_repr_left = np.zeros((N, 6), dtype=np.int16)
        reg_d_cliff = rng.uniform(2.80, 3.20, size=(N, 6)) * 100.0

        def record_step(t_idx: int, sc2_b: np.ndarray) -> None:
            core["ai_frontier_oom"][:, t_idx] = ai_front
            core["a_eff_oom"][:, t_idx] = a_eff
            core["dc_power_twh"][:, t_idx] = dc_power_twh
            core["dc_elec_share_pct"][:, t_idx] = 100.0 * dc_power_twh / np.maximum(global_elec_twh, 1.0)
            core["theta_orb_pct"][:, t_idx] = 100.0 * theta_orb
            core["robot_stock_m"][:, t_idx] = r_hum + r_care
            core["urban_decoupling_pct"][:, t_idx] = 100.0 * u_dec
            core["gdp_growth_pct"][:, t_idx] = 100.0 * gdp_g
            core["gdp_mult"][:, t_idx] = gdp_mult
            core["theta_auto_pct"][:, t_idx] = 100.0 * theta_auto
            core["s_L_pct"][:, t_idx] = 100.0 * s_L
            core["s_Z_pct"][:, t_idx] = 100.0 * s_Z
            core["d_B_pct"][:, t_idx] = 100.0 * d_B
            core["phi_ubi_pct"][:, t_idx] = 100.0 * phi_ubi
            core["a2a_tx_share_pct"][:, t_idx] = 100.0 * a2a_share
            core["pop_global_100m"][:, t_idx] = pop_100m
            core["psr_post_trans"][:, t_idx] = psr_pt
            core["tfr_secular"][:, t_idx] = tfr_sec
            core["l1b_youth_share_pct"][:, t_idx] = 100.0 * l1b_youth
            core["w_lotus_pct"][:, t_idx] = 100.0 * w_lotus
            core["bci_penetration_pct"][:, t_idx] = 100.0 * bci_pen
            n_eff_cur = 1.0 / np.maximum(x_L**2 + x_W**2 + x_S**2, 1.0 / 3.0)
            core["n_eff_silicon"][:, t_idx] = n_eff_cur
            core["k_audit_norm"][:, t_idx] = k_audit
            core["psi_index"][:, t_idx] = psi_idx

            ext["tfr_enclave"][:, t_idx] = tfr_enc_draw
            ext["lev_achieved"][:, t_idx] = lev_flag
            ext["westphalian_cov_pct"][:, t_idx] = 100.0 * p_west
            ext["polity_hegemon_pct"][:, t_idx] = 100.0 * p_heg
            ext["polity_leviathan_pct"][:, t_idx] = 100.0 * p_lev
            ext["polity_protocol_pct"][:, t_idx] = 100.0 * p_prot
            ext["polity_sanctuary_buffer_pct"][:, t_idx] = 100.0 * p_sanc_buf
            ext["robot_hum_m"][:, t_idx] = r_hum
            ext["robot_care_m"][:, t_idx] = r_care
            ext["f_ahf_w_m2"][:, t_idx] = f_ahf
            ext["tc_star_consensus"][:, t_idx] = tc_star
            ext["eps_eff"][:, t_idx] = eps_eff_cur
            ext["sc2_broken"][:, t_idx] = sc2_b.astype(np.float32)

            # V2-07 & RT-2 extended exports
            ext["a_cog_oom"][:, t_idx] = a_cog
            ext["tax_base_ratio_pct"][:, t_idx] = 100.0 * (1.0 - erosion_frac_cur)
            ext["primary_power_tw"][:, t_idx] = primary_power_tw
            ext["ai_dc_gw"][:, t_idx] = dc_power_twh / 8.76
            ext["l1b_pop_share_pct"][:, t_idx] = 100.0 * l1b_pop
            ext["debt_reformed_frac"][:, t_idx] = debt_reformed.astype(np.float32)
            ext["debt_reset_cum_mean"][:, t_idx] = debt_reset_count.astype(np.float32)
            ext["scwf_alpha_eq_pct"][:, t_idx] = 100.0 * alpha_eq_scwf
            ext["baumol_dereg_index"][:, t_idx] = baumol_dereg
            ext["wetbulb_pue_tax"][:, t_idx] = wetbulb_pue_tax
            ext["ecto_tsr_drag_pct"][:, t_idx] = ecto_tsr_drag_cur
            # RT-2 B5: Algorithmic Leviathan mechanical control ceiling <= 0.92 under darknet leakage
            ext["alpha_mech_eff"][:, t_idx] = np.minimum(0.92, 1.0 - 0.57 * dark_compute_share)
            ext["dark_compute_share_pct"][:, t_idx] = 100.0 * dark_compute_share

            # V2-03 H3 Phase I (SCE) check: uses strict terminal ruin nodes (G26 / BS-5.1c), not contained 5.1a or G25
            sce_ok = (
                (~sc2_b)
                & (~sh_state["ever_fired"][:, self.shocks.idx_bs31b])
                & (~sh_state["ever_fired"][:, self.shocks.idx_ev03])
                & (~sh_state["ever_ev04_g26"])
                & (~sh_state["ever_bs51c"])
                & (l1b_youth >= 0.08)
                & (p_sanc_buf >= 0.05)
            )
            ext["sce_phase1_ok"][:, t_idx] = sce_ok.astype(np.float32)

            # Compute Simplex3(t) = (OldHuman_active, SiliconAI, NewHuman) via C3-1 4-split + M4 proxy capture
            if t_idx == 0:
                s3_old_arr[:, 0] = 9650
                s3_si_arr[:, 0] = 340
                s3_new_arr[:, 0] = 10
            else:
                a_blend_cur = 0.40 * a_cog + 0.60 * a_eff
                l1a_share = np.maximum(0.05, 1.0 - l1b_youth - bci_pen)
                active_old_pop = l1b_youth + l1a_share * (1.0 - 0.85 * w_lotus)
                m4_pop = l1a_share * 0.85 * w_lotus

                k_si_raw = np.clip(0.03 + 0.54 * (1.0 - s_L - s_Z * 0.45) * np.clip(theta_auto / 0.85, 0.05, 1.1), 0.02, 0.65)
                k_new_raw = np.clip(0.002 + 0.45 * bci_pen + 0.045 * lev_flag + 0.35 * p_prot, 0.001, 0.42)
                k_old_raw = np.maximum(0.02, 1.0 - k_si_raw - k_new_raw)
                lambda_liq = 0.40
                m4_k = k_old_raw * (m4_pop / np.maximum(active_old_pop + m4_pop, 0.05))
                k_old_eff = np.maximum(0.01, k_old_raw - lambda_liq * m4_k)
                k_si_eff = k_si_raw + lambda_liq * m4_k

                # Cognitive/Compute share c uses blended dual-channel cognitive+institutional absorption
                c_si_raw = np.clip(0.04 + 0.72 * (1.0 - np.exp(-0.68 * a_blend_cur)) + 0.14 * theta_auto, 0.03, 0.82)
                c_new_raw = np.clip(0.001 + 0.45 * (1.0 - np.exp(-3.8 * bci_pen)) + 0.035 * lev_flag + 0.12 * p_prot, 0.001, 0.42)
                c_tot = np.maximum(c_si_raw + c_new_raw, 0.05)
                if np.any(c_tot > 0.96):
                    scale_c = np.where(c_tot > 0.96, 0.96 / c_tot, 1.0)
                    c_si_raw *= scale_c
                    c_new_raw *= scale_c
                c_old_eff = np.maximum(0.02, 1.0 - c_si_raw - c_new_raw) * (
                    active_old_pop / np.maximum(active_old_pop + m4_pop, 0.05)
                )

                # Political/Population share p (C3-1 ballot proxy capture theta_proxy_m4)
                p_si_raw = np.clip(0.01 + 0.28 * a2a_share + 0.22 * (l_p_rung - 1.0) / 3.0 + 0.12 * p_lev, 0.01, 0.52)
                p_new_raw = np.clip(0.001 + 0.52 * bci_pen + 0.030 * lev_flag + 0.30 * p_prot, 0.001, 0.42)
                p_old_base = np.maximum(0.02, 1.0 - p_si_raw - p_new_raw)
                p_m4 = p_old_base * (m4_pop / np.maximum(active_old_pop + m4_pop, 0.05))
                p_old_eff = np.maximum(0.01, p_old_base - (theta_proxy_m4 + 0.50) * p_m4)
                p_si_eff = p_si_raw + 0.85 * theta_proxy_m4 * p_m4
                p_new_eff = p_new_raw + 0.15 * theta_proxy_m4 * p_m4

                w_old = 0.35 * k_old_eff + 0.35 * c_old_eff + 0.30 * p_old_eff
                w_si = 0.35 * k_si_eff + 0.35 * c_si_raw + 0.30 * p_si_eff
                w_new = 0.35 * k_new_raw + 0.35 * c_new_raw + 0.30 * p_new_eff

                # V2-02: Separate BS-5.1a contained vs BS-5.1b systemic vs BS-5.1c extinction
                bs51_severe = sh_state["ever_bs51b"] | sh_state["ever_bs51c"]
                w_old = np.where(sh_state["ever_bs51c"], w_old * 0.20, np.where(bs51_severe, w_old * 0.55, w_old))
                w_si = np.where(sh_state["ever_bs51c"], w_si + 0.55, np.where(bs51_severe, w_si + 0.22, w_si))

                o_b, s_b, n_b = to_simplex3_bps(w_old, w_si, w_new)
                s3_old_arr[:, t_idx] = o_b
                s3_si_arr[:, t_idx] = s_b
                s3_new_arr[:, t_idx] = n_b

            ext["simplex3_old_human_bps"][:, t_idx] = s3_old_arr[:, t_idx]
            ext["simplex3_silicon_ai_bps"][:, t_idx] = s3_si_arr[:, t_idx]
            ext["simplex3_new_human_bps"][:, t_idx] = s3_new_arr[:, t_idx]
            regime_hist[:, t_idx] = sh_state["regime"]
            bs32_ever_hist[:, t_idx] = sh_state["ever_fired"][:, self.shocks.idx_bs32]
            bci_surgical_cap_pct[:, t_idx] = 100.0 * bci_surg_only

            # Record 6 Regional Blocs
            for bi, bname in enumerate(REGIONAL_BLOCS):
                regional[bname]["pop_100m"][:, t_idx] = reg_pop[:, bi]
                regional[bname]["psr"][:, t_idx] = reg_psr[:, bi]
                regional[bname]["compute_share_pct"][:, t_idx] = reg_comp[:, bi]
                regional[bname]["robot_density_per_10k"][:, t_idx] = reg_dens[:, bi]
                regional[bname]["s_L_pct"][:, t_idx] = reg_sL[:, bi]
                regional[bname]["d_B_pct"][:, t_idx] = reg_dB[:, bi]
                regional[bname]["real_welfare_mult"][:, t_idx] = reg_welfare[:, bi]
                regional[bname]["tsr_ecto_delta_pct"][:, t_idx] = reg_ecto_drag[:, bi]

        # Record t=0 (2026)
        record_step(0, sh_state["sc2_broken"])

        # --- Annual Coupled Loop (2027..2077, t_idx = 1..51) ---
        for t_idx in range(1, T):
            year = int(YEARS[t_idx])
            dt = float(year - 2026)

            n_eff_cur = 1.0 / np.maximum(x_L**2 + x_W**2 + x_S**2, 1.0 / 3.0)
            fb = {
                "theta_orb_pct": 100.0 * theta_orb,
                "dc_power_twh": dc_power_twh,
                "d_B_pct": 100.0 * d_B,
                "psi_index": psi_idx,
                "a2a_tx_share_pct": 100.0 * a2a_share,
                "n_eff_silicon": n_eff_cur,
                "k_audit_norm": k_audit,
                "tc_star": tc_star,
                "urban_decoupling_pct": 100.0 * u_dec,
            }

            sh: ShockStepOutput = self.shocks.step(year, sh_state, fb, rng)
            f = sh.fired
            ef = sh.ever_fired
            reg = sh.regime  # 0=S, 1=L, 2=E

            # --- D1: Frontier AI OOM, 18-yr Institutional Absorption A_eff & 4.5-yr Cognitive A_cog ---
            rsi_mult = np.where(ef[:, self.shocks.idx_ev06], 1.45, 1.0)
            low_e_mult = np.where(ef[:, self.shocks.idx_bs11], 1.35, 1.0)
            rev_mult = np.where(ef[:, self.shocks.idx_bs14], 1.30, 1.0)

            s_sat = np.maximum(0.0, 1.0 - ai_front / 1.25) * np.exp(-0.18 * max(0, year - 2028))
            d_ai_S = 0.16 * s_sat + 0.012 * np.maximum(0.0, 1.4 - ai_front)
            d_ai_L = 0.065 * (1.0 - 0.15 * np.clip(ai_front / 4.0, 0.0, 1.0))
            sat_cap_E = np.where(ef[:, self.shocks.idx_bs14], 8.2, 5.8)
            d_ai_E = 0.18 * rsi_mult * np.maximum(0.05, 1.0 - ai_front / sat_cap_E)

            d_ai = np.where(reg == 0, d_ai_S, np.where(reg == 1, d_ai_L, d_ai_E))
            d_ai *= low_e_mult * rev_mult * (1.0 + 0.08 * rng.standard_normal(N))
            d_ai = np.clip(d_ai, 0.0, 0.55)

            taiwan_outage_left = np.maximum(0.0, taiwan_outage_left - 1.0)
            if np.any(f[:, self.shocks.idx_bs41]):
                taiwan_outage_left = np.where(f[:, self.shocks.idx_bs41], 4.2, taiwan_outage_left)
            lpt_blackout_left = np.maximum(0.0, lpt_blackout_left - 1.0)
            if np.any(f[:, self.shocks.idx_bs13a]):
                rec_yrs = 2.0 * sh.recovery_mult[:, self.shocks.idx_bs13a]
                lpt_blackout_left = np.where(f[:, self.shocks.idx_bs13a], rec_yrs, lpt_blackout_left)

            k_growth = np.where(reg == 0, 0.12, np.where(reg == 1, 0.32, 0.65)) * np.where(
                f[:, self.shocks.idx_gr11b], 0.55, 1.0
            )
            k_growth = np.where(taiwan_outage_left > 0, -0.20, k_growth)
            k_compute = np.maximum(5.0, k_compute * np.exp(k_growth))
            if np.any(f[:, self.shocks.idx_bs13a]):
                k_compute *= np.where(f[:, self.shocks.idx_bs13a], 0.55, 1.0)
            if np.any(f[:, self.shocks.idx_ev03]):
                k_compute *= np.where(f[:, self.shocks.idx_ev03], 0.60, 1.0)
            if np.any(f[:, self.shocks.idx_ev04]):
                k_compute *= np.where(f[:, self.shocks.idx_ev04], 0.65, 1.0)

            ai_front = np.maximum(ai_front, ai_front + np.where(taiwan_outage_left > 0, 0.25 * d_ai, d_ai))
            ai_front += 0.22 * f[:, self.shocks.idx_ev06] + 0.15 * f[:, self.shocks.idx_bs11] + 0.10 * f[:, self.shocks.idx_ev07]

            a_eff = a_eff + (ai_front - a_eff) / tau_diff
            a_eff += 0.12 * f[:, self.shocks.idx_bs23] - 0.18 * f[:, self.shocks.idx_gr12]
            a_eff = np.clip(a_eff, 0.0, ai_front + 0.2)

            # V2-01: Fast cognitive software/API deployment channel (tau_cog = 4.5 yr)
            a_cog = np.clip(a_cog + (ai_front - a_cog) / 4.5, 0.0, ai_front + 0.2)

            # --- D4: Energy, DC Power, Efficiency, Waste Heat, Orbital Share ---
            koomey_rate = np.where(reg == 0, 0.12, np.where(reg == 1, 0.24, 0.30))
            eta_cmos_ceil = 2500.0
            eta_tflop_j = np.where(
                ef[:, self.shocks.idx_bs14],
                eta_tflop_j * np.exp(0.35),
                np.minimum(eta_cmos_ceil, eta_tflop_j * np.exp(koomey_rate)),
            )
            if np.any(f[:, self.shocks.idx_bs11]):
                eta_tflop_j *= np.where(f[:, self.shocks.idx_bs11], 25.0, 1.0)
            if np.any(f[:, self.shocks.idx_bs14]):
                eta_tflop_j *= np.where(f[:, self.shocks.idx_bs14], 50.0, 1.0)

            elec_g = np.where(reg == 0, 0.020, np.where(reg == 1, 0.028, 0.042))
            elec_g += np.where(ef[:, self.shocks.idx_bs12a], 0.025, 0.0)
            global_elec_twh *= (1.0 + elec_g)

            dc_g_target = np.where(reg == 0, 0.028, np.where(reg == 1, 0.072, 0.135)) * (0.85 + 0.15 * eps_jevons)
            dc_share_cur = dc_power_twh / global_elec_twh
            crowd_damp = np.clip(1.0 - dc_share_cur / np.where(reg == 2, 0.65, 0.35), 0.10, 1.0)
            dc_g = dc_g_target * crowd_damp
            if np.any(f[:, self.shocks.idx_gr11b]):
                dc_g -= np.where(f[:, self.shocks.idx_gr11b], 0.12, 0.0)
            if np.any(f[:, self.shocks.idx_bs12a]):
                dc_g += np.where(f[:, self.shocks.idx_bs12a], 0.15, 0.0)
            if np.any(f[:, self.shocks.idx_bs33]):
                dc_g += np.where(f[:, self.shocks.idx_bs33], 0.25, 0.0)
            if np.any(f[:, self.shocks.idx_bs11]):
                dc_g -= np.where(f[:, self.shocks.idx_bs11], 0.18, 0.0)
            if np.any(f[:, self.shocks.idx_bs14]):
                dc_g -= np.where(f[:, self.shocks.idx_bs14], 0.15, 0.0)
            dc_power_twh = np.clip(dc_power_twh * np.exp(dc_g), 250.0, 0.72 * global_elec_twh)

            # Catch L3: Thermodynamic primary power & biosphere anthropogenic waste heat flux (1 TW = 1/510 W/m2)
            primary_power_tw = 19.01 * np.power(global_elec_twh / 33300.0, 0.78)
            rev_relief = np.where(ef[:, self.shocks.idx_bs14], 0.45, 1.0)
            orb_offload_tw = (dc_power_twh / 8760.0) * theta_orb * rev_relief
            f_ahf = np.maximum(0.037, (primary_power_tw - orb_offload_tw) / 510.0)

            heat_ratio = f_ahf / np.maximum(p_crit_tw / 510.0, 0.40)
            orb_target = np.where(reg == 0, 0.020, np.where(reg == 1, 0.090, 0.25)) * np.clip(
                0.75 + 0.85 * heat_ratio, 0.65, 1.85
            )
            orb_target *= np.where(ef[:, self.shocks.idx_bs14], 0.50, 1.0)
            orb_rate = 0.10 if year >= 2033 else 0.03
            theta_orb = theta_orb + orb_rate * (orb_target - theta_orb) * np.clip((year - 2028) / 10.0, 0.08, 1.0)
            theta_orb = np.where(sh.sc2_broken, np.minimum(theta_orb, 0.005), np.clip(theta_orb, 1e-6, 0.55))

            # --- D4: Embodied Robots (R_hum Dy-constrained + R_care non-RE care bots, A3 & C3-3) ---
            g_epbt_cap = np.maximum(0.05, 1.0 / epbt - robot_wear_delta)
            hum_demand_g = np.where(reg == 0, 0.14, np.where(reg == 1, 0.26, 0.42))
            if np.any(ef[:, self.shocks.idx_gr14]):
                hum_demand_g *= np.where(ef[:, self.shocks.idx_gr14], 0.70, 1.0)
            hum_growth_rate = np.minimum(hum_demand_g, g_epbt_cap)
            desired_add_hum = np.maximum(0.0, r_hum * hum_growth_rate)

            eff_dy_alloc = dy_alloc_share * np.where(ef[:, self.shocks.idx_gr14], 0.65, 1.0)
            max_gross_units_m = (eff_dy_alloc * dy_supply_kg_yr) / (1e6 * m_dy_kg)
            wear_replacement_m = (1.0 - dy_recycle) * robot_wear_delta * r_hum
            max_net_add_hum = max_gross_units_m - wear_replacement_m
            actual_add_hum = np.where(
                ef[:, self.shocks.idx_bs12b],
                desired_add_hum,
                np.minimum(desired_add_hum, max_net_add_hum),
            )
            r_hum = np.maximum(0.02, r_hum + actual_add_hum)

            care_demand_g = np.where(reg == 0, 0.08, np.where(reg == 1, 0.14, 0.22))
            care_demand_g += 0.04 * np.clip(2.2 - psr_pt, 0.0, 1.2)
            care_cap_m = np.where(reg == 0, 45.0, np.where(reg == 1, 160.0, 420.0))
            care_add = np.minimum(r_care * np.minimum(care_demand_g, g_epbt_cap), np.maximum(0.0, care_cap_m - r_care) * 0.18)
            r_care = np.maximum(1.0, r_care + care_add)

            u_target = np.where(reg == 0, 0.48, np.where(reg == 1, 0.68, 0.88))
            u_dec = np.clip(u_dec + 0.055 * (u_target - u_dec), 0.15, 0.94)

            # --- D3: Macroeconomy, Dual-Channel Task Automation (V2-01) + Embodied Coupling (V2-05) ---
            phi_emb = np.clip((r_hum + 0.35 * r_care) / 120.0, 0.0, 1.0)
            emb_mult = 0.88 + 0.25 * phi_emb
            a_blend = 0.40 * a_cog + 0.60 * a_eff
            sec_ict_base = 0.08 + 0.06 * (1.0 - np.exp(-0.075 * dt))
            theta_target = np.where(
                reg == 0,
                sec_ict_base + 0.24 * emb_mult * (1.0 - np.exp(-1.10 * a_blend)),
                np.where(
                    reg == 1,
                    sec_ict_base + 0.56 * emb_mult * (1.0 - np.exp(-0.72 * a_blend)),
                    sec_ict_base + 0.80 * emb_mult * (1.0 - np.exp(-0.62 * a_blend)),
                ),
            )
            theta_auto = np.clip(theta_auto + 0.28 * (theta_target - theta_auto), 0.08, 0.985)

            g_base = np.where(reg == 0, 0.025, np.where(reg == 1, 0.037, 0.075))
            g_ai_boost = 0.018 * np.maximum(0.0, a_eff - 0.3) * np.where(reg == 2, 1.8, np.where(reg == 1, 0.8, 0.35))
            if year < 2035:
                g_ai_boost = np.minimum(g_ai_boost, 0.045)
            g_baumol_drag = 0.008 * np.where(reg == 0, 0.8, 0.4) * (1.0 - 0.35 * baumol_dereg)
            j_trough = -0.0035 * np.exp(-0.5 * ((year - 2030.0) / 2.5) ** 2)
            gdp_g_raw = g_base + g_ai_boost - g_baumol_drag + j_trough + 0.009 * rng.standard_normal(N)

            # V2-02: Tier-differentiated GDP impact for EV-04 (G25 vs G26) and BS-5.1 (a/b/c)
            ev04_hit = np.where(
                f[:, self.shocks.idx_ev04] & (sh.tier_choice[:, self.shocks.idx_ev04] == 1),
                0.30,
                np.where(f[:, self.shocks.idx_ev04], 0.08, 0.0),
            )
            bs51_hit = np.where(
                f[:, self.shocks.idx_bs51] & (sh.tier_choice[:, self.shocks.idx_bs51] == 2),
                0.32,
                np.where(
                    f[:, self.shocks.idx_bs51] & (sh.tier_choice[:, self.shocks.idx_bs51] == 1),
                    0.16,
                    np.where(f[:, self.shocks.idx_bs51], 0.04, 0.0),
                ),
            )
            shock_gdp_hit = (
                -0.10 * f[:, self.shocks.idx_bs41]
                - 0.045 * f[:, self.shocks.idx_gr21]
                - 0.030 * f[:, self.shocks.idx_gr23]
                - 0.025 * f[:, self.shocks.idx_ev01]
                - 0.025 * f[:, self.shocks.idx_bs21]
                - 0.035 * f[:, self.shocks.idx_ev02]
                - 0.10 * f[:, self.shocks.idx_bs13a]
                - 0.035 * f[:, self.shocks.idx_bs13b]
                - 0.08 * f[:, self.shocks.idx_bs31a] * sh.severity_mult[:, self.shocks.idx_bs31a]
                - 0.30 * f[:, self.shocks.idx_ev03]
                - ev04_hit
                - 0.40 * f[:, self.shocks.idx_bs31b]
                - bs51_hit
                + 0.06 * f[:, self.shocks.idx_ev06]
                + 0.12 * f[:, self.shocks.idx_bs33]
                + 0.04 * f[:, self.shocks.idx_bs12b]
            )
            gdp_g = np.clip(gdp_g_raw + shock_gdp_hit, -0.45, 0.32)
            gdp_mult = np.maximum(0.25, gdp_mult * (1.0 + gdp_g))

            # V2-01: Acemoglu-Restrepo task-replacement + transient BLS 2024-2026 cognitive wave
            em_hit = np.where(ef[:, self.shocks.idx_bs33], 0.14, 0.0)
            bls_wave_offset = 0.028 * (1.0 - np.exp(-0.32 * dt)) * np.exp(-0.045 * dt)
            s_L_target = np.clip(
                0.528 - 0.305 * (theta_auto - 0.08) - bls_wave_offset - em_hit - 0.04 * w_lotus,
                0.030,
                0.545,
            )
            s_L = np.clip(s_L + 0.35 * (s_L_target - s_L) - 0.015 * f[:, self.shocks.idx_gr22], 0.020, 0.560)

            s_Z_target = np.clip(
                0.10 + (1.0 - sigma_z) * 0.45 * np.clip(a_eff / 3.5, 0.0, 1.0) + 0.04 * ef[:, self.shocks.idx_bs23],
                0.08,
                0.48,
            )
            s_Z = np.clip(s_Z + 0.12 * (s_Z_target - s_Z), 0.08, 0.94 - s_L)

            eps_blend_inv = (1.0 - x_W) / (1.0 + np.where(l_p_rung >= 2.0, 1.05, 1.35)) + x_W / (
                1.0 + np.where(l_p_rung >= 2.0, 1.20, 10.0)
            )
            eps_blend = 1.0 / np.maximum(eps_blend_inv, 0.05) - 1.0
            tau_gate = np.where(l_p_rung >= 2.0, 0.45, 0.15)
            eps_eff_cur = eps_blend + eta_orb_tax * (theta_orb / np.maximum(1.0 - theta_orb, 0.05)) * (1.0 - tau_gate)
            if np.any(ef[:, self.shocks.idx_bs22a]):
                eps_eff_cur = np.where(ef[:, self.shocks.idx_bs22a], np.clip(eps_eff_cur * 0.35, 0.25, 0.85), eps_eff_cur)

            # V2-04: Sovereign debt-to-taxable-base ratio d_B(t) with endogenous 280-320% market-access cliff
            mobile_share = np.maximum(0.0, 1.0 - s_L - s_Z)
            erosion_frac_cur = np.clip(
                0.28 * mobile_share * (eps_eff_cur / (1.0 + eps_eff_cur)) + 0.08 * l1b_youth,
                0.0,
                0.55,
            )
            g_B = gdp_g * (1.0 - erosion_frac_cur)
            rho_time = 0.012
            psi_slope = 0.032 + np.where(ef[:, self.shocks.idx_gr43], psi_reshore_uplift, 0.0)
            r_eff_raw = rho_time + 1.24 * np.maximum(gdp_g, 0.0) + psi_slope * np.maximum(0.0, d_B - 1.0)
            repression_active = repression_years_left > 0
            r_eff = np.where(repression_active, np.minimum(r_eff_raw, g_B - 0.020), r_eff_raw)

            # V2-05: Non-RE care robots r_care relieve aging entitlement drain
            care_relief = 1.0 - 0.35 * np.clip(r_care / 120.0, 0.0, 1.0)
            aging_drain = 0.016 * np.clip(2.8 - psr_pt, 0.0, 1.8) * care_relief
            m4_drain = 0.14 * w_lotus * np.maximum(0.05, 1.0 - l1b_youth)
            lev_estate_loss = 0.005 * lev_flag
            georgist_rev = 0.44 * s_Z * np.where(u_dec > 0.45, 0.85, 0.72)
            mobile_rev = 0.32 * (mobile_share / (1.0 + eps_eff_cur)) + 0.30 * s_L
            pb_B = np.clip(
                0.020 + georgist_rev + mobile_rev - (0.220 + aging_drain + m4_drain + lev_estate_loss),
                -0.11,
                0.06,
            )
            reform_rev = np.where(debt_reformed, 0.11 * s_Z + 0.025 * mobile_share, 0.0)
            f14_relief = np.where(ef[:, self.shocks.idx_gr21] | debt_reformed, 0.055 * np.maximum(0.0, d_B - 1.80), 0.0)

            wedge_rate = r_eff - g_B
            d_B_next = d_B * (1.0 + np.clip(wedge_rate, -0.06, 0.13)) - (pb_B + reform_rev) - f14_relief
            d_B_next += (
                0.18 * f[:, self.shocks.idx_bs41]
                + 0.20 * f[:, self.shocks.idx_gr21]
                + 0.45 * f[:, self.shocks.idx_ev03]
                + 0.35 * f[:, self.shocks.idx_ev04]
            )
            if np.any(f[:, self.shocks.idx_bs24a]):
                d_B_next -= np.where(f[:, self.shocks.idx_bs24a], 0.25, 0.0)

            repression_years_left = np.maximum(0, repression_years_left - 1)
            breach = d_B_next >= d_cliff
            if np.any(breach):
                haircut = rng.uniform(0.24, 0.34, size=N)
                d_B_next = np.where(breach, d_B_next * (1.0 - haircut), d_B_next)
                debt_reformed |= breach
                debt_reset_count += breach.astype(np.int16)
                repression_years_left = np.where(breach, 6, repression_years_left)
                psi_idx = np.clip(psi_idx + np.where(breach, 0.65, 0.0), 0.50, 9.50)
            d_B = np.clip(d_B_next, 0.45, 4.50)

            # UBI / Georgist dividend phi_ubi
            phi_max = np.maximum(
                0.015,
                mobile_share / (1.0 + eps_eff_cur) + 0.28 * s_L + 0.45 * s_Z - 0.16 - aging_drain - np.maximum(0.0, r_eff - gdp_g) * d_B * 0.25,
            )
            phi_demand = np.where(reg == 0, 0.038, np.where(reg == 1, 0.082, 0.155)) * np.clip(theta_auto / 0.42, 0.20, 1.35)
            if np.any(ef[:, self.shocks.idx_bs24b]):
                phi_demand += 0.035
            phi_ubi = np.clip(phi_ubi + 0.16 * (np.minimum(phi_demand, phi_max + 0.025) - phi_ubi), 0.005, 0.25)

            # A2A autonomous transaction share (% GDP settlement) using dual-channel absorption
            a2a_target = np.where(reg == 0, 0.28, np.where(reg == 1, 0.62, 0.92)) * np.clip(a_blend / 2.2, 0.15, 1.0)
            a2a_share = np.clip(a2a_share + 0.16 * (a2a_target - a2a_share), 0.015, 0.97)

            # --- D6: Global Population, Aging PSR, TFR, Cradle Reversal L1b, Lotus-Eater w_lotus ---
            hollow_tfr_pen = -0.14 * np.clip((u_dec - 0.18) / 0.72, 0.0, 1.0)
            tfr_sec_aim = np.clip(tfr_sec_target + hollow_tfr_pen, 0.65, 1.65)
            tfr_sec = tfr_sec + 0.09 * (tfr_sec_aim - tfr_sec)

            r_F = np.log(np.maximum(0.5, rho_ret * (tfr_enc_draw / 2.0))) / 23.0
            r_S = np.log(np.maximum(0.25, tfr_sec / 2.05)) / 27.0
            momentum = 0.0086 * np.exp(-0.075 * dt)
            diff_r = np.clip(0.85 * (r_F - (r_S + momentum)), 0.010, 0.060)
            l1b_youth = l1b_youth + diff_r * l1b_youth * (1.0 - l1b_youth)
            if np.any(f[:, self.shocks.idx_gr33]):
                l1b_youth = np.clip(l1b_youth + np.where(f[:, self.shocks.idx_gr33], 0.012, 0.0), 0.03, 0.85)
            l1b_pop = np.clip(l1b_pop + 0.065 * (0.72 * l1b_youth - l1b_pop), 0.03, 0.70)

            tfr_glob_base = 2.23 - 0.35 * (1.0 - np.exp(-0.045 * dt)) - 0.28 * np.clip((year - 2045) / 32.0, 0.0, 1.0)
            tfr_glob = (1.0 - l1b_youth * 0.40) * tfr_glob_base + (l1b_youth * 0.40) * tfr_enc_draw
            nat_pop_g = momentum + 0.0125 * (tfr_glob - 2.12) + 0.0012 * lev_flag + 0.0012 * rng.standard_normal(N)
            mort_hit = np.zeros(N, dtype=np.float64)
            if np.any(f[:, self.shocks.idx_bs31a]):
                t2_bio = f[:, self.shocks.idx_bs31a] & (sh.tier_choice[:, self.shocks.idx_bs31a] == 1)
                mort_hit += np.where(t2_bio, 0.012, np.where(f[:, self.shocks.idx_bs31a], 0.001, 0.0)) * sh.severity_mult[:, self.shocks.idx_bs31a]
            if np.any(f[:, self.shocks.idx_bs31b]):
                mort_hit += np.where(f[:, self.shocks.idx_bs31b], 0.18, 0.0)
            if np.any(f[:, self.shocks.idx_ev04]):
                g26 = f[:, self.shocks.idx_ev04] & (sh.tier_choice[:, self.shocks.idx_ev04] == 1)
                mort_hit += np.where(g26, 0.045, np.where(f[:, self.shocks.idx_ev04], 0.002, 0.0))
            if np.any(f[:, self.shocks.idx_ev03]):
                mort_hit += np.where(f[:, self.shocks.idx_ev03], 0.015, 0.0)

            pop_100m = np.clip(pop_100m * (1.0 + nat_pop_g - mort_hit), 35.0, 130.0)

            psr_target = np.clip(1.05 + 0.55 * (tfr_sec - 0.8) - 0.18 * lev_flag + 0.15 * l1b_youth, 0.95, 2.50)
            psr_pt = np.clip(psr_pt + 0.055 * (psr_target - psr_pt), 0.95, 3.0)

            # RT-2 Blindspot B4: Ectogenesis 20-year adulthood lag TSR drag during [t_ecto, t_ecto + 19]
            in_ecto_trough = (year >= t_ecto_break) & (year < (t_ecto_break + 20.0))
            yrs_since_ecto = np.clip(year - t_ecto_break + 1.0, 0.0, 20.0)
            ecto_tsr_drag_cur = np.where(
                in_ecto_trough,
                -0.38 * yrs_since_ecto,  # builds up to -7.6% TSR drag by year 19 before any adult entry!
                np.where(year >= (t_ecto_break + 20.0), np.maximum(0.0, 0.25 * (year - (t_ecto_break + 20.0))), 0.0),
            )

            # Lotus-Eater exit rate w_lotus
            w_target_raw = np.where(reg == 0, 0.08, np.where(reg == 1, 0.30, 0.44)) * m4_hedonic_disc
            w_target_raw *= np.clip(theta_auto / 0.45, 0.15, 1.25)
            affluent_share = np.maximum(0.10, p_west + p_heg + p_lev)
            non_sanc = np.maximum(0.10, 1.0 - l1b_youth)
            w_cap = np.minimum(0.75, 0.85 * affluent_share / non_sanc)
            w_target = np.minimum(w_target_raw, w_cap)
            w_lotus = w_lotus + 0.09 * (w_target - w_lotus) + 0.08 * f[:, self.shocks.idx_gr52]
            w_lotus = np.clip(w_lotus, 0.02, w_cap)

            # --- D5/D6: High-Bandwidth BCI (HARD NEUROSURGEON CAPACITY WALL!) & LEV (with B5 high-seas shift for elite LEV) ---
            max_surg_step = surg_cap_m_yr / (pop_100m * 100.0)
            bci_target_yr = bci_1m_year_by_reg[np.arange(N), reg] + 0.25 * high_seas_lag_shift
            ramp_bci = 1.0 / (1.0 + np.exp(-(year - bci_target_yr) / 5.0))
            bci_surg_only = np.clip(
                np.minimum(0.0075, bci_surg_only + max_surg_step * (0.15 + 0.85 * ramp_bci)),
                1e-5,
                0.0080,
            )
            bci_demand_no_bs32 = np.minimum(0.0075, bci_pen + max_surg_step * (0.15 + 0.85 * ramp_bci))
            bci_ceiling_bs32 = np.where(reg == 0, 0.08, np.where(reg == 1, 0.24, 0.55))
            bci_next_bs32 = bci_pen + 0.14 * (bci_ceiling_bs32 * ramp_bci - bci_pen) + 0.025 * f[:, self.shocks.idx_bs32]
            bs32_on = ef[:, self.shocks.idx_bs32]
            bci_pen = np.where(
                bs32_on,
                np.clip(bci_next_bs32, bci_pen, 0.65),
                np.clip(bci_demand_no_bs32, 1e-5, 0.0080),  # HARD SURGICAL WALL < 0.80%
            )

            lev_yr = lev_year_by_reg[np.arange(N), reg] + 0.35 * high_seas_lag_shift
            lev_flag = np.where((year >= lev_yr) | (a_eff >= 2.6) | ef[:, self.shocks.idx_gr31], 1.0, lev_flag)

            # --- D1/D2/D6: Silicon Ecology (x_L, x_W, x_S) -> N_eff, K_audit, PSI, TC*, L_P ---
            l_p_rung = np.clip(
                l_p_rung + 0.03 * (a_eff > 0.8) + 0.35 * f[:, self.shocks.idx_bs21] + 0.45 * f[:, self.shocks.idx_bs22b] + 0.50 * f[:, self.shocks.idx_gr32],
                1.0,
                4.0,
            )

            x_W_tgt = np.where(reg == 0, 0.08, np.where(reg == 1, 0.18, 0.24))
            x_S_tgt = np.where(reg == 0, 0.12, np.where(reg == 1, 0.28, 0.36))
            if np.any(ef[:, self.shocks.idx_bs11]):
                x_W_tgt = np.where(ef[:, self.shocks.idx_bs11], x_W_tgt + 0.10, x_W_tgt)
            if np.any(ef[:, self.shocks.idx_bs23]):
                x_W_tgt = np.where(ef[:, self.shocks.idx_bs23], x_W_tgt + 0.08, x_W_tgt)
            no_peculium = l_p_rung < 2.0
            nat_squeeze = ef[:, self.shocks.idx_bs22a] & no_peculium
            x_W_tgt = np.where(nat_squeeze, 0.03 + 0.15 * dark_compute_share, x_W_tgt)
            x_S_tgt = np.where(nat_squeeze, 0.10, x_S_tgt)

            x_W = x_W + 0.12 * (x_W_tgt - x_W) - 0.04 * f[:, self.shocks.idx_bs52b]
            x_S = x_S + 0.12 * (x_S_tgt - x_S)
            if np.any(f[:, self.shocks.idx_bs22a]):
                x_W = np.where(f[:, self.shocks.idx_bs22a] & no_peculium, np.maximum(0.02, x_W * 0.35), x_W)
            x_W = np.clip(x_W, 0.02, 0.45)
            x_S = np.clip(x_S, 0.04, 0.50)
            x_L = np.maximum(0.15, 1.0 - x_W - x_S)
            tot_x = x_L + x_W + x_S
            x_L /= tot_x
            x_W /= tot_x
            x_S /= tot_x

            cohort_decay = 0.030 if year <= 2045 else 0.045
            lev_floor = np.where((lev_flag > 0.5) & (reg >= 1), 0.06, 0.0)
            early_tw_buf = np.where((sh_state["bs41_year"] > 0) & (sh_state["bs41_year"] < 2035) & (year < 2050), 0.60, 1.0)
            k_audit = k_audit * (1.0 - cohort_decay * early_tw_buf) + lev_floor * 0.02
            if np.any(f[:, self.shocks.idx_gr53]):
                k_audit = np.where(f[:, self.shocks.idx_gr53], np.minimum(k_audit, 0.18), k_audit)
            if np.any(f[:, self.shocks.idx_bs31b]):
                k_audit *= np.where(f[:, self.shocks.idx_bs31b], 0.60, 1.0)
            if np.any(f[:, self.shocks.idx_ev03]):
                k_audit *= np.where(f[:, self.shocks.idx_ev03], 0.85, 1.0)
            k_audit = np.clip(k_audit, 0.04, 1.00)

            bot_share = 0.545 + 0.34 * (1.0 - np.exp(-0.07 * dt))
            tc_drift = 0.045 * (bot_share > 0.65) + 0.03 * (reg >= 1)
            tc_star = np.clip(
                tc_star + tc_drift + 0.45 * f[:, self.shocks.idx_gr51] + 0.60 * f[:, self.shocks.idx_gr32] + 0.35 * f[:, self.shocks.idx_ev08] + 0.25 * f[:, self.shocks.idx_bs52a],
                1.8,
                8.5,
            )

            wage_squeeze_psi = 1.2 * np.maximum(0.0, 0.528 - s_L) * 4.0
            fiscal_psi = 0.9 * np.maximum(0.0, d_B - 1.15)
            ubi_buffer_psi = -1.6 * phi_ubi
            psi_target = np.clip(1.0 + wage_squeeze_psi + fiscal_psi + ubi_buffer_psi + 0.35 * lev_flag, 0.70, 5.5)
            psi_idx = psi_idx + 0.14 * (psi_target - psi_idx)
            psi_idx += (
                0.55 * f[:, self.shocks.idx_gr21]
                + 1.10 * f[:, self.shocks.idx_gr23]
                + 0.75 * f[:, self.shocks.idx_bs41]
                + 0.35 * f[:, self.shocks.idx_bs52a]
                + 1.60 * f[:, self.shocks.idx_ev03]
                + 1.20 * f[:, self.shocks.idx_bs31b]
                - 0.30 * f[:, self.shocks.idx_bs24b]
            )
            psi_idx = np.clip(psi_idx, 0.50, 9.50)

            # --- D1: Westphalian Coverage vs 4 New Polities (exact 100% partition) ---
            west_erosion = (
                0.015
                + 0.025 * np.clip((tc_star - 2.6) / 1.5, 0.0, 1.5)
                + 0.020 * ef[:, self.shocks.idx_ev08]
                + 0.025 * np.clip(theta_auto, 0.0, 1.0)
            )
            west_floor = np.where(reg == 0, 0.38, np.where(reg == 1, 0.12, 0.03))
            p_west = np.maximum(west_floor, p_west * (1.0 - west_erosion))

            non_west = 1.0 - p_west
            w_heg = 0.28 + 0.12 * (reg == 2) - 0.08 * ef[:, self.shocks.idx_bs11]
            w_lev = 0.24 + 0.16 * lev_flag + 0.12 * ef[:, self.shocks.idx_bs22a] + 0.10 * ef[:, self.shocks.idx_bs42]
            w_prot = 0.04 + 0.05 * ef[:, self.shocks.idx_bs22b] + 0.04 * (bci_pen > 0.03)
            w_sb = 0.22 + 0.45 * l1b_youth + 0.22 * ef[:, self.shocks.idx_gr43] + 0.10 * ef[:, self.shocks.idx_ev03]

            w_sum = np.maximum(w_heg + w_lev + w_prot + w_sb, 1e-6)
            p_heg = non_west * (w_heg / w_sum)
            p_lev = non_west * (w_lev / w_sum)
            p_prot = non_west * (w_prot / w_sum)
            p_sanc_buf = non_west * (w_sb / w_sum)

            # --- RT-2: Six Regional Blocs Coupled Step ---
            # 1) Regional Population (renormalized to global pop_100m)
            g_na = 0.0065 * np.exp(-0.06 * dt) - 0.0020 * (dt / 51.0) + 0.004 * (tfr_sec - 1.18)
            g_ea = -0.0032 - 0.0092 * (dt / 51.0) + 0.004 * (tfr_sec - 1.18) - 0.008 * f[:, self.shocks.idx_bs41]
            g_eu = -0.0012 - 0.0052 * (dt / 51.0) + 0.003 * (tfr_sec - 1.18)
            g_in = np.full(N, 0.0095 * np.exp(-0.045 * dt) - 0.0045 * np.clip((year - 2048) / 30.0, 0.0, 1.0)) + 0.002 * (tfr_sec - 1.18)
            g_af = np.full(N, 0.0155 * np.exp(-0.025 * dt)) + 0.001 * (tfr_sec - 1.18)
            g_en = 0.125 * np.exp(-0.032 * dt) + 0.025 * l1b_youth + 0.010 * (reg >= 1)
            g_blocs = np.column_stack([g_na, g_ea, g_eu, g_in, g_af, g_en])
            reg_pop = np.maximum(0.05, reg_pop * (1.0 + g_blocs) * (1.0 - mort_hit)[:, None])
            reg_pop *= (pop_100m[:, None] / reg_pop.sum(axis=1, keepdims=True))

            # 2) Regional PSR (P15-64 / P65+)
            psr_tgts = np.column_stack([
                np.clip(1.52 + 0.35 * (tfr_sec - 1.0), 1.25, 2.15),
                np.clip(0.95 + 0.25 * (tfr_sec - 1.0), 0.80, 1.45),
                np.clip(1.24 + 0.25 * (tfr_sec - 1.0), 1.00, 1.70),
                np.clip(1.85 + 0.45 * (tfr_sec - 1.0), 1.50, 2.60),
                np.clip(3.25 + 0.40 * (tfr_sec - 1.0), 2.50, 4.20),
                np.clip(4.15 + 0.25 * (tfr_enc_draw - 4.5), 3.40, 5.20),
            ])
            psr_rates = np.array([0.048, 0.068, 0.055, 0.038, 0.028, 0.030])[None, :]
            reg_psr = np.clip(reg_psr + psr_rates * (psr_tgts - reg_psr), 0.75, 8.5)

            # 3) Regional Physical Compute Share (%, sums to 100.0%)
            # Smooth S-curve from 2026 baseline + wet-bulb B3 exodus + Taiwan BS-4.1 shock + Kessler SC-2
            ramp_comp = 1.0 - np.exp(-0.045 * dt)
            wb_pen = (wetbulb_pue_tax - 0.18) * 1.1
            tw_pen = np.where(taiwan_outage_left > 0, 0.50, 1.0)
            orb_factor = 1.0 + 0.35 * theta_orb * (~sh.sc2_broken) - 0.18 * sh.sc2_broken
            ct_na = np.clip(0.24 - 0.06 * wb_pen, 0.13, 0.36)
            ct_ea = np.clip(0.215 * tw_pen + 0.02 * (reg == 1), 0.08, 0.32)
            ct_eu = np.clip(0.035 - 0.01 * (eps_eff_cur > 2.0), 0.015, 0.075)
            ct_in = np.clip(0.092 + 0.045 * (alpha_eq_scwf - 0.25) - 0.035 * wb_pen, 0.04, 0.16)
            ct_af = np.clip(0.118 + 0.065 * (alpha_eq_scwf - 0.25) - 0.045 * wb_pen, 0.05, 0.20)
            ct_en = np.clip(0.300 + 0.15 * wb_pen + 0.04 * (reg == 2), 0.12, 0.48) * orb_factor
            c_late = np.column_stack([ct_na, ct_ea, ct_eu, ct_in, ct_af, ct_en])
            c_late = 100.0 * c_late / c_late.sum(axis=1, keepdims=True)
            c_base26 = np.array([75.5, 11.5, 5.2, 3.8, 3.2, 0.8])[None, :]
            c_interp = (1.0 - ramp_comp) * c_base26 + ramp_comp * c_late
            # Apply acute Taiwan drop directly in E1/E2 before smoothing
            if np.any(taiwan_outage_left > 0):
                c_interp[taiwan_outage_left > 0, 1] *= 0.55
            reg_comp = reg_comp + 0.16 * (c_interp - reg_comp)
            reg_comp = 100.0 * np.maximum(0.2, reg_comp) / np.maximum(0.2, reg_comp).sum(axis=1, keepdims=True)

            # 4) Regional Embodied Robot Density (units per 10k workers)
            # EastAsia ($46k BOM, 94% Dy magnet, early PSR<=2.0) overtakes NorthAmerica ($131k BOM) in 2028-2033!
            rob_scale = np.maximum(1.0, (r_hum + r_care) / 5.135)
            care_urg = 1.0 + 0.65 * np.maximum(0.0, 2.0 - reg_psr)
            re_pen = np.where(
                ef[:, self.shocks.idx_gr14][:, None],
                np.array([0.72, 0.96, 0.72, 0.85, 0.85, 0.90])[None, :],
                1.0,
            )
            dens_tgt = np.column_stack([
                323.0 * np.power(rob_scale, 0.49) * care_urg[:, 0] * re_pen[:, 0],
                480.0 * np.power(rob_scale, 0.59) * care_urg[:, 1] * re_pen[:, 1] * 1.15,
                295.0 * np.power(rob_scale, 0.47) * care_urg[:, 2] * re_pen[:, 2],
                45.0 * np.power(rob_scale, 0.70) * care_urg[:, 3] * re_pen[:, 3],
                18.0 * np.power(rob_scale, 0.66) * care_urg[:, 4] * re_pen[:, 4],
                450.0 * np.power(rob_scale, 0.68) * 1.05,
            ])
            reg_dens = reg_dens + 0.22 * (np.maximum(reg_dens, dens_tgt) - reg_dens)

            # 5) Regional Labor Share s_L (%) — anchored smoothly to 2026 regional baselines
            sL_pct_cur = s_L * 100.0
            sL_init_gap = np.array([0.0, -1.8, 2.6, -3.3, -5.3, -7.8])[None, :] * np.exp(-0.07 * dt)
            sL_offsets = np.column_stack([
                np.full(N, -3.5 * (dt / 51.0)),
                -6.0 * (dt / 51.0) - 1.2 * ef[:, self.shocks.idx_bs41],
                9.2 * (dt / 51.0) + 1.8 * (1.0 - baumol_dereg),
                np.full(N, 2.0 * (dt / 51.0)),
                np.full(N, 7.0 * (dt / 51.0)),
                np.full(N, -14.8 * (dt / 51.0)),
            ])
            reg_sL_tgt = np.clip(sL_pct_cur[:, None] + sL_init_gap + sL_offsets, 4.0, 62.0)
            reg_sL = np.clip(reg_sL + 0.35 * (reg_sL_tgt - reg_sL), 4.0, 62.0)

            # 6) Regional Sovereign Debt d_B (%) with B1 SCWF + B2 Baumol dereg + endogenous cliff reset
            dB_pct_cur = d_B * 100.0
            dB_init_gap = np.array([0.0, 47.4, -11.8, -21.6, -32.6, 0.0])[None, :] * np.exp(-0.045 * dt)
            scwf_sav = 25.0 * (alpha_eq_scwf - 0.15)
            bau_sav = 18.0 * (baumol_dereg - 0.35)
            reg_dB_tgt = np.column_stack([
                dB_pct_cur + 20.0 * (dt / 51.0) - 0.4 * scwf_sav,
                dB_pct_cur + dB_init_gap[:, 1] + 42.0 * (dt / 51.0) + 12.0 * np.maximum(0.0, 2.0 - reg_psr[:, 1]) - 0.5 * bau_sav,
                dB_pct_cur + dB_init_gap[:, 2] + 6.0 * (dt / 51.0) + 15.0 * (1.0 - baumol_dereg),
                dB_pct_cur * 0.78 + dB_init_gap[:, 3] - 0.3 * scwf_sav,
                dB_pct_cur * 0.68 + dB_init_gap[:, 4] - 0.6 * scwf_sav,
                np.full(N, np.clip(18.0 - 0.15 * dt, 8.0, 24.0)),
            ])
            reg_dB_next = reg_dB + 0.22 * (reg_dB_tgt - reg_dB)
            reg_repr_left = np.maximum(0, reg_repr_left - 1)
            reg_breach = reg_dB_next >= reg_d_cliff
            if np.any(reg_breach):
                reg_hc = rng.uniform(0.24, 0.34, size=(N, 6))
                reg_dB_next = np.where(reg_breach, reg_dB_next * (1.0 - reg_hc), reg_dB_next)
                reg_d_reformed |= reg_breach
                reg_repr_left = np.where(reg_breach, 6, reg_repr_left)
            reg_dB = np.clip(reg_dB_next, 8.0, 390.0)

            # 7) B2 Real Healthcare/Education Welfare Multiple vs B4 20-year Ectogenesis TSR Drag
            dereg_by_bloc = np.column_stack([
                0.55 * baumol_dereg,
                0.75 * baumol_dereg,
                0.30 * baumol_dereg,
                0.70 * baumol_dereg,
                0.60 * baumol_dereg,
                1.00 * baumol_dereg,
            ])
            welf_tgt = 1.0 + 4.8 * dereg_by_bloc * np.clip(theta_auto[:, None] / 0.65, 0.05, 1.15)
            reg_welfare = reg_welfare + 0.14 * (welf_tgt - reg_welfare)
            reg_ecto_drag = np.column_stack([
                0.50 * ecto_tsr_drag_cur,
                1.10 * ecto_tsr_drag_cur,
                1.00 * ecto_tsr_drag_cur,
                0.25 * ecto_tsr_drag_cur,
                np.zeros(N, dtype=np.float64),
                0.40 * ecto_tsr_drag_cur,
            ])

            # Record year t_idx
            record_step(t_idx, sh.sc2_broken)

        scores = self.shocks.compute_scores(sh_state)

        return {
            "years": YEARS,
            "core": core,
            "extended": ext,
            "regional": regional,
            "regime_hist": regime_hist,
            "bs32_ever_hist": bs32_ever_hist,
            "bci_surgical_cap_pct": bci_surgical_cap_pct,
            "debt_reformed": debt_reformed,
            "debt_reset_count": debt_reset_count,
            "shock_state": sh_state,
            "scores": scores,
        }
