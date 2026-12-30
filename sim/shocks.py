"""
Coupled Stochastic Shock Engine (47 Nodes, 137 Directed Hawkes Edges, 23 Modifiers, Wave 3 C1-C5 Patches)
for Formal Psychohistory (2026-2077).

Directly loads `../data/shock_matrix_2027_2077.json`.
Vectorized NumPy + BLAS implementation for 120,000+ Monte Carlo trajectories.
"""

from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np


DATA_PATH = Path(__file__).resolve().parent.parent / "data" / "shock_matrix_2027_2077.json"

# 22 dominant regime-switching shocks (reproducing TR01-TR10 without double-counting)
DOMINANT_REGIME_SHOCKS = {
    "EV-01", "BS-4.1", "GR-1.2", "GR-1.1a", "GR-1.1b",
    "EV-06", "BS-1.1", "BS-1.4", "EV-07", "BS-2.2a",
    "EV-02", "EV-03", "EV-04", "BS-3.3", "BS-3.2",
    "GR-1.3", "BS-1.3a", "BS-1.3b", "BS-1.2a", "BS-1.2b",
    "BS-3.1b", "BS-5.1",
}

DOWNSIDE_WEIGHTS: Dict[str, float] = {
    "EV-03": 12.0,
    "EV-04": 11.0,
    "BS-3.1b": 14.0,
    "BS-5.1": 11.0,
    "BS-1.3a": 7.5,
    "BS-1.3b": 8.0,
    "BS-4.1": 6.5,
    "BS-3.1a": 6.0,
    "BS-4.2": 4.5,
    "BS-4.3": 4.5,
    "GR-2.1": 4.5,
    "GR-2.3": 4.0,
    "GR-5.3": 3.5,
    "GR-1.3": 3.0,
    "GR-1.1b": 2.5,
    "GR-1.1a": 1.5,
    "GR-1.2": 2.0,
    "GR-1.4": 2.0,
    "GR-2.2": 2.0,
    "GR-3.1": 2.0,
    "GR-3.2": 2.0,
    "GR-3.3": 1.5,
    "GR-4.1": 2.0,
    "GR-4.2": 3.0,
    "GR-4.3": 2.5,
    "GR-5.1": 2.0,
    "GR-5.2": 2.5,
    "BS-2.1": 3.0,
    "BS-2.2a": 3.0,
    "BS-5.2a": 2.0,
    "BS-5.2b": 3.5,
    "EV-01": 2.0,
    "EV-02": 3.5,
    "EV-05": 1.5,
    "EV-08": 2.0,
}

UPSIDE_WEIGHTS: Dict[str, float] = {
    "EV-06": 4.5,
    "BS-1.4": 5.0,
    "BS-1.1": 4.0,
    "BS-1.2b": 4.5,
    "BS-1.2a": 2.0,
    "BS-3.2": 3.5,
    "BS-3.3": 3.5,
    "EV-07": 2.5,
    "BS-2.2b": 1.5,
    "BS-2.4b": 1.5,
}


@dataclass
class ShockStepOutput:
    fired: np.ndarray               # (N, 47) bool: shocks occurring in year t
    ever_fired: np.ndarray          # (N, 47) bool: cumulative occurrence up to year t
    regime: np.ndarray              # (N,) int8: 0=R_S, 1=R_L, 2=R_E
    recovery_mult: np.ndarray       # (N, 47) float32: active recovery multiplier
    severity_mult: np.ndarray       # (N, 47) float32: active severity multiplier
    sc2_broken: np.ndarray          # (N,) bool: Kessler sealed orbital escape valve
    tier_choice: np.ndarray         # (N, 47) int8: sampled sub-tier index (0 if none)
    taiwan_silicon_destroyed: np.ndarray  # (N,) bool: T3 cross-cutting subset of BS-4.1
    bs41_kinetic_g22: np.ndarray    # (N,) bool: BS-4.1 T2 subset entering G22


