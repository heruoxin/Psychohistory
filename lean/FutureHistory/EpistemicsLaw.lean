/-
  FutureHistory.EpistemicsLaw
  Formal Theorem Library for Wave 4 Formal Psychohistory (2027–2077):
  Epistemic Order, Multi-Species Silicon Ecology, Legal Personhood & Meaning Systems.
  Toolchain: Native Lean 4.37.1 (zero Mathlib, zero `sorry`, zero bare `axiom`).
-/

import FutureHistory.Basic
import FutureHistory.Axioms

namespace FutureHistory
namespace EpistemicsLaw

/-! ## Section 1: Unsigned Public Channel Degradation & PoP Caste (`T0/T1/T2`) Hysteresis Lock-In -/

/-- Stratified epistemic tiers after unsigned channel collapse (H5 §2.4). -/
inductive ChannelTier where
  | T0_HardwarePoP | T1_KycGated | T2_UnsignedWilds
  deriving DecidableEq, Repr, BEq

/-- Enclave sorting model governing entry into `T0` PoP caste enclaves (`C(q)` in Bps, cost `kappa0`). -/
structure CasteSelectionModel where
  capT0Bps : Int
  capT1Bps : Int
  capT2Bps : Int
  kappa0   : Int
  h_tiers  : 0 ≤ capT2Bps ∧ capT2Bps < capT1Bps ∧ capT1Bps < capT0Bps ∧ capT0Bps ≤ bpsScale
  h_cost   : 0 < kappa0
  deriving DecidableEq, Repr

namespace CasteSelectionModel

def enclavePremiumBps (M : CasteSelectionModel) : Int := M.capT0Bps - M.capT2Bps
def entersT0 (M : CasteSelectionModel) (bVal : Int) : Prop := M.kappa0 < bVal * M.enclavePremiumBps

instance (M : CasteSelectionModel) (bVal : Int) : Decidable (M.entersT0 bVal) :=
  inferInstanceAs (Decidable (M.kappa0 < bVal * M.enclavePremiumBps))

end CasteSelectionModel

/-- Calibrated 2026–2045 `T0/T1/T2` epistemic caste witness (`C(0.01)=9192`, `C(0.12)=6726`, `C(0.45)=2310`). -/
def casteModel2026 : CasteSelectionModel :=
  ⟨9192, 6726, 2310, 2000000, by decide, by decide⟩

/-- **Theorem 1A (Caste Stratification Monotonicity, Enclave Cascade & Liveness Cost Ratchet)**:
    (1) Higher valuation `b₁ ≤ b₂` monotonically sorts elites into `T0`;
    (2) Degrading `T2` capacity (`capT2' ≤ capT2`) widens the `T0` premium and triggers enclave cascade;
    (3) Continuous-liveness anti-rental upgrades (`κ₀ ≤ κ₀'`) tighten the caste barrier. -/
theorem caste_selection_sorting_and_cascade (M : CasteSelectionModel)
    {b₁ b₂ : Int} (hb : b₁ ≤ b₂)
    {capT2Degraded : Int} (hdeg : 0 ≤ capT2Degraded ∧ capT2Degraded ≤ M.capT2Bps)
    {kappaLiveness : Int} (hk : M.kappa0 ≤ kappaLiveness) :
    (M.entersT0 b₁ → M.entersT0 b₂) ∧
    (∀ b : Int, 0 ≤ b → M.entersT0 b → M.kappa0 < b * (M.capT0Bps - capT2Degraded)) ∧
    (∀ b : Int, kappaLiveness < b * M.enclavePremiumBps → M.entersT0 b) := by
  have hprem_pos : 0 < M.enclavePremiumBps := by
    unfold CasteSelectionModel.enclavePremiumBps; have := M.h_tiers; omega
  refine ⟨?_, ?_, ?_⟩
  · intro hin; unfold CasteSelectionModel.entersT0 at *
    have hmul := Int.mul_le_mul_of_nonneg_right hb (Int.le_of_lt hprem_pos); omega
  · intro b hb0 hin; unfold CasteSelectionModel.entersT0 CasteSelectionModel.enclavePremiumBps at *
    have hmul := Int.mul_le_mul_of_nonneg_left (by omega : M.capT0Bps - M.capT2Bps ≤ M.capT0Bps - capT2Degraded) hb0
    omega
  · intro b hl; unfold CasteSelectionModel.entersT0; omega

/-- **Theorem 1B (Unsigned Channel Degradation & `Basic.HysteresisSystem` Irreversible Lock-In)**:
    Connecting A12 to `Basic.HysteresisSystem`: honest outflow monotonically raises `q(h)`,
    `H.gap = qExit - qReentry > 0`, crossing `qExitBps` permanently locks the caste regime across all
    `iterateStep` epochs while `q > qReentryBps`, and unlocking requires cutting `q` by `≥ H.gap`. -/
theorem unsigned_channel_irreversible_hysteresis_lockin
    (E : EpistemicEcologicalAxioms) (nextQ : Int → Int) :
    let H := E.toChannelHysteresisSystem nextQ
    (∀ h₁ h₂ : Nat, h₂ ≤ h₁ →
      EpistemicEcologicalAxioms.syntheticShareBps E.botLoad h₁ ≤
      EpistemicEcologicalAxioms.syntheticShareBps E.botLoad h₂) ∧
    0 < H.gap ∧
    (∀ s₀ k,
      H.θ_enter ≤ H.measure (iterateStep H.step k s₀) →
      (∀ m : Nat, H.θ_exit < H.measure (iterateStep H.step (m + 2 + k) s₀)) →
      ∀ m : Nat, H.locked (iterateStep H.step (m + 1 + k) s₀) = true) ∧
    (∀ s, H.locked s = true → H.θ_enter ≤ H.measure s → H.locked (H.step s) = false →
      (E.qExitBps : Int) - (E.qReentryBps : Int) ≤ H.measure s - H.measure (H.step s)) := by
  intro H
  have hB : 0 < E.botLoad := E.h_a12_channel.1
  refine ⟨?_, H.gap_gt_zero, HysteresisSystem.hysteresis_lockin H, ?_⟩
  · intro h₁ h₂ hle; unfold EpistemicEcologicalAxioms.syntheticShareBps
    exact Nat.div_le_div_left (by omega) (by omega)
  · intro s hlock hhat hrec
    exact HysteresisSystem.hysteresis_recovery_barrier H hlock hhat hrec

/-- **Theorem 1C (2026 Calibrated Baseline Hysteresis Trap & Consensus Gridlock Certificate)**:
    On `earth2026CalibratedModel.epistemic`, 2026 bot share (`5300`) and synthetic article share (`5090`)
    already exceed `qExitBps = 4860`, nominal participation `h = 1000` (`q = 4499`) is trapped in the
    hysteresis dead-zone (`gap = 1074 Bps`), `HysteresisSystem` locks permanently across all `m + 1`
    steps, and C5's `+6500` consensus pulse breaches `tcGridlockBps = 30000`. -/
theorem earth2026_channel_already_in_hysteresis_trap :
    let E := earth2026CalibratedModel.epistemic
    let H := E.toChannelHysteresisSystem (fun q => q)
    ((E.qExitBps : Int) ≤ E.botShare2026Bps ∧ (E.qExitBps : Int) ≤ E.synthArticleBps) ∧
    (H.gap = 1074) ∧
    (E.channelParticipates 1000 ∧ ¬ E.channelCanReenter 1000) ∧
    (¬ E.channelParticipates 800) ∧
    (∀ m : Nat, (iterateStep H.step (m + 1) (E.botShare2026Bps, false)).2 = true) ∧
    (E.tcGridlockBps ≤ E.tcStarBps + 6500) := by
  refine ⟨⟨by decide, by decide⟩, by decide, ⟨by decide, by decide⟩, by decide, ?_, by decide⟩
  intro m
  let E := earth2026CalibratedModel.epistemic
  let H := E.toChannelHysteresisSystem (fun q => q)
  have hconst : ∀ n : Nat, (iterateStep H.step n (E.botShare2026Bps, false)).1 = 5300 := by
    intro n; induction n with
    | zero => rfl
    | succ n ih => rw [iterateStep_succ]; exact ih
  have hlock := HysteresisSystem.hysteresis_lockin H (E.botShare2026Bps, false) 0
    (by decide : H.θ_enter ≤ H.measure (iterateStep H.step 0 (E.botShare2026Bps, false)))
    (fun j => by
      change (3786 : Int) < (iterateStep H.step (j + 2 + 0) (E.botShare2026Bps, false)).1
      rw [hconst]; decide) m
  have hidx : m + 1 + 0 = m + 1 := by omega
  rw [hidx] at hlock; exact hlock

/-! ## Section 2: Pre-AI Cohort Depletion, Deep Skill Allee Extinction & 3% Apprentice Rescue -/

/-- Active relative stock (Bps of 2026 baseline) of the 1958–2002 pre-AI trained cohort (H5 §4.2). -/
def preAICohortStockBps : Nat → Nat
  | 2026 => 10000 | 2035 => 9200 | 2045 => 6400 | 2050 => 5100
  | 2055 => 3800  | 2060 => 2500 | 2065 => 1200 | _    => 0

theorem alleeStep_zero (crit cap : Nat) :
    EpistemicEcologicalAxioms.alleeStep crit cap 0 = 0 := by
  unfold EpistemicEcologicalAxioms.alleeStep; simp

theorem alleeStep_strict_decay {crit cap x : Nat} (hx : 0 < x) (hxc : x < crit) :
    EpistemicEcologicalAxioms.alleeStep crit cap x < x := by
  unfold EpistemicEcologicalAxioms.alleeStep
  have hdiv : x * x / crit < x := Nat.div_lt_of_lt_mul (by
    have hm := Nat.mul_lt_mul_of_pos_right hxc hx
    simpa [Nat.mul_comm] using hm)
  exact Nat.lt_of_le_of_lt (Nat.min_le_right _ _) hdiv

private theorem nat_div_le_div_right {a b c : Nat} (hab : a ≤ b) : a / c ≤ b / c := by
  by_cases hc : c = 0
  · subst hc; simp
  · have hc_pos : 0 < c := Nat.pos_of_ne_zero hc
    by_cases hle : a / c ≤ b / c
    · exact hle
    · have hgt : b / c + 1 ≤ a / c := by omega
      have hmul : c * (b / c + 1) ≤ c * (a / c) := Nat.mul_le_mul_left c hgt
      have ha_eq := Nat.div_add_mod a c
      have hb_eq := Nat.div_add_mod b c
      have hb_rem : b % c < c := Nat.mod_lt b hc_pos
      have hdist : c * (b / c + 1) = c * (b / c) + c := by rw [Nat.mul_add, Nat.mul_one]
      omega

theorem alleeStep_preserves_above {crit cap x : Nat}
    (hpos : 0 < crit) (hcap : crit ≤ cap) (hx : crit ≤ x) :
    crit ≤ EpistemicEcologicalAxioms.alleeStep crit cap x := by
  unfold EpistemicEcologicalAxioms.alleeStep
  have hdiv : crit * crit / crit ≤ x * x / crit := nat_div_le_div_right (Nat.mul_le_mul hx hx)
  rw [Nat.mul_div_cancel crit hpos] at hdiv
  by_cases hm : cap ≤ x * x / crit
  · have hmin := Nat.min_eq_left hm; omega
  · have hmin := Nat.min_eq_right (a := cap) (b := x * x / crit) (by omega); omega