class ShockEngine:
    """
    Vectorized 47-node Hawkes + non-additive modifier + 3-regime Markov shock simulator.
    Supports both Bayesian mixture mode (Dirichlet initial + dynamic transitions)
    and pure fixed-regime conditional mode (R_S, R_L, R_E).
    """

    def __init__(self, json_path: Path = DATA_PATH) -> None:
        with open(json_path, "r", encoding="utf-8") as f:
            self.raw: Dict[str, Any] = json.load(f)

        self.shock_ids: List[str] = list(self.raw["hawkes_coupling"]["shock_id_order"])
        self.id_to_idx: Dict[str, int] = {sid: i for i, sid in enumerate(self.shock_ids)}
        self.n_shocks: int = len(self.shock_ids)
        assert self.n_shocks == 47, f"Expected 47 shocks, got {self.n_shocks}"

        # Dirichlet prior alpha = (6.724, 12.352, 8.120) -> mean (0.2472, 0.4542, 0.2986)
        da = self.raw["regime_anchor"]["dirichlet_alpha"]
        self.dirichlet_alpha = np.array([da["S"], da["L"], da["E"]], dtype=np.float64)
        pp = self.raw["regime_anchor"]["pooled_prior_2026"]
        self.pooled_prior = np.array([pp["S"], pp["L"], pp["E"]], dtype=np.float64)

        # Residual inertial Markov drift matrices M_RESID (stripped of TR01-TR10 double-counting)
        # Calibrated so M_RESID + 22 dominant shock jump_M reproduces docs/02 §0.2 occupancy:
        # 2032 Perez trough (~0.35/0.38/0.27) -> 2045 (~0.33/0.37/0.30) -> 2077 U-revival (~0.26/0.33/0.41)
        self.m_resid = np.array([
            # E1 (2027-2032): installation bottleneck with baseline S->L/E engineering recovery
            [
                [0.935, 0.052, 0.013],
                [0.010, 0.938, 0.052],
                [0.002, 0.010, 0.988],
            ],
            # E2 (2033-2045): post-bottleneck diffusion & engineering accumulation
            [
                [0.942, 0.046, 0.012],
                [0.004, 0.946, 0.050],
                [0.001, 0.007, 0.992],
            ],
            # E3 (2046-2077): late-century post-CMOS/reversible acceleration & thermodynamic saturation balance (V2-06)
            [
                [0.948, 0.040, 0.012],
                [0.003, 0.965, 0.032],
                [0.001, 0.016, 0.983],
            ],
        ], dtype=np.float64)

        # Per-shock arrays
        self.oneshot = np.zeros(self.n_shocks, dtype=bool)
        self.active_start = np.zeros(self.n_shocks, dtype=np.int32)
        self.active_end = np.zeros(self.n_shocks, dtype=np.int32)
        self.epoch_rates = np.zeros((self.n_shocks, 3), dtype=np.float64)
        self.norm_mult = np.zeros((self.n_shocks, 3), dtype=np.float64)
        self.jump_mats = np.zeros((self.n_shocks, 3, 3), dtype=np.float64)
        self.is_dominant_jump = np.zeros(self.n_shocks, dtype=bool)
        self.recovery_base = np.zeros(self.n_shocks, dtype=np.float64)
        self.tier_probs: List[Optional[np.ndarray]] = [None] * self.n_shocks

        for s in self.raw["shocks"]:
            i = self.id_to_idx[s["id"]]
            self.oneshot[i] = bool(s["oneshot"])
            self.active_start[i], self.active_end[i] = int(s["active_window"][0]), int(s["active_window"][1])
            hm = s["hazard_model"]
            self.epoch_rates[i] = np.array(hm["epoch_base_annual_E1_E2_E3"], dtype=np.float64)
            self.norm_mult[i] = np.array(hm["regime_multipliers_norm_SLE"], dtype=np.float64)
            jm = np.array(s["regime_transition"]["jump_matrix_from_SLE_to_SLE"], dtype=np.float64)
            jm = jm / jm.sum(axis=1, keepdims=True)
            self.jump_mats[i] = jm
            self.is_dominant_jump[i] = s["id"] in DOMINANT_REGIME_SHOCKS
            self.recovery_base[i] = float(s.get("recovery_yr_base", 0.0))
            tiers = s.get("severity_tiers", [])
            if tiers and s["id"] != "BS-4.1":
                probs = np.array([t["cond_share"] for t in tiers], dtype=np.float64)
                self.tier_probs[i] = probs / probs.sum()

        # Hawkes matrices: A[target i, source j]
        hc = self.raw["hawkes_coupling"]
        self.A = np.array(hc["excitation_matrix_A"], dtype=np.float64)
        self.tau = np.array(hc["decay_tau_matrix_yr"], dtype=np.float64)
        self.lag = np.array(hc["lag_matrix_yr"], dtype=np.float64)

        with np.errstate(divide="ignore", invalid="ignore"):
            self.decay_factor = np.where(self.A > 0, np.exp(-1.0 / np.maximum(self.tau, 1e-6)), 0.0)
            self.alpha_step = np.where(self.A > 0, self.A * (1.0 - self.decay_factor), 0.0)

        self.lag_steps = np.where(self.A > 0, np.maximum(1, np.rint(self.lag).astype(np.int32)), 0)
        self.max_lag = int(self.lag_steps.max()) if self.lag_steps.max() > 0 else 1

        reg_scale = hc["regime_excitation_scale"]
        self.regime_exc_scale = np.array([reg_scale["S"], reg_scale["L"], reg_scale["E"]], dtype=np.float64)

        # Precompute BLAS projection matrices for lag d = 1..max_lag
        # Group edges by unique tau so decay is exact
        unique_taus = np.unique(self.tau[self.A > 0])
        self.n_tg = len(unique_taus)
        self.tg_decays = np.array([np.exp(-1.0 / tv) for tv in unique_taus], dtype=np.float32)

        # B_lag[d] has shape (47, 47 * n_tg) float32: fired (N, 47) @ B_lag[d] -> (N, 47 * n_tg)
        self.B_lag: Dict[int, np.ndarray] = {}
        for d in range(1, self.max_lag + 1):
            mat = np.zeros((self.n_shocks, self.n_shocks, self.n_tg), dtype=np.float32)
            rows, cols = np.where((self.A > 0) & (self.lag_steps == d))
            if len(rows) > 0:
                for r, c in zip(rows, cols):
                    tv = self.tau[r, c]
                    tg = int(np.argmin(np.abs(unique_taus - tv)))
                    mat[c, r, tg] += float(self.alpha_step[r, c])
                self.B_lag[d] = mat.reshape(self.n_shocks, self.n_shocks * self.n_tg)

        # Precompute hazard_multiplier edges from inhibition_and_phase_modifiers
        self.hazard_mods: List[Tuple[int, int, float]] = []
        for mod in hc["inhibition_and_phase_modifiers"]:
            if mod["kind"] == "hazard_multiplier":
                src = self.id_to_idx[mod["source"]]
                tgt = self.id_to_idx[mod["target"]]
                self.hazard_mods.append((src, tgt, float(mod["value"])))

        self.down_w = np.array([DOWNSIDE_WEIGHTS.get(sid, 0.0) for sid in self.shock_ids], dtype=np.float64)
        self.up_w = np.array([UPSIDE_WEIGHTS.get(sid, 0.0) for sid in self.shock_ids], dtype=np.float64)

        self.idx_gr11a = self.id_to_idx["GR-1.1a"]
        self.idx_gr11b = self.id_to_idx["GR-1.1b"]
        self.idx_gr12 = self.id_to_idx["GR-1.2"]
        self.idx_gr13 = self.id_to_idx["GR-1.3"]
        self.idx_gr14 = self.id_to_idx["GR-1.4"]
        self.idx_bs11 = self.id_to_idx["BS-1.1"]
        self.idx_bs12a = self.id_to_idx["BS-1.2a"]
        self.idx_bs12b = self.id_to_idx["BS-1.2b"]
        self.idx_bs13a = self.id_to_idx["BS-1.3a"]
        self.idx_bs13b = self.id_to_idx["BS-1.3b"]
        self.idx_bs14 = self.id_to_idx["BS-1.4"]
        self.idx_gr21 = self.id_to_idx["GR-2.1"]
        self.idx_gr22 = self.id_to_idx["GR-2.2"]
        self.idx_gr23 = self.id_to_idx["GR-2.3"]
        self.idx_bs21 = self.id_to_idx["BS-2.1"]
        self.idx_bs22a = self.id_to_idx["BS-2.2a"]
        self.idx_bs22b = self.id_to_idx["BS-2.2b"]
        self.idx_bs23 = self.id_to_idx["BS-2.3"]
        self.idx_bs24a = self.id_to_idx["BS-2.4a"]
        self.idx_bs24b = self.id_to_idx["BS-2.4b"]
        self.idx_gr31 = self.id_to_idx["GR-3.1"]
        self.idx_gr32 = self.id_to_idx["GR-3.2"]
        self.idx_gr33 = self.id_to_idx["GR-3.3"]
        self.idx_bs31a = self.id_to_idx["BS-3.1a"]
        self.idx_bs31b = self.id_to_idx["BS-3.1b"]
        self.idx_bs32 = self.id_to_idx["BS-3.2"]
        self.idx_bs33 = self.id_to_idx["BS-3.3"]
        self.idx_gr41 = self.id_to_idx["GR-4.1"]
        self.idx_gr42 = self.id_to_idx["GR-4.2"]
        self.idx_gr43 = self.id_to_idx["GR-4.3"]
        self.idx_bs41 = self.id_to_idx["BS-4.1"]
        self.idx_bs42 = self.id_to_idx["BS-4.2"]
        self.idx_bs43 = self.id_to_idx["BS-4.3"]
        self.idx_gr51 = self.id_to_idx["GR-5.1"]
        self.idx_gr52 = self.id_to_idx["GR-5.2"]
        self.idx_gr53 = self.id_to_idx["GR-5.3"]
        self.idx_bs51 = self.id_to_idx["BS-5.1"]
        self.idx_bs52a = self.id_to_idx["BS-5.2a"]
        self.idx_bs52b = self.id_to_idx["BS-5.2b"]
        self.idx_ev01 = self.id_to_idx["EV-01"]
        self.idx_ev02 = self.id_to_idx["EV-02"]
        self.idx_ev03 = self.id_to_idx["EV-03"]
        self.idx_ev04 = self.id_to_idx["EV-04"]
        self.idx_ev05 = self.id_to_idx["EV-05"]
        self.idx_ev06 = self.id_to_idx["EV-06"]
        self.idx_ev07 = self.id_to_idx["EV-07"]
        self.idx_ev08 = self.id_to_idx["EV-08"]
        # V2-02: Existential tail nodes subject to bounded proportional Hawkes excitation
        self.existential_tail_idxs: Tuple[int, ...] = (
            self.idx_ev03,
            self.idx_ev04,
            self.idx_bs31b,
            self.idx_bs51,
        )
        self.kappa_tail: float = 2.5

    def init_state(
        self,
        n_traj: int,
        rng: np.random.Generator,
        regime_mode: str = "mixture",
    ) -> Dict[str, Any]:
        """Initialize vectorized shock state for N trajectories at t=2026."""
        if regime_mode == "mixture":
            w_draw = rng.dirichlet(self.dirichlet_alpha, size=n_traj)
            u = rng.random(n_traj)
            regime = np.where(u < w_draw[:, 0], 0, np.where(u < w_draw[:, 0] + w_draw[:, 1], 1, 2)).astype(np.int8)
        elif regime_mode == "pure_S":
            regime = np.zeros(n_traj, dtype=np.int8)
        elif regime_mode == "pure_L":
            regime = np.ones(n_traj, dtype=np.int8)
        elif regime_mode == "pure_E":
            regime = np.full(n_traj, 2, dtype=np.int8)
        else:
            raise ValueError(f"Unknown regime_mode: {regime_mode}")

        taiwan_pulse_mult = rng.uniform(1.6, 2.2, size=n_traj)
        taiwan_late_mult = rng.uniform(0.35, 0.55, size=n_traj)
        bs41_to_bs22a_prob = rng.uniform(0.70, 0.90, size=n_traj)
        eta_asat = rng.uniform(0.15, 0.35, size=n_traj)
        scbf_adoption = rng.uniform(0.0, 0.55, size=n_traj)

        hawkes_mem = np.zeros((n_traj, self.n_shocks, self.n_tg), dtype=np.float32)
        lag_queue = np.zeros((self.max_lag + 1, n_traj, self.n_shocks * self.n_tg), dtype=np.float32)

        return {
            "n_traj": n_traj,
            "regime_mode": regime_mode,
            "regime": regime,
            "ever_fired": np.zeros((n_traj, self.n_shocks), dtype=bool),
            "first_year": np.full((n_traj, self.n_shocks), -1, dtype=np.int16),
            "event_counts": np.zeros((n_traj, self.n_shocks), dtype=np.int16),
            "hawkes_mem": hawkes_mem,
            "lag_queue": lag_queue,
            "q_ptr": 0,
            "sc2_broken": np.zeros(n_traj, dtype=bool),
            "taiwan_silicon_destroyed": np.zeros(n_traj, dtype=bool),
            "bs41_year": np.full(n_traj, -1, dtype=np.int16),
            "taiwan_pulse_mult": taiwan_pulse_mult,
            "taiwan_late_mult": taiwan_late_mult,
            "bs41_to_bs22a_prob": bs41_to_bs22a_prob,
            "eta_asat": eta_asat,
            "scbf_adoption": scbf_adoption,
            "bs41_kinetic_ever": np.zeros(n_traj, dtype=bool),
            # V2-02: Persistent sub-tier trackers for EV-04 (G25 vs G26) & BS-5.1 (5.1a/b/c)
            "ever_ev04_g25": np.zeros(n_traj, dtype=bool),
            "ever_ev04_g26": np.zeros(n_traj, dtype=bool),
            "ever_bs51a": np.zeros(n_traj, dtype=bool),
            "ever_bs51b": np.zeros(n_traj, dtype=bool),
            "ever_bs51c": np.zeros(n_traj, dtype=bool),
            # rt2 Blindspot B5: high-seas & darknet irreducible leakage floor
            "scbf_leak_floor": np.full(n_traj, 0.035, dtype=np.float64),
        }

    def _epoch_idx(self, year: int) -> int:
        if year <= 2032:
            return 0
        elif year <= 2045:
            return 1
        return 2

    def _time_profile_vector(
        self,
        year: int,
        state: Dict[str, Any],
        feedback: Dict[str, np.ndarray],
    ) -> np.ndarray:
        N = state["n_traj"]
        ever = state["ever_fired"]
        prof = np.ones((N, self.n_shocks), dtype=np.float64)

        if 2027 <= year <= 2032:
            w = np.exp(-0.5 * ((year - 2028.98) / 1.15) ** 2)
            prof[:, self.idx_gr11a] = 0.40 + 1.35 * w

        if 2028 <= year <= 2042:
            w = np.exp(-0.5 * ((year - 2031.2) / 2.0) ** 2)
            prof[:, self.idx_gr11b] = 0.45 + 1.50 * w

        if 2027 <= year <= 2034:
            w = np.exp(-0.5 * ((year - 2028.8) / 1.6) ** 2)
            prof[:, self.idx_gr12] = 0.50 + 1.10 * w

        # GR-1.3: shifted -20 yr by BS-1.2a fusion (SR-10 / CC-5)
        bs12a_on = ever[:, self.idx_bs12a]
        t_eff = np.where(bs12a_on, year + 20.0, float(year))
        prof[:, self.idx_gr13] = 0.45 + 1.35 / (1.0 + np.exp(-(t_eff - 2044.0) / 5.0))

        # BS-1.3a: 11-yr solar cycle peaking 2036, 2047, 2058, 2069
        prof[:, self.idx_bs13a] = 1.0 + 0.55 * np.cos(2.0 * np.pi * (year - 2036.0) / 11.0)

        # BS-1.3b: Logistic LEO density + orbital compute cross-section (C1: LEO caps near ~45 GW before GEO/lunar jump)
        phi_orb = np.clip(feedback["theta_orb_pct"] / 100.0, 0.0, 0.90)
        dc_gw = feedback["dc_power_twh"] / 8.76
        p_leo_gw = np.minimum(phi_orb * dc_gw, 45.0)
        leo_cs = np.minimum(3.8, 1.0 + 0.012 * np.power(np.maximum(p_leo_gw, 0.0), 1.3))
        prof[:, self.idx_bs13b] = (0.35 + 1.35 / (1.0 + np.exp(-(year - 2044.0) / 6.0))) * leo_cs

        # BS-1.4: Sub-Landauer adiabatic/reversible ramp post-2035
        if year >= 2035:
            prof[:, self.idx_bs14] = 0.40 + 1.35 / (1.0 + np.exp(-(year - 2051.0) / 6.0))

        # BS-3.3: C1-CP6 Physical Energy Gate (zero before 2038 unless BS-1.1 active!)
        if year < 2038:
            prof[:, self.idx_bs33] = np.where(ever[:, self.idx_bs11], 1.0, 0.0)

        # BS-4.1: C4-02 Two-Factor Fiscal-Taiwan Pulse
        phi_tw = max(0.24, 0.90 * np.exp(-0.028 * max(0, year - 2026)))
        d_b = feedback["d_B_pct"] / 100.0
        psi = feedback["psi_index"]
        fisc_stress = np.clip((d_b - 1.10) / 0.75, 0.0, 1.5)
        psi_stress = np.clip(psi - 1.0, 0.0, 2.5)
        if 2031 <= year <= 2036:
            tw_mult = state["taiwan_pulse_mult"] * (0.85 + 0.30 * fisc_stress + 0.12 * psi_stress) * (phi_tw / 0.78)
        elif year <= 2030:
            tw_mult = 0.95 * (phi_tw / 0.85)
        elif year <= 2037:
            tw_mult = 0.90 * (phi_tw / 0.75)
        else:
            tw_mult = state["taiwan_late_mult"] * (phi_tw / 0.42) * (1.0 + 0.15 * psi_stress)
        prof[:, self.idx_bs41] = np.clip(tw_mult, 0.25, 2.6)

        # GR-2.1: Fiscal spiral driven by Riccati d_B level
        prof[:, self.idx_gr21] = np.clip(0.80 + 0.55 * np.maximum(d_b - 1.0, 0.0), 0.75, 2.8)

        # GR-2.3: PSI^0.65 stress feedback
        prof[:, self.idx_gr23] = np.clip(np.power(np.maximum(psi, 0.65), 0.65), 0.75, 2.5)

        # BS-2.1: C5-T2 Endogenous A2A monoculture rho(N_eff) vs rho*(a2a_share)
        a2a = feedback["a2a_tx_share_pct"] / 100.0
        n_eff = np.clip(feedback["n_eff_silicon"], 1.0, 3.0)
        rho_endog = 0.18 + (0.82 - 0.18) / n_eff
        kappa = 1.65 * np.clip(a2a / 0.35, 0.15, 1.45)
        rho_crit = 1.0 - (kappa ** 2) / (2.0 * np.pi)
        excess = np.maximum(0.0, rho_endog - rho_crit)
        a2a_gate = np.where(a2a >= 0.12, 1.0, 0.22)
        prof[:, self.idx_bs21] = a2a_gate * (0.75 + 4.5 * excess + 2.1 * ever[:, self.idx_bs22a].astype(np.float64))

        # GR-4.2: C5 social data collapse (GR-5.1 & GR-5.2) +35% strategic miscalculation
        both_soc = ever[:, self.idx_gr51] & ever[:, self.idx_gr52]
        prof[:, self.idx_gr42] = np.where(both_soc, 1.35, 1.0)

        # GR-5.3: C5 HC-C5.6 pre-2035 BS-4.1 delays skill cliff +4.5 yr
        if year >= 2040:
            early_tw = (state["bs41_year"] > 0) & (state["bs41_year"] < 2035)
            delay_mult = np.where(early_tw & (year < 2050), 0.40, 1.0)
            prof[:, self.idx_gr53] = delay_mult * np.clip(1.45 - 0.50 * feedback["k_audit_norm"], 0.65, 1.8)

        # BS-5.2b: C4-01 Proxy Sabotage Laundering under CCD stress
        ccd_on = ever[:, self.idx_bs43] | ever[:, self.idx_bs52a]
        prof[:, self.idx_bs52b] = np.where(ccd_on, 1.45, 0.85)

        # EV-08: Gated by consensus cost TC* > 2.60
        tc_star = feedback["tc_star"]
        prof[:, self.idx_ev08] = np.where(tc_star >= 2.60, 1.30, 0.35)

        # BS-3.1a/b: C5 SCBF firewall mitigation for high-adoption trajectories
        scbf_hi = state["scbf_adoption"] >= 0.40
        prof[:, self.idx_bs31a] *= np.where(scbf_hi, 0.65, 1.0)
        prof[:, self.idx_bs31b] *= np.where(scbf_hi, 0.50, 1.0)

        return prof

    def step(
        self,
        year: int,
        state: Dict[str, Any],
        feedback: Dict[str, np.ndarray],
        rng: np.random.Generator,
    ) -> ShockStepOutput:
        N = state["n_traj"]
        ep = self._epoch_idx(year)
        reg = state["regime"]
        ever = state["ever_fired"]
        q_ptr = state["q_ptr"]

        # 1. Decay Hawkes memory & absorb scheduled impulses
        hawkes_mem = state["hawkes_mem"]
        hawkes_mem *= self.tg_decays[None, None, :]
        hawkes_mem += state["lag_queue"][q_ptr].reshape(N, self.n_shocks, self.n_tg)
        state["lag_queue"][q_ptr].fill(0.0)

        exc_total = hawkes_mem.sum(axis=2, dtype=np.float64)
        exc_total *= self.regime_exc_scale[reg][:, None]

        # 2. Baseline hazards * regime multiplier * time profile
        base_ep = self.epoch_rates[:, ep]
        mult = self.norm_mult[:, reg].T
        t_prof = self._time_profile_vector(year, state, feedback)
        lam = base_ep[None, :] * mult * t_prof

        in_win = (year >= self.active_start) & (year <= self.active_end)
        win_mask = np.broadcast_to(in_win[None, :], (N, self.n_shocks)).copy()
        if year < 2033:
            win_mask[:, self.idx_gr13] = ever[:, self.idx_bs12a]

        # 3. Non-additive hazard_multiplier modifiers
        for src, tgt, val in self.hazard_mods:
            active_src = ever[:, src]
            if np.any(active_src):
                lam[active_src, tgt] *= val

        # C4-07: Wartime ASAT catalysis on BS-1.3b Kessler (active during ongoing war / 3-yr post-conflict window)
        phi_orb = np.clip(feedback["theta_orb_pct"] / 100.0, 0.0, 0.90)
        if "war_window_left" not in state:
            state["war_window_left"] = np.zeros(N, dtype=np.int16)
        war_active = (state["war_window_left"] > 0) | ever[:, self.idx_ev03]
        if np.any(war_active):
            lam[:, self.idx_bs13b] += np.where(war_active, state["eta_asat"] * 0.012 * np.minimum(1.0, phi_orb / 0.02), 0.0)

        # V2-02: Purely proportional bounded Hawkes excitation on existential tail nodes
        # Prevents additive A_ij overshoot (30x-500x) on ultra-low-base nodes.
        for tidx in self.existential_tail_idxs:
            exc_total[:, tidx] = np.minimum(exc_total[:, tidx], self.kappa_tail * lam[:, tidx])

        lam_total = np.where(win_mask, np.maximum(0.0, lam + exc_total), 0.0)
        lam_total[ever & self.oneshot[None, :]] = 0.0

        # 4. Sample occurrence
        p_fire = 1.0 - np.exp(-np.clip(lam_total, 0.0, 5.0))
        fired = rng.random((N, self.n_shocks)) < p_fire

        state["war_window_left"] = np.maximum(0, state["war_window_left"] - 1)
        new_war = fired[:, self.idx_bs41] | fired[:, self.idx_ev02] | fired[:, self.idx_ev03]
        if np.any(new_war):
            state["war_window_left"] = np.where(new_war, 4, state["war_window_left"])

        # 5. Immediate intra-year causal cascades & mutual exclusion
        tw_now = fired[:, self.idx_bs41]
        if np.any(tw_now):
            can_nat = tw_now & (~ever[:, self.idx_bs22a]) & (~fired[:, self.idx_bs22a])
            fired[can_nat & (rng.random(N) < state["bs41_to_bs22a_prob"]), self.idx_bs22a] = True

        heg_active = fired[:, self.idx_ev03] | ever[:, self.idx_ev03]
        fired[heg_active, self.idx_ev02] = False

        # 6. Cumulative updates
        new_first = fired & (~ever)
        ever |= fired
        state["first_year"] = np.where(new_first, year, state["first_year"])
        state["event_counts"] += fired.astype(np.int16)

        if np.any(tw_now):
            state["bs41_year"] = np.where(tw_now & (state["bs41_year"] < 0), year, state["bs41_year"])

        tier_choice = np.zeros((N, self.n_shocks), dtype=np.int8)
        for j in range(self.n_shocks):
            if self.tier_probs[j] is not None and np.any(fired[:, j]):
                idx_f = np.where(fired[:, j])[0]
                if j == self.idx_bs51:
                    k_low = feedback["k_audit_norm"][idx_f] < 0.25
                    u_t = rng.random(len(idx_f))
                    c0 = np.where(k_low, 0.30, 0.55)
                    c1 = c0 + np.where(k_low, 0.54, 0.35)
                    tier_choice[idx_f, j] = np.where(u_t < c0, 0, np.where(u_t < c1, 1, 2)).astype(np.int8)
                else:
                    u_t = rng.random(len(idx_f))
                    cdf = np.cumsum(self.tier_probs[j])
                    tier_choice[idx_f, j] = np.searchsorted(cdf, u_t).astype(np.int8)

        # V2-02: Persist EV-04 (G25 vs G26) and BS-5.1 (5.1a/b/c) sub-tiers across trajectory
        if np.any(fired[:, self.idx_ev04]):
            state["ever_ev04_g25"] |= fired[:, self.idx_ev04] & (tier_choice[:, self.idx_ev04] == 0)
            state["ever_ev04_g26"] |= fired[:, self.idx_ev04] & (tier_choice[:, self.idx_ev04] == 1)
        if np.any(fired[:, self.idx_bs51]):
            state["ever_bs51a"] |= fired[:, self.idx_bs51] & (tier_choice[:, self.idx_bs51] == 0)
            state["ever_bs51b"] |= fired[:, self.idx_bs51] & (tier_choice[:, self.idx_bs51] == 1)
            state["ever_bs51c"] |= fired[:, self.idx_bs51] & (tier_choice[:, self.idx_bs51] == 2)

        bs41_kinetic_g22 = np.zeros(N, dtype=bool)
        taiwan_silicon_destroyed = np.zeros(N, dtype=bool)
        if np.any(tw_now):
            idx_tw = np.where(tw_now)[0]
            p_g22 = [0.50, 0.45, 0.40][ep]
            t2 = rng.random(len(idx_tw)) < 0.60
            tier_choice[idx_tw, self.idx_bs41] = np.where(t2, 1, 0).astype(np.int8)
            bs41_kinetic_g22[idx_tw] = rng.random(len(idx_tw)) < p_g22
            state["bs41_kinetic_ever"][idx_tw] |= bs41_kinetic_g22[idx_tw]
            t3 = rng.random(len(idx_tw)) < 0.38
            taiwan_silicon_destroyed[idx_tw] = t3
            state["taiwan_silicon_destroyed"][idx_tw] |= t3

        if np.any(fired[:, self.idx_bs13b]):
            state["sc2_broken"] |= fired[:, self.idx_bs13b]

        # 7. Fast BLAS Hawkes impulse propagation into future lag slots
        fired_f32 = fired.astype(np.float32)
        q_mod = self.max_lag + 1
        for d, B_d in self.B_lag.items():
            slot = (q_ptr + d) % q_mod
            state["lag_queue"][slot] += fired_f32 @ B_d

        state["q_ptr"] = (q_ptr + 1) % q_mod

        # 8. Recovery & Severity multipliers
        rec_mult = np.ones((N, self.n_shocks), dtype=np.float32)
        sev_mult = np.ones((N, self.n_shocks), dtype=np.float32)

        lpt_stretch = ever[:, self.idx_bs13a] & ever[:, self.idx_gr11b]
        rec_mult[lpt_stretch, self.idx_gr11b] *= 4.0

        k_aud = np.maximum(feedback["k_audit_norm"], 0.05)
        cliff = ever[:, self.idx_gr53] | (k_aud < 0.25)
        if np.any(cliff):
            amp = np.where(cliff, np.clip(1.0 + 3.2 * np.maximum(0.0, 0.25 / k_aud - 1.0) ** 2, 2.5, 10.0), 1.0)
            rec_mult[:, self.idx_bs13a] *= amp
            rec_mult[:, self.idx_bs13b] *= amp
            rec_mult[:, self.idx_ev05] *= amp
            rec_mult[:, self.idx_bs21] *= np.clip(amp * 0.5, 1.0, 5.0)
            sev_mult[cliff, self.idx_bs51] *= 1.80

        u_dec = np.clip(feedback["urban_decoupling_pct"] / 100.0, 0.0, 1.0)
        sev_mult[:, self.idx_bs31a] *= (1.0 + 0.6 * u_dec).astype(np.float32)

        # 9. Dynamic Markov Regime Switching (only in mixture mode)
        if state["regime_mode"] == "mixture":
            m_res = self.m_resid[ep]
            probs_res = m_res[reg]
            u_r = rng.random(N)
            new_reg = np.where(
                u_r < probs_res[:, 0], 0, np.where(u_r < probs_res[:, 0] + probs_res[:, 1], 1, 2)
            ).astype(np.int8)

            dom_fired = fired & self.is_dominant_jump[None, :]
            if np.any(dom_fired):
                for j in np.where(self.is_dominant_jump)[0]:
                    mask = dom_fired[:, j]
                    if np.any(mask):
                        jm = self.jump_mats[j]
                        p_j = jm[new_reg[mask]]
                        u_j = rng.random(len(p_j))
                        new_reg[mask] = np.where(
                            u_j < p_j[:, 0], 0, np.where(u_j < p_j[:, 0] + p_j[:, 1], 1, 2)
                        ).astype(np.int8)

            state["regime"] = new_reg

        return ShockStepOutput(
            fired=fired,
            ever_fired=ever.copy(),
            regime=state["regime"].copy(),
            recovery_mult=rec_mult,
            severity_mult=sev_mult,
            sc2_broken=state["sc2_broken"].copy(),
            tier_choice=tier_choice,
            taiwan_silicon_destroyed=taiwan_silicon_destroyed,
            bs41_kinetic_g22=bs41_kinetic_g22,
        )

    def compute_scores(self, state: Dict[str, Any]) -> Dict[str, np.ndarray]:
        ever_f = state["ever_fired"].astype(np.float64)
        counts = state["event_counts"].astype(np.float64)
        eff_events = 0.75 * ever_f + 0.25 * np.minimum(counts, 3.0)

        # V2-02: Score EV-04, BS-5.1, EV-03, and BS-3.1b by true Phase IVb vs IVa severity
        down_w_adj = self.down_w.copy()
        has_tiers = "ever_ev04_g26" in state and "ever_bs51c" in state
        if has_tiers:
            down_w_adj[self.idx_ev03] = 26.0
            down_w_adj[self.idx_bs31b] = 30.0
            down_w_adj[self.idx_ev04] = 0.0
            down_w_adj[self.idx_bs51] = 0.0

        down = eff_events @ down_w_adj
        if has_tiers:
            down += 6.5 * state["ever_ev04_g25"] + 30.0 * state["ever_ev04_g26"]
            down += 3.0 * state["ever_bs51a"] + 8.5 * state["ever_bs51b"] + 30.0 * state["ever_bs51c"]

        down += 4.5 * (state["ever_fired"][:, self.idx_bs13a] & state["ever_fired"][:, self.idx_gr53])
        down += 3.0 * (state["ever_fired"][:, self.idx_bs13b] & state["ever_fired"][:, self.idx_gr13])
        down += 2.5 * (
            state["ever_fired"][:, self.idx_bs41]
            & state["ever_fired"][:, self.idx_gr21]
            & state["ever_fired"][:, self.idx_bs22a]
        )
        if has_tiers:
            down += 3.0 * ((state["ever_bs51b"] | state["ever_bs51c"]) & state["ever_fired"][:, self.idx_gr53])
        else:
            down += 3.0 * (state["ever_fired"][:, self.idx_bs51] & state["ever_fired"][:, self.idx_gr53])

        up = ever_f @ self.up_w
        net = up - down

        catastrophic_x_legacy = (
            state["ever_fired"][:, self.idx_ev03]
            | state["ever_fired"][:, self.idx_ev04]
            | state["ever_fired"][:, self.idx_bs31b]
            | state["ever_fired"][:, self.idx_bs51]
        )
        if has_tiers:
            terminal_ruin_ivb = (
                state["ever_fired"][:, self.idx_ev03]
                | state["ever_ev04_g26"]
                | state["ever_fired"][:, self.idx_bs31b]
                | state["ever_bs51c"]
            )
            strict_extinction_ivb = (
                state["ever_ev04_g26"]
                | state["ever_fired"][:, self.idx_bs31b]
                | state["ever_bs51c"]
            )
            turbulent_acute_iva = (
                state["ever_ev04_g25"]
                | state["ever_bs51a"]
                | state["ever_bs51b"]
                | state["ever_fired"][:, self.idx_bs41]
                | state["ever_fired"][:, self.idx_gr21]
            )
        else:
            terminal_ruin_ivb = catastrophic_x_legacy
            strict_extinction_ivb = catastrophic_x_legacy
            turbulent_acute_iva = state["ever_fired"][:, self.idx_bs41] | state["ever_fired"][:, self.idx_gr21]

        return {
            "down_score": down,
            "up_score": up,
            "net_score": net,
            "catastrophic_x": terminal_ruin_ivb,
            "terminal_ruin_ivb": terminal_ruin_ivb,
            "strict_extinction_ivb": strict_extinction_ivb,
            "turbulent_acute_iva": turbulent_acute_iva,
            "catastrophic_x_v1_legacy": catastrophic_x_legacy,
        }