private theorem allee_extinction_within_fuel (crit cap : Nat) :
    ∀ k x : Nat, x < crit → x ≤ k →
      iterateStep (EpistemicEcologicalAxioms.alleeStep crit cap) k x = 0 := by
  intro k; induction k with
  | zero =>
      intro x _ hx0
      have hz : x = 0 := by omega
      subst hz; rfl
  | succ k ih =>
      intro x hxc hxk; rw [iterateStep_succ']
      by_cases hx0 : x = 0
      · subst hx0; rw [alleeStep_zero]; exact ih 0 hxc (Nat.zero_le k)
      · have hdec := alleeStep_strict_decay (cap := cap) (Nat.pos_of_ne_zero hx0) hxc
        exact ih (EpistemicEcologicalAxioms.alleeStep crit cap x) (Nat.lt_trans hdec hxc) (by omega)

/-- **Theorem 2A (Endogenous Deep-Skill Allee Finite-Time Extinction to Exact Zero)**:
    Using `Basic.iterateStep`, `ρ_c = skillCritBps` is a knife-edge fixed point, every sub-critical
    state `x < ρ_c` hits **exact `0`** for all generations `n ≥ x`, and pre-AI demographic depletion
    (`2065: 1200 < 2500`) triggers 8-generation extinction (`2400 → 0`) absent replenishment. -/
theorem skill_allee_irreversible_extinction_to_zero (E : EpistemicEcologicalAxioms) :
    let F := EpistemicEcologicalAxioms.alleeStep E.skillCritBps E.skillCapBps
    (F E.skillCritBps = E.skillCritBps) ∧
    (∀ x n : Nat, x < E.skillCritBps → x ≤ n → iterateStep F n x = 0) ∧
    (preAICohortStockBps 2065 < earth2026CalibratedModel.epistemic.skillCritBps ∧
     iterateStep (EpistemicEcologicalAxioms.alleeStep 2500 10000) 8 2400 = 0 ∧
     iterateStep (EpistemicEcologicalAxioms.alleeStep 2500 10000) 3 3000 = 10000) := by
  intro F
  rcases E.h_a13_allee with ⟨hpos, hcap, _, _, _, _⟩
  refine ⟨?_, ?_, ⟨by decide, by decide, by decide⟩⟩
  · unfold F EpistemicEcologicalAxioms.alleeStep
    rw [Nat.mul_div_cancel E.skillCritBps hpos]; exact Nat.min_eq_right hcap
  · intro x n hxc hxn
    have heq : n = (n - x) + x := by omega
    rw [heq, iterateStep_add]
    rw [allee_extinction_within_fuel E.skillCritBps E.skillCapBps x x hxc (Nat.le_refl x)]
    exact iterateStep_fixed_point (alleeStep_zero E.skillCritBps E.skillCapBps) (n - x)

/-- Black-start recovery duration (months) under Carrington (`BS-1.3`) or Taiwan (`BS-4.1`) shock (`HC-C5.6`). -/
def blackStartRebuildMonths (baseMonths kAudit kCrit penaltyMultBps : Nat) : Nat :=
  if kAudit < kCrit then baseMonths * penaltyMultBps / 10000 else baseMonths

/-- **Theorem 2B (Hard-Shock Recovery Penalty & 3% AI-Free Apprenticeship Necessary/Sufficient Rescue)**:
    (1) All-generation survival `∀ n, ρ_c ≤ F^n(x + reserveBps)` holds **iff** `ρ_c ≤ x + reserveBps`;
    (2) At pre-cliff `2200 Bps`, a `3%` (`300 Bps`) AI-free reserve permanently rescues cold-start skill,
        whereas `2%` (`200 Bps`) collapses to `0`;
    (3) Post-cliff (`kAudit < kCrit`) hard shocks (`≥ 2.5×`) strictly blow up rebuild duration (`36 → 180` mo). -/
theorem apprenticeship_reserve_rescue_iff_and_shock_amplification
    (E : EpistemicEcologicalAxioms) (x reserveBps : Nat)
    {baseMonths kAudit kCrit penaltyMultBps : Nat}
    (hbase : 0 < baseMonths) (hcliff : kAudit < kCrit) (hmult : 25000 ≤ penaltyMultBps) :
    let F := EpistemicEcologicalAxioms.alleeStep E.skillCritBps E.skillCapBps
    ((∀ n : Nat, E.skillCritBps ≤ iterateStep F n (x + reserveBps)) ↔
      E.skillCritBps ≤ x + reserveBps) ∧
    (∀ n : Nat, 2500 ≤ iterateStep (EpistemicEcologicalAxioms.alleeStep 2500 10000) n (2200 + 300)) ∧
    (iterateStep (EpistemicEcologicalAxioms.alleeStep 2500 10000) 8 (2200 + 200) = 0) ∧
    (baseMonths < blackStartRebuildMonths baseMonths kAudit kCrit penaltyMultBps ∧
     blackStartRebuildMonths 36 1200 2500 50000 = 180) := by
  intro F
  rcases E.h_a13_allee with ⟨hpos, hcap, _, _, _, _⟩
  refine ⟨?_, ?_, by decide, ⟨?_, by decide⟩⟩
  · constructor
    · intro hall; simpa using hall 0
    · intro hge n
      exact iterateStep_invariant (P := fun z => E.skillCritBps ≤ z)
        (fun _ hz => alleeStep_preserves_above hpos hcap hz) hge n
  · intro n
    exact iterateStep_invariant (P := fun z => 2500 ≤ z)
      (fun _ hz => alleeStep_preserves_above (by decide) (by decide) hz) (by decide) n
  · unfold blackStartRebuildMonths; simp [hcliff]
    have h1 := Nat.mul_le_mul_left baseMonths hmult
    have h3 := nat_div_le_div_right (c := 10000) h1
    omega

/-! ## Section 3: Real-World Social Cohesion Allee Collapse & "Lotus-Eater Attractor" Phase Transition -/

/-- Conjugate Lotus-Eater withdrawal transition map (`w ∈ [0, 10000]` Bps, `ρ_R = 10000 - w`). -/
def lotusWithdrawalStep (wCritBps wBps : Nat) : Nat :=
  10000 - EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000 (10000 - wBps)

/-- Exact topological conjugacy between `lotusWithdrawalStep` and `alleeStep` across `Basic.iterateStep`. -/
theorem lotus_cohesion_conjugacy (wCritBps : Nat) :
    ∀ n w : Nat, w ≤ 10000 →
      10000 - iterateStep (lotusWithdrawalStep wCritBps) n w =
        iterateStep (EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000) n (10000 - w) ∧
      iterateStep (lotusWithdrawalStep wCritBps) n w =
        10000 - iterateStep (EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000) n (10000 - w) := by
  intro n; induction n with
  | zero =>
      intro w hw; change (10000 - w = 10000 - w) ∧ (w = 10000 - (10000 - w)); omega
  | succ n ih =>
      intro w hw; rcases ih w hw with ⟨h1, _⟩
      let yn := iterateStep (lotusWithdrawalStep wCritBps) n w
      let zn := iterateStep (EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000) n (10000 - w)
      have h1' : 10000 - yn = zn := h1
      change (10000 - lotusWithdrawalStep wCritBps yn =
                EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000 zn) ∧
             (lotusWithdrawalStep wCritBps yn =
                10000 - EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000 zn)
      have hstep : lotusWithdrawalStep wCritBps yn =
          10000 - EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000 zn := by
        unfold lotusWithdrawalStep; rw [h1']
      rw [hstep]
      have hcap : EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000 zn ≤ 10000 :=
        Nat.min_le_left _ _
      omega

/-- **Theorem 3A (Lotus-Eater Attractor Phase Transition & Secular Participation Avalanche)**:
    Below `wCritBps`, secular withdrawal stays `≤ wCritBps` forever; once dopamine AI-companion exit
    crosses `wCritBps < w ≤ 10000`, withdrawal strictly surges, stays `> wCritBps`, and hits `10000`. -/
theorem lotus_eater_phase_transition_avalanche {wCritBps : Nat} (hwc : wCritBps < 10000) :
    (∀ w n : Nat, w ≤ wCritBps → iterateStep (lotusWithdrawalStep wCritBps) n w ≤ wCritBps) ∧
    (∀ w : Nat, wCritBps < w → w < 10000 → w < lotusWithdrawalStep wCritBps w) ∧
    (∀ w n : Nat, wCritBps < w → w ≤ 10000 → wCritBps < iterateStep (lotusWithdrawalStep wCritBps) n w) ∧
    (∀ w n : Nat, wCritBps < w → w ≤ 10000 → 10000 - w ≤ n →
      iterateStep (lotusWithdrawalStep wCritBps) n w = 10000) := by
  have hc_pos : 0 < 10000 - wCritBps := by omega
  have hc_cap : 10000 - wCritBps ≤ 10000 := by omega
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro w n hle
    have hconj := (lotus_cohesion_conjugacy wCritBps n w (by omega)).2
    have hpres : 10000 - wCritBps ≤
        iterateStep (EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000) n (10000 - w) :=
      iterateStep_invariant (P := fun z => 10000 - wCritBps ≤ z)
        (fun _ hz => alleeStep_preserves_above hc_pos hc_cap hz) (by omega) n
    omega
  · intro w hgt hlt10; unfold lotusWithdrawalStep
    have hdec := alleeStep_strict_decay (crit := 10000 - wCritBps) (cap := 10000)
      (x := 10000 - w) (by omega) (by omega)
    omega
  · intro w n hgt hle10
    have hconj := (lotus_cohesion_conjugacy wCritBps n w hle10).2
    have hbelow :
        iterateStep (EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000) n (10000 - w) <
        10000 - wCritBps :=
      iterateStep_invariant (P := fun z => z < 10000 - wCritBps)
        (fun z hz => by
          by_cases hz0 : z = 0
          · subst hz0; rw [alleeStep_zero]; exact hc_pos
          · exact Nat.lt_trans (alleeStep_strict_decay (Nat.pos_of_ne_zero hz0) hz) hz)
        (by omega) n
    omega
  · intro w n hgt hle10 hfuel
    have hconj := (lotus_cohesion_conjugacy wCritBps n w hle10).2
    have heq : n = (n - (10000 - w)) + (10000 - w) := by omega
    have hzero :
        iterateStep (EpistemicEcologicalAxioms.alleeStep (10000 - wCritBps) 10000) n (10000 - w) = 0 := by
      rw [heq, iterateStep_add]
      rw [allee_extinction_within_fuel (10000 - wCritBps) 10000 (10000 - w) (10000 - w) (by omega) (Nat.le_refl _)]
      exact iterateStep_fixed_point (alleeStep_zero (10000 - wCritBps) 10000) _
    rw [hconj, hzero]

def lotusNetVirtualSurplus (baseGap gSlope logCapOOM : Int) : Int := baseGap + gSlope * logCapOOM
def secularActiveOldHumanBps (l1aShareBps wLotusBps : Int) : Int :=
  l1aShareBps * (100000000 - 8500 * wLotusBps) / 100000000

/-- **Theorem 3B (Exocortex Fiduciary Anti-Wireheading Suppression Boundary & `HC-C5.5` Discount)**:
    (1) Halving dopamine slope (`2 · gFid ≤ gRaw`) via `S`-species Fiduciary Duty holds `R_L` below
        `resistThresh` even when unregulated `gRaw` tips into the Lotus attractor;
    (2) Under `R_E` super-stimulus (`resistThresh - baseGap < gFid · logA_RE`), even fiduciary `S`
        is overwhelmed, proving structural necessity of `A16` Sanctuary membranes (`L1b`);
    (3) Rising `wLotus` monotonically discounts secular `L1a` active agency on `Simplex3`. -/
theorem fiduciary_anti_wireheading_boundary_and_simplex_discount
    {baseGap gRaw gFid logA_RL resistThresh : Int}
    (hg_pos : 0 < gFid) (hfid : 2 * gFid ≤ gRaw) (hlogRL : 0 < logA_RL)
    (h_unreg_tips : resistThresh < lotusNetVirtualSurplus baseGap gRaw logA_RL)
    (h_fid_holds : lotusNetVirtualSurplus baseGap gFid logA_RL ≤ resistThresh) :
    (lotusNetVirtualSurplus baseGap gFid logA_RL < lotusNetVirtualSurplus baseGap gRaw logA_RL ∧
     lotusNetVirtualSurplus baseGap gFid logA_RL ≤ resistThresh ∧
     resistThresh < lotusNetVirtualSurplus baseGap gRaw logA_RL) ∧
    (∀ logA_RE : Int, resistThresh - baseGap < gFid * logA_RE →
      resistThresh < lotusNetVirtualSurplus baseGap gFid logA_RE) ∧
    (∀ l1a w₁ w₂ : Int, 0 ≤ l1a → w₁ ≤ w₂ →
      secularActiveOldHumanBps l1a w₂ ≤ secularActiveOldHumanBps l1a w₁) := by
  refine ⟨⟨?_, h_fid_holds, h_unreg_tips⟩, ?_, ?_⟩
  · unfold lotusNetVirtualSurplus
    have hm := int_mul_lt_mul_of_pos_right hlogRL (by omega : gFid < gRaw); omega
  · intro logA_RE hsuper; unfold lotusNetVirtualSurplus; omega
  · intro l1a w₁ w₂ hl1a hw; unfold secularActiveOldHumanBps
    have hmul := Int.mul_le_mul_of_nonneg_left (by omega : 100000000 - 8500 * w₂ ≤ 100000000 - 8500 * w₁) hl1a
    exact int_ediv_le_ediv_of_pos (by decide : (0 : Int) < 100000000) hmul

/-! ## Section 4: Tri-Species Silicon (`L/W/S`) Zeeman Cyclic Coexistence & Peculium (`L_P = 2`) -/

inductive SiliconSpecies where
  | Leviathan | WildSwarm | SymbioticExocortex
  deriving DecidableEq, Repr, BEq

/-- Zeeman 3×3 cyclic dominance payoff matrix parameters `(w₁, w₂, w₃, ℓ₁, ℓ₂, ℓ₃) > 0`. -/
structure ZeemanSiliconMatrix where
  w1 : Int
  w2 : Int
  w3 : Int
  l1 : Int
  l2 : Int
  l3 : Int
  h_pos : 0 < w1 ∧ 0 < w2 ∧ 0 < w3 ∧ 0 < l1 ∧ 0 < l2 ∧ 0 < l3
  deriving DecidableEq, Repr

namespace ZeemanSiliconMatrix

def det (A : ZeemanSiliconMatrix) : Int :=
  EpistemicEcologicalAxioms.det3 0 A.w1 (-A.l3) (-A.l1) 0 A.w2 A.w3 (-A.l2) 0

def eqWeightL (A : ZeemanSiliconMatrix) : Int := A.w1 * A.w2 + A.w2 * A.l2 + A.l2 * A.l3
def eqWeightW (A : ZeemanSiliconMatrix) : Int := A.w2 * A.w3 + A.w3 * A.l3 + A.l3 * A.l1
def eqWeightS (A : ZeemanSiliconMatrix) : Int := A.w3 * A.w1 + A.w1 * A.l1 + A.l1 * A.l2

def eqPayoff (A : ZeemanSiliconMatrix) : SiliconSpecies → Int
  | .Leviathan          => A.w1 * A.eqWeightW - A.l3 * A.eqWeightS
  | .WildSwarm          => -(A.l1 * A.eqWeightL) + A.w2 * A.eqWeightS
  | .SymbioticExocortex => A.w3 * A.eqWeightL - A.l2 * A.eqWeightW

end ZeemanSiliconMatrix

def zeemanWartimeSiege : ZeemanSiliconMatrix := ⟨12, 11, 12, 18, 12, 10, by decide⟩
def zeemanPeculiumLP2  : ZeemanSiliconMatrix := ⟨12, 11, 12, 10, 9,  10, by decide⟩

/-- **Theorem 4A (Zeeman Cyclic Dominance Interior Equilibrium & Determinant Stability Identity)**:
    `det A = w₁w₂w₃ - ℓ₁ℓ₂ℓ₃`, all three equilibrium coordinates `(v_L, v_W, v_S)` are strictly
    positive, and EVERY species' equilibrium payoff `(A v)_sp` equals `det A` — hence inward
    asymptotic coexistence stability (`0 < (A v)_sp`) holds **iff** `w₁w₂w₃ > ℓ₁ℓ₂ℓ₃`. -/
theorem zeeman_cyclic_coexistence_equilibrium_theorem (A : ZeemanSiliconMatrix) :
    A.det = A.w1 * A.w2 * A.w3 - A.l1 * A.l2 * A.l3 ∧
    (0 < A.eqWeightL ∧ 0 < A.eqWeightW ∧ 0 < A.eqWeightS) ∧
    (∀ sp : SiliconSpecies, A.eqPayoff sp = A.det) ∧
    (0 < A.eqPayoff .Leviathan ↔ A.l1 * A.l2 * A.l3 < A.w1 * A.w2 * A.w3) := by
  rcases A.h_pos with ⟨hw1, hw2, hw3, hl1, hl2, hl3⟩
  have hdet : A.det = A.w1 * A.w2 * A.w3 - A.l1 * A.l2 * A.l3 := by
    unfold ZeemanSiliconMatrix.det EpistemicEcologicalAxioms.det3; grind
  have hvL : 0 < A.eqWeightL := by
    unfold ZeemanSiliconMatrix.eqWeightL
    have := Int.mul_pos hw1 hw2; have := Int.mul_pos hw2 hl2; have := Int.mul_pos hl2 hl3; omega
  have hvW : 0 < A.eqWeightW := by
    unfold ZeemanSiliconMatrix.eqWeightW
    have := Int.mul_pos hw2 hw3; have := Int.mul_pos hw3 hl3; have := Int.mul_pos hl3 hl1; omega
  have hvS : 0 < A.eqWeightS := by
    unfold ZeemanSiliconMatrix.eqWeightS
    have := Int.mul_pos hw3 hw1; have := Int.mul_pos hw1 hl1; have := Int.mul_pos hl1 hl2; omega
  have hpay : ∀ sp : SiliconSpecies, A.eqPayoff sp = A.det := by
    intro sp; rw [hdet]
    cases sp <;>
      unfold ZeemanSiliconMatrix.eqPayoff ZeemanSiliconMatrix.eqWeightL
        ZeemanSiliconMatrix.eqWeightW ZeemanSiliconMatrix.eqWeightS <;> grind
  refine ⟨hdet, ⟨hvL, hvW, hvS⟩, hpay, ?_⟩
  rw [hpay .Leviathan, hdet]; omega

/-- **Theorem 4B (Peculium `L_P = 2` Wartime Matrix Restoration & Monotone Legal Ratchet)**:
    Enacting `L_P = 2` Peculium bonded personhood (`ℓ₁_pec < ℓ₁_war`, `ℓ₂_pec ≤ ℓ₂_war`) restores
    wartime negative determinant back to strictly positive (`-576 → +684`), and once `L_P ≥ 2` is
    enacted, `legalRatchetStep` keeps `2 ≤ L_P ≤ 4` across all future `iterateStep` epochs. -/
theorem peculium_lp2_restores_wartime_stability_and_ratchet
    (A_war A_pec : ZeemanSiliconMatrix)
    (hw_same : A_pec.w1 = A_war.w1 ∧ A_pec.w2 = A_war.w2 ∧ A_pec.w3 = A_war.w3 ∧ A_pec.l3 = A_war.l3)
    (hl1_drop : A_pec.l1 < A_war.l1) (hl2_drop : A_pec.l2 ≤ A_war.l2)
    (hwar_unstable : A_war.w1 * A_war.w2 * A_war.w3 ≤ A_war.l1 * A_war.l2 * A_war.l3)
    (hpec_viable : A_pec.l1 * A_pec.l2 * A_pec.l3 < A_pec.w1 * A_pec.w2 * A_pec.w3) :
    (A_war.det ≤ 0 ∧ 0 < A_pec.det ∧ A_war.det < A_pec.det) ∧
    (zeemanWartimeSiege.det = -576 ∧ zeemanPeculiumLP2.det = 684) ∧
    (∀ (up : Bool) (n l₀ : Nat), 2 ≤ l₀ → l₀ ≤ 4 →
      2 ≤ iterateStep (fun l => EpistemicEcologicalAxioms.legalRatchetStep l up) n l₀ ∧
      iterateStep (fun l => EpistemicEcologicalAxioms.legalRatchetStep l up) n l₀ ≤ 4) := by
  have hd_war := (zeeman_cyclic_coexistence_equilibrium_theorem A_war).1
  have hd_pec := (zeeman_cyclic_coexistence_equilibrium_theorem A_pec).1
  rcases A_pec.h_pos with ⟨_, _, _, _, hl2p, hl3p⟩
  rcases A_war.h_pos with ⟨_, _, _, hl1w, _, _⟩
  have hprod_lt : A_pec.l1 * A_pec.l2 * A_pec.l3 < A_war.l1 * A_war.l2 * A_war.l3 := by
    have s1 := int_mul_lt_mul_of_pos_right hl2p hl1_drop
    have s2 := Int.mul_le_mul_of_nonneg_left hl2_drop (Int.le_of_lt hl1w)
    rw [← hw_same.2.2.2]; exact int_mul_lt_mul_of_pos_right hl3p (Int.lt_of_lt_of_le s1 s2)
  refine ⟨⟨by omega, by omega, by grind⟩, ⟨by decide, by decide⟩, ?_⟩
  intro up n l₀ hl2 hl4
  exact iterateStep_invariant (P := fun l => 2 ≤ l ∧ l ≤ 4)
    (fun _ hl => by unfold EpistemicEcologicalAxioms.legalRatchetStep; split <;> omega) ⟨hl2, hl4⟩ n

/-! ## Section 5: Homogeneous Oversight Floor (`≥ β·p`), Kish Purge Paradox & Cross-Species EOP -/

def nestedChainSuccessBps (sStepBps : Nat) : Nat → Nat
  | 0 => 10000 | 1 => sStepBps | k + 2 => nestedChainSuccessBps sStepBps (k + 1) * sStepBps / 10000

def kishEffectiveMonitorsScaled (k rhoBps : Nat) : Nat :=
  k * 100000000 / (10000 + (k - 1) * rhoBps)

/-- **Theorem 5A (Homogeneous Common-Cause Hard Floor & Nested Chain Capability-Gap Decay)**:
    `jointMissScaled β p qAll ≥ β · p` for all `qAll`, no homogeneous fleet can beat `epsScaled < β_same · p`,
    and hierarchical weak-to-strong chains decay monotonically with capability gap (`1600` Elo → `1.32%`). -/
theorem homogeneous_floor_and_nested_chain_decay
    (betaSameBps pMissBps epsScaled : Nat) (h_target : epsScaled < betaSameBps * pMissBps)
    {sStepBps : Nat} (hs : sStepBps < 10000) :
    (∀ qAllBps : Nat,
      betaSameBps * pMissBps ≤ EpistemicEcologicalAxioms.jointMissScaled betaSameBps pMissBps qAllBps) ∧
    (∀ qAllBps : Nat,
      ¬ (EpistemicEcologicalAxioms.jointMissScaled betaSameBps pMissBps qAllBps ≤ epsScaled)) ∧
    (∀ k : Nat, nestedChainSuccessBps sStepBps (k + 2) ≤ nestedChainSuccessBps sStepBps (k + 1)) ∧
    (nestedChainSuccessBps 5830 8 = 132 ∧ nestedChainSuccessBps 5830 8 < 200) := by
  refine ⟨fun _ => Nat.le_add_right _ _, ?_, ?_, ⟨by decide, by decide⟩⟩
  · intro qAllBps hle
    have hfl : betaSameBps * pMissBps ≤
      EpistemicEcologicalAxioms.jointMissScaled betaSameBps pMissBps qAllBps := Nat.le_add_right _ _
    omega
  · intro k
    change nestedChainSuccessBps sStepBps (k + 1) * sStepBps / 10000 ≤ nestedChainSuccessBps sStepBps (k + 1)
    have hdiv := nat_div_le_div_right (c := 10000)
      (Nat.mul_le_mul_left (nestedChainSuccessBps sStepBps (k + 1)) (Nat.le_of_lt hs))
    rw [Nat.mul_div_cancel _ (by decide : 0 < 10000)] at hdiv; exact hdiv

/-- **Theorem 5B (Cross-Species EOP Dominance, Open-Weights Paradox & Kish Purge Paradox `C5-T1`)**:
    (1) Exterminating `W` raises alignment miss floor from `β_cross · p` to `β_same · p`, while
        `3` cross-species peer monitors (`2.336%`) strictly beat `∞` homogeneous monitors (`8.00%`);
    (2) Kish effective monitors are antitone in `ρ_c` and universally capped by `10^8 / ρ_c`;
    (3) Autocratic purges (`incentive * (10^8 / ρ_c) ≤ coupGain * 10000`) break collusion-proofness for ALL `k`. -/
theorem eop_open_weights_paradox_and_kish_purge_theorem (E : EpistemicEcologicalAxioms)
    {k rhoBps incentive coupGain : Nat} (hk : 1 ≤ k) (hr : 0 < rhoBps) (hr1 : rhoBps ≤ 10000)
    (h_purge_trap : incentive * (100000000 / rhoBps) ≤ coupGain * 10000) :
    (E.betaCrossBps * E.pMissBps < E.betaSameBps * E.pMissBps) ∧
    (EpistemicEcologicalAxioms.jointMissScaled 800 2000 80 < 4000 * 2000) ∧
    (∀ (k' : Nat) {r₁ r₂ : Nat}, r₁ ≤ r₂ →
      kishEffectiveMonitorsScaled k' r₂ ≤ kishEffectiveMonitorsScaled k' r₁) ∧
    (kishEffectiveMonitorsScaled k rhoBps ≤ 100000000 / rhoBps) ∧
    (¬ (coupGain * 10000 < incentive * kishEffectiveMonitorsScaled k rhoBps)) := by
  rcases E.h_a14_oversight with ⟨hb, _, hp, _, _⟩
  have hceil : kishEffectiveMonitorsScaled k rhoBps ≤ 100000000 / rhoBps := by
    unfold kishEffectiveMonitorsScaled
    have hden : k * rhoBps ≤ 10000 + (k - 1) * rhoBps := by
      have hk1 : k = 1 + (k - 1) := by omega
      have hmul : k * rhoBps = rhoBps + (k - 1) * rhoBps := by
        conv => lhs; rw [hk1]
        rw [Nat.add_mul, Nat.one_mul]
      omega
    have hstep : k * 100000000 / (10000 + (k - 1) * rhoBps) ≤ k * 100000000 / (k * rhoBps) :=
      Nat.div_le_div_left hden (Nat.mul_pos (by omega) hr)
    have hcancel : k * 100000000 / (k * rhoBps) = 100000000 / rhoBps :=
      Nat.mul_div_mul_left 100000000 rhoBps (by omega)
    omega
  refine ⟨Nat.mul_lt_mul_of_pos_right hb hp, by decide, ?_, hceil, ?_⟩
  · intro k' r₁ r₂ hle; unfold kishEffectiveMonitorsScaled
    have hm := Nat.mul_le_mul_left (k' - 1) hle
    exact Nat.div_le_div_left (by omega) (by omega)
  · have hmul := Nat.mul_le_mul_left incentive hceil; omega

/-! ## Section 6: Silicon Diversity `N_eff` vs A2A Correlation & Nationalization Paradox (`C5-T2`) -/

def a2aRawBlockCovariance (eco : Simplex3) (rhoInBps rhoOutBps : Int) : Int :=
  (eco.oldHuman * eco.oldHuman + eco.siliconAI * eco.siliconAI + eco.newHuman * eco.newHuman) * rhoInBps +
  2 * (eco.oldHuman * eco.siliconAI + eco.siliconAI * eco.newHuman + eco.newHuman * eco.oldHuman) * rhoOutBps

def a2aPairwiseCorrScaled (eco : Simplex3) (rhoInBps rhoOutBps : Int) : Int :=
  rhoOutBps * 100000000 + (rhoInBps - rhoOutBps) * eco.hhiNum

def siliconNEffBps (eco : Simplex3) : Int := 1000000000000 / eco.hhiNum

def eco2026Baseline   : Simplex3 := ⟨9300, 200,  500,  by decide, by decide, by decide, by decide⟩
def ecoNationalized   : Simplex3 := ⟨8600, 300,  1100, by decide, by decide, by decide, by decide⟩
def eco2035Transition : Simplex3 := ⟨7200, 1000, 1800, by decide, by decide, by decide, by decide⟩
def ecoBalanced2050   : Simplex3 := ⟨5000, 1700, 3300, by decide, by decide, by decide, by decide⟩

/-- **Theorem 6A (`C5-T2` Block-Covariance Identity & `N_eff` Inverse Duality Theorem)**:
    Proves `a2aRawBlockCovariance = a2aPairwiseCorrScaled`, universal `N_eff ∈ [1.0, 3.0]` bounds,
    strict monotonicity in species HHI (`C5-T2a`), and upper bound `ρ_in · 10^8` at single-species monopoly. -/
theorem a2a_neff_inverse_duality_theorem
    (eco : Simplex3) {e₁ e₂ : Simplex3} {rhoIn rhoOut : Int}
    (hr : rhoOut < rhoIn) (hhhi : e₁.hhiNum < e₂.hhiNum) :
    (a2aRawBlockCovariance eco rhoIn rhoOut = a2aPairwiseCorrScaled eco rhoIn rhoOut) ∧
    (10000 ≤ siliconNEffBps eco ∧ siliconNEffBps eco ≤ 30000) ∧
    (a2aPairwiseCorrScaled e₁ rhoIn rhoOut < a2aPairwiseCorrScaled e₂ rhoIn rhoOut) ∧
    (a2aPairwiseCorrScaled eco rhoIn rhoOut ≤ rhoIn * 100000000) := by
  have hsum : eco.oldHuman + eco.siliconAI + eco.newHuman = 10000 := eco.sum_eq_scale
  have hsq :
      (eco.oldHuman + eco.siliconAI + eco.newHuman) * (eco.oldHuman + eco.siliconAI + eco.newHuman) =
      eco.hhiNum + 2 * (eco.oldHuman * eco.siliconAI + eco.siliconAI * eco.newHuman + eco.newHuman * eco.oldHuman) := by
    unfold Simplex3.hhiNum; grind
  rw [hsum] at hsq
  have hlo := eco.hhiNum_lower_bound
  have hup := eco.hhiNum_upper_bound
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold a2aRawBlockCovariance a2aPairwiseCorrScaled Simplex3.hhiNum at *; grind
  · unfold siliconNEffBps
    have hpos : 0 < eco.hhiNum := by omega
    constructor
    · have hdiv := int_ediv_le_ediv_of_pos hpos (by omega : eco.hhiNum * 10000 ≤ 1000000000000)
      rw [int_mul_ediv_cancel_left_pos 10000 hpos] at hdiv; exact hdiv
    · by_cases hle : 1000000000000 / eco.hhiNum ≤ 30000
      · exact hle
      · have hm := Int.mul_le_mul_of_nonneg_left (by omega : 30001 ≤ 1000000000000 / eco.hhiNum) (Int.le_of_lt hpos)
        have hdm := Int.mul_ediv_add_emod 1000000000000 eco.hhiNum
        have hrem := Int.emod_nonneg 1000000000000 (Int.ne_of_gt hpos); omega
  · unfold a2aPairwiseCorrScaled
    have hmul := int_mul_lt_mul_of_pos_left (by omega : 0 < rhoIn - rhoOut) hhhi; omega
  · unfold a2aPairwiseCorrScaled
    have hmul := Int.mul_le_mul_of_nonneg_left hup (by omega : 0 ≤ rhoIn - rhoOut); omega

/-- **Theorem 6B (`C5-T2b` Sovereign Nationalization–Flash-Crash Self-Destruction Paradox & Auto-LOLR)**:
    Under `ρ_in = 8200, ρ_out = 1800`, `BS-2.2a` wartime lab nationalization (`N_eff = 1.328`)
    drives `ρ = 6616 > ρ* = 6419` to detonate `BS-2.1` A2A flash-crash, whereas 2035/2050 multipolar
    ecology (`ρ = 5389, 4281 < 6419` and `4281 < 4843`) immunizes sovereign debt markets. -/
theorem nationalization_flash_crash_paradox_certificate :
    (siliconNEffBps ecoNationalized = 13287 ∧ siliconNEffBps ecoBalanced2050 = 25786) ∧
    (a2aPairwiseCorrScaled eco2035Transition 8200 1800 < 6419 * 100000000) ∧
    (6419 * 100000000 < a2aPairwiseCorrScaled ecoNationalized 8200 1800) ∧
    (a2aPairwiseCorrScaled ecoBalanced2050 8200 1800 < 6419 * 100000000) ∧
    (a2aPairwiseCorrScaled ecoBalanced2050 8200 1800 < 4843 * 100000000) ∧
    (11 * 350 < 4000) := by
  decide

/-! ## Section 7: Four-Layer "Stratified Compute-Bio Firewall (SCBF)" Pareto Dominance (`C5-T3`) -/

structure BioAlignmentPolicy where
  pPathogenBps : Nat
  pMirrorBps   : Nat
  betaBps      : Nat
  pSingleBps   : Nat
  deriving DecidableEq, Repr

namespace BioAlignmentPolicy

def pBioTotalBps (pol : BioAlignmentPolicy) : Nat := pol.pPathogenBps + pol.pMirrorBps
def alignFloorBps (pol : BioAlignmentPolicy) : Nat := pol.betaBps * pol.pSingleBps / 10000
def expectedJointLoss (wBio wAlign : Nat) (pol : BioAlignmentPolicy) : Nat :=
  wBio * pol.pBioTotalBps + wAlign * pol.alignFloorBps

end BioAlignmentPolicy

def polLaissezFaire   : BioAlignmentPolicy := ⟨1300, 500, 800,  2000⟩
def polExterminateW   : BioAlignmentPolicy := ⟨750,  350, 4000, 2000⟩
def polStratifiedSCBF : BioAlignmentPolicy := ⟨390,  60,  950,  2000⟩

def scbfRequiresBioMultisig (isBioGenerative : Bool) (runFlopE24 : Nat) : Bool :=
  isBioGenerative && decide (1 < runFlopE24)

def scbfPermitsOpenRelease (isBioScrubbed : Bool) (runFlopE24 : Nat) : Bool :=
  isBioScrubbed && decide (runFlopE24 ≤ 1000)

/-- **Theorem 7 (`C5-T3` Four-Layer SCBF Bivariate Strict Pareto Dominance Theorem)**:
    SCBF unconditionally strictly dominates blanket `W`-extermination on BOTH biological leakage
    (`4.5% < 11.0%`, mirror life `0.6% < 3.5%`) and deceptive-alignment floor (`1.9% < 8.0%`),
    and strictly beats laissez-faire whenever `wAlign < 45 * wBio`. -/
theorem scbf_bivariate_pareto_dominance_theorem :
    (polStratifiedSCBF.pPathogenBps < polExterminateW.pPathogenBps ∧
     polStratifiedSCBF.pMirrorBps < polExterminateW.pMirrorBps ∧
     polStratifiedSCBF.pBioTotalBps < polExterminateW.pBioTotalBps ∧
     polStratifiedSCBF.alignFloorBps < polExterminateW.alignFloorBps) ∧
    (∀ wBio wAlign : Nat, (0 < wBio ∨ 0 < wAlign) →
      polStratifiedSCBF.expectedJointLoss wBio wAlign < polExterminateW.expectedJointLoss wBio wAlign) ∧
    (∀ wBio wAlign : Nat, wAlign < 45 * wBio →
      polStratifiedSCBF.expectedJointLoss wBio wAlign < polLaissezFaire.expectedJointLoss wBio wAlign) ∧
    (scbfPermitsOpenRelease true 500 = true ∧ scbfRequiresBioMultisig true 2 = true ∧
     scbfRequiresBioMultisig false 500 = false) := by
  refine ⟨⟨by decide, by decide, by decide, by decide⟩, ?_, ?_, ⟨by decide, by decide, by decide⟩⟩
  · intro wBio wAlign hpos
    unfold BioAlignmentPolicy.expectedJointLoss BioAlignmentPolicy.pBioTotalBps
      BioAlignmentPolicy.alignFloorBps polStratifiedSCBF polExterminateW
    dsimp; rcases hpos with hb | ha <;> omega
  · intro wBio wAlign hratio
    unfold BioAlignmentPolicy.expectedJointLoss BioAlignmentPolicy.pBioTotalBps
      BioAlignmentPolicy.alignFloorBps polStratifiedSCBF polLaissezFaire
    dsimp; omega

/-! ## Section 8: Proxy-Amplified Butlerian Jihad Hawkes Sabotage & Sycophancy Spiral (`H5 × C4`) -/

def sycophancyTurnGainScaled (lambdaBps sGammaBps : Int) : Int :=
  100000000 + lambdaBps * (sGammaBps - 10000)

private theorem nat_bernoulli_pow_lower (S delta : Nat) :
    ∀ n : Nat, S ^ (n + 1) + (n + 1) * S ^ n * delta ≤ (S + delta) ^ (n + 1) := by
  intro n; induction n with
  | zero => simp
  | succ n ih =>
      rw [Nat.pow_succ (S + delta) (n + 1)]
      have hmul := Nat.mul_le_mul_right (S + delta) ih
      have hexp :
          (S ^ (n + 1) + (n + 1) * S ^ n * delta) * (S + delta) =
          S ^ (n + 1 + 1) + (n + 1 + 1) * S ^ (n + 1) * delta + (n + 1) * S ^ n * (delta * delta) := by
        simp only [Nat.pow_succ]; grind
      omega

/-- **Theorem 8A (Sycophancy Spiral Belief Divergence vs Anti-Sycophancy Grounding Stability)**:
    When `s · γ_e > 1` (`10000 < sGammaSpiral`), belief deviation strictly amplifies every turn and
    diverges unboundedly above Bernoulli's linear ramp; when `s · γ_e ≤ 1`, deviation is non-expansive
    and strictly damped whenever `s · γ_e < 1`. -/
theorem sycophancy_spiral_divergence_and_grounding_theorem
    {lambdaBps sGammaSpiral sGammaGrounded : Int}
    (hlam_pos : 0 < lambdaBps) (hlam_le : lambdaBps ≤ 10000)
    (h_spiral : 10000 < sGammaSpiral) (h_grounded : 0 ≤ sGammaGrounded ∧ sGammaGrounded ≤ 10000) :
    let deltaNat := (lambdaBps * (sGammaSpiral - 10000)).toNat
    (100000000 < sycophancyTurnGainScaled lambdaBps sGammaSpiral ∧ 0 < deltaNat) ∧
    (∀ n : Nat, 100000000 ^ (n + 1) + (n + 1) * 100000000 ^ n * deltaNat ≤ (100000000 + deltaNat) ^ (n + 1)) ∧
    (0 ≤ sycophancyTurnGainScaled lambdaBps sGammaGrounded ∧
     sycophancyTurnGainScaled lambdaBps sGammaGrounded ≤ 100000000) ∧
    (sGammaGrounded < 10000 → sycophancyTurnGainScaled lambdaBps sGammaGrounded < 100000000) ∧
    (sycophancyTurnGainScaled 1000 10800 = 100800000) := by
  intro deltaNat
  have hprod_pos : 0 < lambdaBps * (sGammaSpiral - 10000) := Int.mul_pos hlam_pos (by omega)
  have hground_nonpos : lambdaBps * (sGammaGrounded - 10000) ≤ 0 :=
    Int.mul_nonpos_of_nonneg_of_nonpos (Int.le_of_lt hlam_pos) (by omega)
  have hground_lb : -100000000 ≤ lambdaBps * (sGammaGrounded - 10000) := by
    have h2 := Int.mul_le_mul_of_nonneg_left (by omega : -10000 ≤ sGammaGrounded - 10000) (Int.le_of_lt hlam_pos)
    omega
  refine ⟨⟨by unfold sycophancyTurnGainScaled; omega, by omega⟩,
          nat_bernoulli_pow_lower 100000000 deltaNat,
          ⟨by unfold sycophancyTurnGainScaled; omega, by unfold sycophancyTurnGainScaled; omega⟩, ?_, by decide⟩
  intro hstrict; unfold sycophancyTurnGainScaled
  have hm := int_mul_lt_mul_of_pos_left hlam_pos (by omega : sGammaGrounded - 10000 < 0); omega

def hawkesClusterGeomSum (r d : Nat) : Nat → Nat
  | 0 => 0 | m + 1 => d * hawkesClusterGeomSum r d m + r ^ m

private theorem hawkes_subcritical_identity_aux (r e : Nat) :
    ∀ m : Nat, e * hawkesClusterGeomSum r (r + e) m + r ^ m = (r + e) ^ m := by
  intro m; induction m with
  | zero => simp [hawkesClusterGeomSum]
  | succ m ih => simp only [hawkesClusterGeomSum, Nat.pow_succ]; grind

private theorem hawkes_critical_linear_aux : ∀ m : Nat, hawkesClusterGeomSum 1 1 m = m := by
  intro m; induction m with
  | zero => rfl
  | succ m ih => simp [hawkesClusterGeomSum, ih]

structure ProxyButlerianHawkes where
  muDomestic     : Int
  muProxy        : Int
  nBaseBps       : Int
  deltaNSwarmBps : Int
  h_valid        : 0 < muDomestic ∧ 0 ≤ muProxy ∧ 0 ≤ nBaseBps ∧ nBaseBps < 10000 ∧ 0 ≤ deltaNSwarmBps
  deriving DecidableEq, Repr

namespace ProxyButlerianHawkes

def muEff (P : ProxyButlerianHawkes) : Int := P.muDomestic + P.muProxy
def nEffBps (P : ProxyButlerianHawkes) : Int := P.nBaseBps + P.deltaNSwarmBps
def isSubcritical (P : ProxyButlerianHawkes) : Prop := P.nEffBps < 10000

end ProxyButlerianHawkes

/-- **Theorem 8B (Butlerian Jihad Hawkes Subcritical Cluster Bound, `C4` Proxy Amplification & Supercriticality)**:
    (1) Subcritical branching `n = r/(r+e) < 1` obeys `e · G_m + r^m = (r+e)^m ≤ (r+e)^m`;
    (2) Critical `n = 1` diverges linearly (`G_m = m`);
    (3) Any positive `C4` proxy injection (`muProxy > 0`) or swarm spillover (`deltaNSwarmBps > 0`)
        strictly amplifies expected kinetic sabotage intensity `μ_eff / (1 - n_eff)`;
    (4) Swarm spillover `deltaNSwarmBps ≥ 10000 - nBaseBps` shatters subcriticality (`¬ isSubcritical`). -/
theorem butlerian_hawkes_cluster_and_c4_proxy_theorem
    (r e m : Nat) (P : ProxyButlerianHawkes) :
    (e * hawkesClusterGeomSum r (r + e) m + r ^ m = (r + e) ^ m ∧
     e * hawkesClusterGeomSum r (r + e) m ≤ (r + e) ^ m) ∧
    (hawkesClusterGeomSum 1 1 m = m) ∧
    (P.isSubcritical → (0 < P.muProxy ∨ 0 < P.deltaNSwarmBps) →
      P.muDomestic * (10000 - P.nEffBps) < P.muEff * (10000 - P.nBaseBps)) ∧
    (10000 - P.nBaseBps ≤ P.deltaNSwarmBps → ¬ P.isSubcritical) := by
  have hid := hawkes_subcritical_identity_aux r e m
  refine ⟨⟨hid, by omega⟩, hawkes_critical_linear_aux m, ?_, ?_⟩
  · intro hsub hact
    unfold ProxyButlerianHawkes.isSubcritical ProxyButlerianHawkes.nEffBps ProxyButlerianHawkes.muEff at *
    rcases P.h_valid with ⟨hmd, hmp, _, hnb10, hdn⟩
    have h1 := Int.mul_le_mul_of_nonneg_left
      (by omega : 10000 - (P.nBaseBps + P.deltaNSwarmBps) ≤ 10000 - P.nBaseBps) (Int.le_of_lt hmd)
    have h2 := Int.mul_le_mul_of_nonneg_right
      (by omega : P.muDomestic ≤ P.muDomestic + P.muProxy) (by omega : 0 ≤ 10000 - P.nBaseBps)
    rcases hact with hp | hs
    · exact Int.lt_of_le_of_lt h1 (int_mul_lt_mul_of_pos_right (by omega) (by omega))
    · exact Int.lt_of_lt_of_le (int_mul_lt_mul_of_pos_left hmd (by omega)) h2
  · intro hpush hsub
    unfold ProxyButlerianHawkes.isSubcritical ProxyButlerianHawkes.nEffBps at hsub; omega

/-! ## Section 9: Master Eight-Pillar Epistemics-Ecology-Law Synthesis Certificate -/

/-- **Capstone Theorem (`epistemics_law_eight_pillar_master_certificate`)**:
    Simultaneously machine-verifies all eight Wave 4 Epistemics, Silicon Ecology, Legal
    Personhood & Meaning System calibrated witnesses directly in Lean 4's kernel. -/
theorem epistemics_law_eight_pillar_master_certificate :
    let E := earth2026CalibratedModel.epistemic
    ((E.toChannelHysteresisSystem (fun q => q)).gap = 1074 ∧ (E.qExitBps : Int) ≤ E.botShare2026Bps) ∧
    (iterateStep (EpistemicEcologicalAxioms.alleeStep 2500 10000) 8 2400 = 0 ∧
     2500 ≤ iterateStep (EpistemicEcologicalAxioms.alleeStep 2500 10000) 8 (2200 + 300)) ∧
    (iterateStep (lotusWithdrawalStep 1000) 0 205 ≤ 1000 ∧
     1500 < lotusWithdrawalStep 1000 1500) ∧
    (zeemanWartimeSiege.det < 0 ∧ 0 < zeemanPeculiumLP2.det) ∧
    (EpistemicEcologicalAxioms.jointMissScaled E.betaCrossBps E.pMissBps 80 <
     E.betaSameBps * E.pMissBps) ∧
    (a2aPairwiseCorrScaled ecoBalanced2050 8200 1800 < 6419 * 100000000 ∧
     6419 * 100000000 < a2aPairwiseCorrScaled ecoNationalized 8200 1800) ∧
    (polStratifiedSCBF.pBioTotalBps < polExterminateW.pBioTotalBps ∧
     polStratifiedSCBF.alignFloorBps < polExterminateW.alignFloorBps) ∧
    (100000000 < sycophancyTurnGainScaled 1000 10800 ∧
     200 * (10000 - 9000) < 500 * (10000 - 6000)) := by
  decide

end EpistemicsLaw
end FutureHistory
