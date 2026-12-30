/-
  FutureHistory.MicroLivesProofs
  Machine-Checked Formal Consistency & Household Budget Conservation Certificates for
  Micro-Future-History: Eight Cross-National Ordinary Lives Retrospective (2027–2077).

  Single-Source-of-Truth Anchoring:
  - `sim/outputs/summary_ci60_2027_2077.json` (V2 150,000-trajectory 52-year global & 6-bloc truths)
  - `us_china_2027_2037/sim/outputs/us_cn_ci60_2027_2037.json` (130,000-trajectory semi-annual US–China truths)
  - `micro_lives_2027_2077/data/eight_personas_ledgers.json` (projected by `project_micro_ledgers.py`)

  Toolchain: Native Lean 4.37.1 (0 Mathlib, 0 `sorry`, 0 `admit`, 0 bare `axiom`, 0 `native_decide`).
-/

import FutureHistory.Basic
import FutureHistory.EpistemicsLaw
import FutureHistory.RegionalDivergence
import FutureHistory.TripartiteGame
import FutureHistory.ChronicleProofs
import FutureHistory.USChinaChronicleProofs

namespace FutureHistory
namespace MicroLivesProofs

open EpistemicsLaw
open RegionalDivergence
open TripartiteGame

/-! ============================================================================
    Section 1: Micro-Household Basis-Point Simplex Ledgers & Soundness Protocol
    ============================================================================ -/

/-- Eight canonical cross-national, cross-occupation ordinary personas (2026–2077). -/
inductive PersonaId where
  | P1 -- Chen Jianguo (CN: Kunshan CNC -> Guiyang dark-factory K_audit -> R_care elder)
  | P2 -- Marcus Miller (US: Ohio HV electrician -> Texas ERCOT LPT -> Midwest M5 guild)
  | P3 -- Priya Nair (IN: Bangalore BPO QA -> Mysore/Pune dual-stack AI health/agri coordinator)
  | P4 -- Dr. Hannah Weber (DE: Stuttgart internist -> slow-clock T0 bedside/palliative physician)
  | P5 -- Sato Kenta (JP: Osaka konbini/humanities -> 2050 M4 Lotus-Eater -> Nagano M5 craft commune)
  | P6 -- Amina Otieno (KE: Nairobi cold-chain vendor -> Rift Valley L_P=2 Peculium fleet dispatcher)
  | P7 -- Erik Solberg (NO: Bergen designer -> Fjord hydro-cold-sink L3a protocol-city orchestrator)
  | P8 -- Miriam Kowalski (US/④A: born 2049, L1b Ordnung Sanctuary youth & 2077 oral-history compiler)
  deriving DecidableEq, Repr, BEq

/-- Projection regime mode: Bayesian Mixture vs Pure Counterfactual Regimes (`R_S / R_L / R_E`). -/
inductive LedgerMode where
  | Mixture | PureRS | PureRL | PureRE
  deriving DecidableEq, Repr, BEq

/-- Five post-labor civilizational meaning attractors (`CHRONICLE_2027_2077_CN.md §4.2.3`). -/
inductive MeaningAttractor where
  | M1 -- Strict Covenant Sanctuary / Ordnung community (TFR = 4.85, 84.5% retention)
  | M2 -- Algorithmic mysticism / AI prophet sect (`BS-5.2a`)
  | M3 -- Transhumanist rationalism (`LEV` / `L3a` / `L3b` BCI)
  | M4 -- Lotus-Eater hedonistic withdrawal (`GR-5.2`, 27.4% secular exit)
  | M5 -- Human authenticity / effort-proof artisan & clinical dignity
  deriving DecidableEq, Repr, BEq

/-- Biological & cognitive speciation layers (`L1a`, `L1b`, `L3a`, `L3b`). -/
inductive BioSpeciationLayer where
  | L1a | L1b | L3a | L3b
  deriving DecidableEq, Repr, BEq

/-- Four-component household income ledger in basis points (`bpsScale = 10000`):
    1. `wageLaborBps`        : Routine contractual labor wage
    2. `skillOrAgentRentBps` : Offline `K_audit` skill / scarce human presence / A2A agent rent / Sanctuary `yAut + yRoy`
    3. `scwfGeorgistUbiBps`  : Sovereign Compute Wealth Fund (`SCWF`) + Georgist land/cold-sink tax + UBI cash dividend
    4. `ubcComputeVoucherBps`: Universal Basic Compute (`UBC`) & public `R_care` inference ration imputed value -/
structure IncomeLedger4 where
  (wageLaborBps skillOrAgentRentBps scwfGeorgistUbiBps ubcComputeVoucherBps : Int)
  deriving DecidableEq, Repr

namespace IncomeLedger4

def totalBps (i : IncomeLedger4) : Int :=
  i.wageLaborBps + i.skillOrAgentRentBps + i.scwfGeorgistUbiBps + i.ubcComputeVoucherBps

def earnedAndRentBps (i : IncomeLedger4) : Int :=
  i.wageLaborBps + i.skillOrAgentRentBps

def transferAndUbcBps (i : IncomeLedger4) : Int :=
  i.scwfGeorgistUbiBps + i.ubcComputeVoucherBps

def isValid (i : IncomeLedger4) : Bool :=
  decide (0 ≤ i.wageLaborBps ∧ 0 ≤ i.skillOrAgentRentBps ∧
          0 ≤ i.scwfGeorgistUbiBps ∧ 0 ≤ i.ubcComputeVoucherBps ∧
          i.totalBps = bpsScale)

theorem isValid_sound {i : IncomeLedger4} (h : i.isValid = true) :
    0 ≤ i.wageLaborBps ∧ i.wageLaborBps ≤ bpsScale ∧
    0 ≤ i.skillOrAgentRentBps ∧ i.skillOrAgentRentBps ≤ bpsScale ∧
    0 ≤ i.scwfGeorgistUbiBps ∧ i.scwfGeorgistUbiBps ≤ bpsScale ∧
    0 ≤ i.ubcComputeVoucherBps ∧ i.ubcComputeVoucherBps ≤ bpsScale ∧
    i.totalBps = bpsScale ∧
    i.earnedAndRentBps + i.transferAndUbcBps = bpsScale := by
  unfold isValid at h; simp only [decide_eq_true_eq] at h
  unfold totalBps earnedAndRentBps transferAndUbcBps bpsScale at *; omega

end IncomeLedger4

/-- Four-component household expenditure ledger in basis points (`bpsScale = 10000`):
    1. `housingPositionalBps`    : Housing & positional scarcity rent (coupled to macro `s_Z` & regional topology)
    2. `foodEnergyBasicBps`      : Food & thermodynamic `kWh_firm` / `W_diss` baseline power & cooling load
    3. `healthCareEduBps`        : Healthcare, `R_care` eldercare, longevity & offline apprenticeship/education
    4. `digitalAgentOrSavingsBps`: Personal exocortex hosting, `Peculium` bond collateral, A2A escrow & savings -/
structure ExpenditureLedger4 where
  (housingPositionalBps foodEnergyBasicBps healthCareEduBps digitalAgentOrSavingsBps : Int)
  deriving DecidableEq, Repr

namespace ExpenditureLedger4

def totalBps (e : ExpenditureLedger4) : Int :=
  e.housingPositionalBps + e.foodEnergyBasicBps + e.healthCareEduBps + e.digitalAgentOrSavingsBps

def basicSubsistenceBps (e : ExpenditureLedger4) : Int :=
  e.housingPositionalBps + e.foodEnergyBasicBps + e.healthCareEduBps

def isValid (e : ExpenditureLedger4) : Bool :=
  decide (0 ≤ e.housingPositionalBps ∧ 0 ≤ e.foodEnergyBasicBps ∧
          0 ≤ e.healthCareEduBps ∧ 0 ≤ e.digitalAgentOrSavingsBps ∧
          e.totalBps = bpsScale)

theorem isValid_sound {e : ExpenditureLedger4} (h : e.isValid = true) :
    0 ≤ e.housingPositionalBps ∧ e.housingPositionalBps ≤ bpsScale ∧
    0 ≤ e.foodEnergyBasicBps ∧ e.foodEnergyBasicBps ≤ bpsScale ∧
    0 ≤ e.healthCareEduBps ∧ e.healthCareEduBps ≤ bpsScale ∧
    0 ≤ e.digitalAgentOrSavingsBps ∧ e.digitalAgentOrSavingsBps ≤ bpsScale ∧
    e.totalBps = bpsScale ∧
    e.basicSubsistenceBps = bpsScale - e.digitalAgentOrSavingsBps := by
  unfold isValid at h; simp only [decide_eq_true_eq] at h
  unfold totalBps basicSubsistenceBps bpsScale at *; omega

end ExpenditureLedger4

/-- Complete household cross-sectional snapshot certificate combining 10,000-Bps income & expenditure
    simplexes, daily operational vector, and upstream regional 6-bloc macro anchors. -/
structure HouseholdLedgerCert where
  persona                 : PersonaId
  year                    : Nat
  mode                    : LedgerMode
  ageYears                : Int
  bloc                    : RegionalBloc
  income                  : IncomeLedger4
  expenditure             : ExpenditureLedger4
  paidHoursWk             : Nat
  personalAgentsRobots    : Nat
  blocWelfareMult_x100    : Int
  householdWelfareIdx     : Int
  kAuditPersonalPct       : Nat
  epistemicTier           : ChannelTier
  legalPersonhoodLv       : Nat
  meaningAttractor        : MeaningAttractor
  bioLayer                : BioSpeciationLayer
  blocLaborShareBps       : Int
  blocComputeShareBps     : Int
  blocPopMillions         : Int
  blocRobotDensityPer10k  : Int
  deriving DecidableEq, Repr

/-- Decidable Boolean validator for a micro-household ledger certificate. -/
def checkHouseholdCertValid (c : HouseholdLedgerCert) : Bool :=
  c.income.isValid && c.expenditure.isValid &&
  decide (2026 ≤ c.year ∧ c.year ≤ 2077 ∧
          c.paidHoursWk ≤ 84 ∧
          0 < c.blocWelfareMult_x100 ∧ 0 < c.householdWelfareIdx ∧
          c.kAuditPersonalPct ≤ 100 ∧ c.legalPersonhoodLv ≤ 3 ∧
          0 < c.blocLaborShareBps ∧ c.blocLaborShareBps ≤ bpsScale ∧
          0 < c.blocComputeShareBps ∧ c.blocComputeShareBps ≤ bpsScale ∧
          0 < c.blocPopMillions ∧ 0 < c.blocRobotDensityPer10k)

/-- Semantic mathematical invariants certified by `checkHouseholdCertValid c = true`. -/
structure VerifiedHouseholdLedger (c : HouseholdLedgerCert) : Prop where
  horizon_ok      : 2026 ≤ c.year ∧ c.year ≤ 2077
  income_nonneg   : 0 ≤ c.income.wageLaborBps ∧ 0 ≤ c.income.skillOrAgentRentBps ∧
                    0 ≤ c.income.scwfGeorgistUbiBps ∧ 0 ≤ c.income.ubcComputeVoucherBps
  income_conserved : c.income.totalBps = bpsScale
  expend_nonneg   : 0 ≤ c.expenditure.housingPositionalBps ∧ 0 ≤ c.expenditure.foodEnergyBasicBps ∧
                    0 ≤ c.expenditure.healthCareEduBps ∧ 0 ≤ c.expenditure.digitalAgentOrSavingsBps
  expend_conserved : c.expenditure.totalBps = bpsScale
  ops_bounds_ok   : c.paidHoursWk ≤ 84 ∧ 0 < c.blocWelfareMult_x100 ∧ 0 < c.householdWelfareIdx ∧
                    c.kAuditPersonalPct ≤ 100 ∧ c.legalPersonhoodLv ≤ 3
  bloc_bounds_ok  : 0 < c.blocLaborShareBps ∧ c.blocLaborShareBps ≤ bpsScale ∧
                    0 < c.blocComputeShareBps ∧ c.blocComputeShareBps ≤ bpsScale ∧
                    0 < c.blocPopMillions ∧ 0 < c.blocRobotDensityPer10k

/-- **Soundness Theorem (`checkHouseholdCertValid_sound`)**:
    Kernel boolean evaluation `checkHouseholdCertValid c = true` entails exact 10,000-Bps
    household income & expenditure conservation and all operational/regional bounds. -/
theorem checkHouseholdCertValid_sound {c : HouseholdLedgerCert}
    (h : checkHouseholdCertValid c = true) : VerifiedHouseholdLedger c := by
  unfold checkHouseholdCertValid at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨hinc, hexp⟩, hy0, hy1, hhr, hbw, hhw, hka, hlp, hsl0, hsl1, hcs0, hcs1, hpop, hrob⟩
  have hi := IncomeLedger4.isValid_sound hinc
  have he := ExpenditureLedger4.isValid_sound hexp
  exact ⟨⟨hy0, hy1⟩,
         ⟨hi.1, hi.2.2.1, hi.2.2.2.2.1, hi.2.2.2.2.2.2.1⟩,
         hi.2.2.2.2.2.2.2.2.1,
         ⟨he.1, he.2.2.1, he.2.2.2.2.1, he.2.2.2.2.2.2.1⟩,
         he.2.2.2.2.2.2.2.2.1,
         ⟨hhr, hbw, hhw, hka, hlp⟩,
         ⟨hsl0, hsl1, hcs0, hcs1, hpop, hrob⟩⟩

/-- Strict monotonicity predicate on integer sequences. -/
def isStrictlyIncreasingInt : List Int → Bool
  | [] | [_] => true
  | a :: b :: rest => decide (a < b) && isStrictlyIncreasingInt (b :: rest)

/-! ============================================================================
    Section 2: 40 Main Bayesian-Mixture Household Snapshots (8 Personas × 5 Epochs)
               & 48 Pure-Regime Counterfactual Snapshots (`Pure R_S / R_L / R_E`)
    ============================================================================ -/

/-- P1 · 陈建国 (Chen Jianguo) — ② 东亚高密度机器人带 — 5 Bayesian-Mixture Snapshots. -/
def p1_2026 : HouseholdLedgerCert :=
  ⟨.P1, 2026, .Mixture, 32, .EastAsia, ⟨8623, 1053, 225, 99⟩, ⟨2446, 3062, 1638, 2854⟩, 48, 0, 100, 100, 78, .T1_KycGated, 0, .M5, .L1a, 5100, 1150, 1605, 480⟩
def p1_2035 : HouseholdLedgerCert :=
  ⟨.P1, 2035, .Mixture, 41, .EastAsia, ⟨4309, 4175, 934, 582⟩, ⟨2013, 2648, 1927, 3412⟩, 38, 3, 136, 141, 86, .T0_HardwarePoP, 1, .M5, .L1a, 4730, 1335, 1552, 886⟩
def p1_2050 : HouseholdLedgerCert :=
  ⟨.P1, 2050, .Mixture, 56, .EastAsia, ⟨1658, 5256, 1898, 1188⟩, ⟨2015, 2211, 2132, 3642⟩, 26, 7, 208, 218, 88, .T0_HardwarePoP, 2, .M5, .L1a, 3880, 1696, 1378, 3812⟩
def p1_2065 : HouseholdLedgerCert :=
  ⟨.P1, 2065, .Mixture, 71, .EastAsia, ⟨460, 4050, 3601, 1889⟩, ⟨2071, 1954, 2733, 3242⟩, 10, 10, 270, 278, 76, .T0_HardwarePoP, 2, .M5, .L1a, 3010, 1936, 1174, 8962⟩
def p1_2077 : HouseholdLedgerCert :=
  ⟨.P1, 2077, .Mixture, 83, .EastAsia, ⟨140, 3268, 4206, 2386⟩, ⟨2081, 1865, 3103, 2951⟩, 3, 12, 302, 311, 68, .T0_HardwarePoP, 2, .M5, .L1a, 2520, 2043, 1013, 12017⟩
/-- P2 · 马库斯·米勒 (Marcus Miller) — ① 北美算力-资本核心区 — 5 Bayesian-Mixture Snapshots. -/
def p2_2026 : HouseholdLedgerCert :=
  ⟨.P2, 2026, .Mixture, 30, .NorthAmerica, ⟨8429, 1304, 201, 66⟩, ⟨2799, 2503, 2199, 2499⟩, 46, 0, 100, 100, 80, .T1_KycGated, 0, .M5, .L1a, 5280, 7550, 382, 323⟩
def p2_2035 : HouseholdLedgerCert :=
  ⟨.P2, 2035, .Mixture, 39, .NorthAmerica, ⟨4628, 4406, 651, 315⟩, ⟨3202, 2197, 2150, 2451⟩, 52, 2, 126, 135, 88, .T0_HardwarePoP, 1, .M5, .L1a, 4900, 6573, 400, 478⟩
def p2_2050 : HouseholdLedgerCert :=
  ⟨.P2, 2050, .Mixture, 54, .NorthAmerica, ⟨1952, 5432, 1773, 843⟩, ⟨3676, 1880, 2087, 2357⟩, 32, 5, 179, 186, 91, .T0_HardwarePoP, 2, .M5, .L1a, 4080, 4626, 402, 1137⟩
def p2_2065 : HouseholdLedgerCert :=
  ⟨.P2, 2065, .Mixture, 69, .NorthAmerica, ⟨596, 5122, 3034, 1248⟩, ⟨3337, 1672, 2587, 2404⟩, 16, 6, 225, 231, 84, .T0_HardwarePoP, 2, .M5, .L1a, 3260, 3484, 390, 2185⟩
def p2_2077 : HouseholdLedgerCert :=
  ⟨.P2, 2077, .Mixture, 81, .NorthAmerica, ⟨205, 4219, 3871, 1705⟩, ⟨3376, 1554, 2837, 2233⟩, 6, 8, 248, 253, 74, .T0_HardwarePoP, 2, .M5, .L1a, 2820, 2987, 381, 2862⟩
/-- P3 · 普里娅·奈尔 (Priya Nair) — ④ 印太与东南亚人口-外包转型枢纽 — 5 Bayesian-Mixture Snapshots. -/
def p3_2026 : HouseholdLedgerCert :=
  ⟨.P3, 2026, .Mixture, 25, .IndoASEAN, ⟨8874, 852, 150, 124⟩, ⟨2661, 3587, 1602, 2150⟩, 48, 1, 100, 100, 55, .T1_KycGated, 0, .M5, .L1a, 4950, 380, 2650, 45⟩
def p3_2035 : HouseholdLedgerCert :=
  ⟨.P3, 2035, .Mixture, 34, .IndoASEAN, ⟨3138, 4850, 1227, 785⟩, ⟨2140, 3268, 1765, 2827⟩, 34, 6, 133, 128, 60, .T1_KycGated, 1, .M5, .L1a, 4780, 474, 2846, 80⟩
def p3_2050 : HouseholdLedgerCert :=
  ⟨.P3, 2050, .Mixture, 49, .IndoASEAN, ⟨1349, 4845, 2245, 1561⟩, ⟨2290, 2738, 1761, 3211⟩, 28, 11, 201, 205, 58, .T1_KycGated, 2, .M5, .L1a, 4250, 650, 2972, 317⟩
def p3_2065 : HouseholdLedgerCert :=
  ⟨.P3, 2065, .Mixture, 64, .IndoASEAN, ⟨525, 4534, 2962, 1979⟩, ⟨2356, 2367, 1914, 3363⟩, 20, 15, 259, 267, 54, .T1_KycGated, 2, .M5, .L1a, 3640, 753, 2940, 715⟩
def p3_2077 : HouseholdLedgerCert :=
  ⟨.P3, 2077, .Mixture, 76, .IndoASEAN, ⟨244, 3954, 3464, 2338⟩, ⟨2397, 2203, 2145, 3255⟩, 10, 18, 289, 294, 50, .T1_KycGated, 2, .M5, .L1a, 3340, 801, 2841, 932⟩
/-- P4 · 汉娜·韦伯 (Dr. Hannah Weber) — ③ 欧洲高管制银发稳态区 — 5 Bayesian-Mixture Snapshots. -/
def p4_2026 : HouseholdLedgerCert :=
  ⟨.P4, 2026, .Mixture, 34, .Europe, ⟨8028, 1605, 301, 66⟩, ⟨2624, 2142, 2319, 2915⟩, 52, 0, 100, 100, 84, .T0_HardwarePoP, 0, .M5, .L1a, 5540, 520, 532, 295⟩
def p4_2035 : HouseholdLedgerCert :=
  ⟨.P4, 2035, .Mixture, 43, .Europe, ⟨6031, 2851, 820, 298⟩, ⟨2837, 2054, 2504, 2605⟩, 44, 1, 114, 119, 85, .T0_HardwarePoP, 1, .M5, .L1a, 5300, 487, 526, 430⟩
def p4_2050 : HouseholdLedgerCert :=
  ⟨.P4, 2050, .Mixture, 58, .Europe, ⟨3551, 4022, 1801, 626⟩, ⟨3397, 1793, 2569, 2241⟩, 36, 2, 143, 150, 83, .T0_HardwarePoP, 1, .M5, .L1a, 4760, 421, 492, 1111⟩
def p4_2065 : HouseholdLedgerCert :=
  ⟨.P4, 2065, .Mixture, 73, .Europe, ⟨1688, 4470, 2957, 885⟩, ⟨3793, 1553, 2742, 1912⟩, 22, 3, 168, 178, 78, .T0_HardwarePoP, 1, .M5, .L1a, 4280, 382, 449, 2246⟩
def p4_2077 : HouseholdLedgerCert :=
  ⟨.P4, 2077, .Mixture, 85, .Europe, ⟨949, 4519, 3500, 1032⟩, ⟨4002, 1422, 2906, 1670⟩, 10, 3, 181, 192, 72, .T0_HardwarePoP, 1, .M5, .L1a, 4130, 365, 415, 2853⟩
/-- P5 · 佐藤健太 (Sato Kenta) — ② 东亚高密度机器人带 — 5 Bayesian-Mixture Snapshots. -/
def p5_2026 : HouseholdLedgerCert :=
  ⟨.P5, 2026, .Mixture, 22, .EastAsia, ⟨8576, 399, 698, 327⟩, ⟨3285, 2834, 1404, 2477⟩, 36, 1, 100, 100, 58, .T2_UnsignedWilds, 0, .M4, .L1a, 5100, 1150, 1605, 480⟩
def p5_2035 : HouseholdLedgerCert :=
  ⟨.P5, 2035, .Mixture, 31, .EastAsia, ⟨3750, 529, 3590, 2131⟩, ⟨3819, 2523, 1437, 2221⟩, 20, 3, 136, 125, 34, .T2_UnsignedWilds, 1, .M4, .L1a, 4730, 1335, 1552, 886⟩
def p5_2050 : HouseholdLedgerCert :=
  ⟨.P5, 2050, .Mixture, 46, .EastAsia, ⟨222, 176, 5699, 3903⟩, ⟨5300, 1737, 1101, 1862⟩, 2, 4, 208, 179, 14, .T2_UnsignedWilds, 1, .M4, .L1a, 3880, 1696, 1378, 3812⟩
def p5_2065 : HouseholdLedgerCert :=
  ⟨.P5, 2065, .Mixture, 61, .EastAsia, ⟨1128, 3823, 3450, 1599⟩, ⟨2015, 2166, 2443, 3376⟩, 24, 2, 270, 254, 52, .T1_KycGated, 1, .M5, .L1a, 3010, 1936, 1174, 8962⟩
def p5_2077 : HouseholdLedgerCert :=
  ⟨.P5, 2077, .Mixture, 73, .EastAsia, ⟨518, 3706, 3848, 1928⟩, ⟨1904, 1999, 2897, 3200⟩, 16, 3, 302, 287, 56, .T1_KycGated, 1, .M5, .L1a, 2520, 2043, 1013, 12017⟩
/-- P6 · 阿米娜·奥蒂诺 (Amina Otieno) — ⑤ 非洲-中东-拉美资源与青春人口带 — 5 Bayesian-Mixture Snapshots. -/
def p6_2026 : HouseholdLedgerCert :=
  ⟨.P6, 2026, .Mixture, 28, .AfricaMENALatAm, ⟨7219, 2507, 150, 124⟩, ⟨2221, 3994, 1816, 1969⟩, 56, 0, 100, 100, 68, .T1_KycGated, 0, .M5, .L1a, 4750, 320, 3085, 18⟩
def p6_2035 : HouseholdLedgerCert :=
  ⟨.P6, 2035, .Mixture, 37, .AfricaMENALatAm, ⟨4524, 3899, 989, 588⟩, ⟨2139, 3574, 1860, 2427⟩, 45, 4, 129, 130, 64, .T1_KycGated, 1, .M5, .L1a, 4730, 471, 3493, 31⟩
def p6_2050 : HouseholdLedgerCert :=
  ⟨.P6, 2050, .Mixture, 52, .AfricaMENALatAm, ⟨1899, 4723, 2105, 1273⟩, ⟨2183, 2947, 1744, 3126⟩, 32, 12, 186, 192, 58, .T1_KycGated, 2, .M5, .L1a, 4420, 760, 3973, 113⟩
def p6_2065 : HouseholdLedgerCert :=
  ⟨.P6, 2065, .Mixture, 67, .AfricaMENALatAm, ⟨786, 4857, 2723, 1634⟩, ⟨2191, 2503, 1816, 3490⟩, 22, 19, 236, 243, 55, .T1_KycGated, 2, .M5, .L1a, 3990, 928, 4318, 243⟩
def p6_2077 : HouseholdLedgerCert :=
  ⟨.P6, 2077, .Mixture, 79, .AfricaMENALatAm, ⟨399, 4540, 3084, 1977⟩, ⟨2216, 2365, 2013, 3406⟩, 12, 24, 262, 270, 52, .T1_KycGated, 2, .M5, .L1a, 3820, 1004, 4560, 312⟩
/-- P7 · 埃里克·索尔贝格 (Erik Solberg) — ③ 北欧冷源带 → ⑥ 非领土协议城邦与冷源飞地 — 5 Bayesian-Mixture Snapshots. -/
def p7_2026 : HouseholdLedgerCert :=
  ⟨.P7, 2026, .Mixture, 26, .Europe, ⟨5801, 3801, 275, 123⟩, ⟨2699, 2288, 1379, 3634⟩, 42, 2, 100, 100, 65, .T0_HardwarePoP, 0, .M3, .L1a, 5540, 520, 532, 295⟩
def p7_2035 : HouseholdLedgerCert :=
  ⟨.P7, 2035, .Mixture, 35, .NonTerritorialEnclaves, ⟨2076, 6147, 1107, 670⟩, ⟨2312, 1876, 1502, 4310⟩, 34, 45, 148, 154, 48, .T0_HardwarePoP, 2, .M3, .L1a, 4270, 676, 43, 824⟩
def p7_2050 : HouseholdLedgerCert :=
  ⟨.P7, 2050, .Mixture, 50, .NonTerritorialEnclaves, ⟨466, 6470, 1842, 1222⟩, ⟨2173, 1377, 1437, 5013⟩, 24, 650, 244, 256, 32, .T0_HardwarePoP, 3, .M3, .L3a, 3420, 1861, 142, 3345⟩
def p7_2065 : HouseholdLedgerCert :=
  ⟨.P7, 2065, .Mixture, 65, .NonTerritorialEnclaves, ⟨94, 6626, 1833, 1447⟩, ⟨1978, 1044, 1396, 5582⟩, 18, 4200, 327, 343, 24, .T0_HardwarePoP, 3, .M3, .L3a, 2380, 2525, 326, 7324⟩
def p7_2077 : HouseholdLedgerCert :=
  ⟨.P7, 2077, .Mixture, 77, .NonTerritorialEnclaves, ⟨31, 6578, 1790, 1601⟩, ⟨1942, 940, 1453, 5665⟩, 14, 12800, 369, 388, 21, .T0_HardwarePoP, 3, .M3, .L3a, 1710, 2807, 555, 9776⟩
/-- P8 · 米莉亚姆·科瓦尔斯基 (Miriam Kowalski) — ①/⑥ 内嵌 ④A Ordnung 自然人契约保护区（L1b 摇篮反转新生代） — 5 Bayesian-Mixture Snapshots. -/
def p8_2026 : HouseholdLedgerCert :=
  ⟨.P8, 2026, .Mixture, -23, .NorthAmerica, ⟨7371, 2440, 140, 49⟩, ⟨2319, 2725, 2335, 2621⟩, 44, 0, 100, 100, 88, .T1_KycGated, 0, .M1, .L1b, 5280, 7550, 382, 323⟩
def p8_2035 : HouseholdLedgerCert :=
  ⟨.P8, 2035, .Mixture, -14, .NorthAmerica, ⟨2225, 7775, 0, 0⟩, ⟨1505, 2887, 2433, 3175⟩, 40, 0, 126, 121, 91, .T0_HardwarePoP, 0, .M1, .L1b, 4900, 6573, 400, 478⟩
def p8_2050 : HouseholdLedgerCert :=
  ⟨.P8, 2050, .Mixture, 1, .NorthAmerica, ⟨1866, 8134, 0, 0⟩, ⟨1436, 2812, 2427, 3325⟩, 38, 0, 179, 170, 93, .T0_HardwarePoP, 0, .M1, .L1b, 4080, 4626, 402, 1137⟩
def p8_2065 : HouseholdLedgerCert :=
  ⟨.P8, 2065, .Mixture, 16, .NorthAmerica, ⟨1512, 8488, 0, 0⟩, ⟨1360, 2561, 2429, 3650⟩, 28, 0, 225, 211, 95, .T0_HardwarePoP, 0, .M1, .L1b, 3260, 3484, 390, 2185⟩
def p8_2077 : HouseholdLedgerCert :=
  ⟨.P8, 2077, .Mixture, 28, .NorthAmerica, ⟨1248, 8752, 0, 0⟩, ⟨1275, 2392, 2427, 3906⟩, 36, 0, 248, 233, 96, .T0_HardwarePoP, 0, .M1, .L1b, 2820, 2987, 381, 2862⟩

def p1Timeline : List HouseholdLedgerCert := [p1_2026, p1_2035, p1_2050, p1_2065, p1_2077]
def p2Timeline : List HouseholdLedgerCert := [p2_2026, p2_2035, p2_2050, p2_2065, p2_2077]
def p3Timeline : List HouseholdLedgerCert := [p3_2026, p3_2035, p3_2050, p3_2065, p3_2077]
def p4Timeline : List HouseholdLedgerCert := [p4_2026, p4_2035, p4_2050, p4_2065, p4_2077]
def p5Timeline : List HouseholdLedgerCert := [p5_2026, p5_2035, p5_2050, p5_2065, p5_2077]
def p6Timeline : List HouseholdLedgerCert := [p6_2026, p6_2035, p6_2050, p6_2065, p6_2077]
def p7Timeline : List HouseholdLedgerCert := [p7_2026, p7_2035, p7_2050, p7_2065, p7_2077]
def p8Timeline : List HouseholdLedgerCert := [p8_2026, p8_2035, p8_2050, p8_2065, p8_2077]

/-- Complete 40-snapshot Bayesian-Mixture micro-household matrix (`8 personas × 5 epochs`). -/
def allMixture40 : List HouseholdLedgerCert := [
  p1_2026, p1_2035, p1_2050, p1_2065, p1_2077,
  p2_2026, p2_2035, p2_2050, p2_2065, p2_2077,
  p3_2026, p3_2035, p3_2050, p3_2065, p3_2077,
  p4_2026, p4_2035, p4_2050, p4_2065, p4_2077,
  p5_2026, p5_2035, p5_2050, p5_2065, p5_2077,
  p6_2026, p6_2035, p6_2050, p6_2065, p6_2077,
  p7_2026, p7_2035, p7_2050, p7_2065, p7_2077,
  p8_2026, p8_2035, p8_2050, p8_2065, p8_2077
]

/-- P1 · 陈建国 (Chen Jianguo) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p1_2035_rs : HouseholdLedgerCert :=
  ⟨.P1, 2035, .PureRS, 41, .EastAsia, ⟨4554, 4280, 717, 449⟩, ⟨2014, 2669, 1938, 3379⟩, 38, 3, 133, 138, 91, .T0_HardwarePoP, 1, .M5, .L1a, 4790, 1335, 1553, 720⟩
def p1_2035_rl : HouseholdLedgerCert :=
  ⟨.P1, 2035, .PureRL, 41, .EastAsia, ⟨4363, 4156, 909, 572⟩, ⟨2004, 2660, 1931, 3405⟩, 38, 3, 133, 138, 86, .T0_HardwarePoP, 1, .M5, .L1a, 4770, 1363, 1552, 886⟩
def p1_2035_re : HouseholdLedgerCert :=
  ⟨.P1, 2035, .PureRE, 41, .EastAsia, ⟨3667, 3893, 1524, 916⟩, ⟨2032, 2585, 1899, 3484⟩, 36, 4, 148, 157, 82, .T0_HardwarePoP, 1, .M5, .L1a, 4570, 1316, 1551, 1163⟩
def p1_2077_rs : HouseholdLedgerCert :=
  ⟨.P1, 2077, .PureRS, 83, .EastAsia, ⟨525, 4728, 3509, 1238⟩, ⟨1919, 2113, 3313, 2655⟩, 4, 6, 200, 206, 73, .T0_HardwarePoP, 2, .M5, .L1a, 3990, 2012, 1012, 4255⟩
def p1_2077_rl : HouseholdLedgerCert :=
  ⟨.P1, 2077, .PureRL, 83, .EastAsia, ⟨171, 3387, 4233, 2209⟩, ⟨2075, 1841, 3115, 2969⟩, 3, 10, 322, 331, 68, .T0_HardwarePoP, 2, .M5, .L1a, 2780, 2140, 1004, 9209⟩
def p1_2077_re : HouseholdLedgerCert :=
  ⟨.P1, 2077, .PureRE, 83, .EastAsia, ⟨43, 2321, 4216, 3420⟩, ⟨2189, 1796, 2948, 3067⟩, 2, 13, 369, 388, 64, .T0_HardwarePoP, 2, .M5, .L1a, 1650, 1925, 1006, 13829⟩
/-- P2 · 马库斯·米勒 (Marcus Miller) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p2_2035_rs : HouseholdLedgerCert :=
  ⟨.P2, 2035, .PureRS, 39, .NorthAmerica, ⟨4789, 4477, 494, 240⟩, ⟨3199, 2211, 2160, 2430⟩, 53, 2, 124, 133, 93, .T0_HardwarePoP, 1, .M5, .L1a, 4940, 6578, 400, 406⟩
def p2_2035_rl : HouseholdLedgerCert :=
  ⟨.P2, 2035, .PureRL, 39, .NorthAmerica, ⟨4666, 4390, 634, 310⟩, ⟨3173, 2212, 2160, 2455⟩, 52, 2, 124, 133, 88, .T0_HardwarePoP, 1, .M5, .L1a, 4930, 6572, 400, 480⟩
def p2_2035_re : HouseholdLedgerCert :=
  ⟨.P2, 2035, .PureRE, 39, .NorthAmerica, ⟨4147, 4240, 1099, 514⟩, ⟨3263, 2144, 2109, 2484⟩, 49, 2, 135, 142, 84, .T0_HardwarePoP, 1, .M5, .L1a, 4750, 6570, 401, 598⟩
def p2_2077_rs : HouseholdLedgerCert :=
  ⟨.P2, 2077, .PureRS, 81, .NorthAmerica, ⟨650, 5600, 2936, 814⟩, ⟨2899, 1821, 3194, 2086⟩, 7, 5, 173, 177, 79, .T0_HardwarePoP, 2, .M5, .L1a, 4260, 3027, 380, 1378⟩
def p2_2077_rl : HouseholdLedgerCert :=
  ⟨.P2, 2077, .PureRL, 81, .NorthAmerica, ⟨244, 4325, 3864, 1567⟩, ⟨3326, 1546, 2868, 2260⟩, 6, 7, 262, 268, 74, .T0_HardwarePoP, 2, .M5, .L1a, 3070, 2994, 377, 2520⟩
def p2_2077_re : HouseholdLedgerCert :=
  ⟨.P2, 2077, .PureRE, 81, .NorthAmerica, ⟨76, 3204, 4130, 2590⟩, ⟨3709, 1456, 2588, 2247⟩, 4, 9, 297, 297, 70, .T0_HardwarePoP, 2, .M5, .L1a, 1990, 2963, 378, 3437⟩
/-- P3 · 普里娅·奈尔 (Priya Nair) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p3_2035_rs : HouseholdLedgerCert :=
  ⟨.P3, 2035, .PureRS, 34, .IndoASEAN, ⟨3427, 4972, 975, 626⟩, ⟨2145, 3300, 1779, 2776⟩, 34, 5, 130, 125, 65, .T1_KycGated, 1, .M5, .L1a, 4820, 476, 2846, 63⟩
def p3_2035_rl : HouseholdLedgerCert :=
  ⟨.P3, 2035, .PureRL, 34, .IndoASEAN, ⟨3186, 4842, 1198, 774⟩, ⟨2127, 3281, 1769, 2823⟩, 34, 6, 131, 126, 60, .T1_KycGated, 1, .M5, .L1a, 4810, 473, 2845, 80⟩
def p3_2035_re : HouseholdLedgerCert :=
  ⟨.P3, 2035, .PureRE, 34, .IndoASEAN, ⟨2451, 4513, 1878, 1158⟩, ⟨2154, 3182, 1732, 2932⟩, 32, 7, 145, 142, 56, .T1_KycGated, 1, .M5, .L1a, 4630, 472, 2846, 111⟩
def p3_2077_rs : HouseholdLedgerCert :=
  ⟨.P3, 2077, .PureRS, 76, .IndoASEAN, ⟨962, 4640, 3049, 1349⟩, ⟨2227, 2609, 2433, 2731⟩, 12, 9, 193, 197, 55, .T1_KycGated, 2, .M5, .L1a, 4780, 814, 2828, 294⟩
def p3_2077_rl : HouseholdLedgerCert :=
  ⟨.P3, 2077, .PureRL, 76, .IndoASEAN, ⟨294, 4044, 3490, 2172⟩, ⟨2379, 2190, 2162, 3269⟩, 11, 15, 307, 313, 50, .T1_KycGated, 2, .M5, .L1a, 3590, 805, 2817, 692⟩
def p3_2077_re : HouseholdLedgerCert :=
  ⟨.P3, 2077, .PureRE, 76, .IndoASEAN, ⟨80, 3164, 3469, 3287⟩, ⟨2523, 2051, 1966, 3460⟩, 7, 20, 351, 365, 46, .T1_KycGated, 2, .M5, .L1a, 2510, 793, 2830, 1110⟩
/-- P4 · 汉娜·韦伯 (Dr. Hannah Weber) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p4_2035_rs : HouseholdLedgerCert :=
  ⟨.P4, 2035, .PureRS, 43, .Europe, ⟨6245, 2903, 624, 228⟩, ⟨2835, 2062, 2512, 2591⟩, 44, 1, 113, 121, 90, .T0_HardwarePoP, 1, .M5, .L1a, 5340, 488, 526, 367⟩
def p4_2035_rl : HouseholdLedgerCert :=
  ⟨.P4, 2035, .PureRL, 43, .Europe, ⟨6073, 2832, 801, 294⟩, ⟨2816, 2063, 2513, 2608⟩, 44, 1, 113, 118, 85, .T0_HardwarePoP, 1, .M5, .L1a, 5330, 487, 526, 431⟩
def p4_2035_re : HouseholdLedgerCert :=
  ⟨.P4, 2035, .PureRE, 43, .Europe, ⟨5414, 2736, 1370, 480⟩, ⟨2881, 2022, 2473, 2624⟩, 42, 1, 119, 122, 81, .T0_HardwarePoP, 1, .M5, .L1a, 5150, 486, 526, 532⟩
def p4_2077_rs : HouseholdLedgerCert :=
  ⟨.P4, 2077, .PureRS, 85, .Europe, ⟨2091, 4874, 2571, 464⟩, ⟨3312, 1665, 3323, 1700⟩, 12, 2, 140, 153, 77, .T0_HardwarePoP, 1, .M5, .L1a, 5560, 372, 413, 1434⟩
def p4_2077_rl : HouseholdLedgerCert :=
  ⟨.P4, 2077, .PureRL, 85, .Europe, ⟨1061, 4505, 3488, 946⟩, ⟨3922, 1427, 2951, 1700⟩, 11, 3, 189, 200, 72, .T0_HardwarePoP, 1, .M5, .L1a, 4370, 366, 411, 2537⟩
def p4_2077_re : HouseholdLedgerCert :=
  ⟨.P4, 2077, .PureRE, 85, .Europe, ⟨500, 3996, 3865, 1639⟩, ⟨4478, 1310, 2612, 1600⟩, 7, 3, 208, 216, 68, .T0_HardwarePoP, 1, .M5, .L1a, 3280, 359, 413, 3455⟩
/-- P5 · 佐藤健太 (Sato Kenta) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p5_2035_rs : HouseholdLedgerCert :=
  ⟨.P5, 2035, .PureRS, 31, .EastAsia, ⟨5611, 473, 2471, 1445⟩, ⟨3818, 2544, 1446, 2192⟩, 20, 3, 133, 126, 39, .T2_UnsignedWilds, 1, .M4, .L1a, 4790, 1335, 1553, 720⟩
def p5_2035_rl : HouseholdLedgerCert :=
  ⟨.P5, 2035, .PureRL, 31, .EastAsia, ⟨3816, 532, 3535, 2117⟩, ⟨3784, 2544, 1446, 2226⟩, 20, 3, 133, 122, 34, .T2_UnsignedWilds, 1, .M4, .L1a, 4770, 1363, 1552, 886⟩
def p5_2035_re : HouseholdLedgerCert :=
  ⟨.P5, 2035, .PureRE, 31, .EastAsia, ⟨1665, 436, 4976, 2923⟩, ⟨3889, 2441, 1402, 2268⟩, 19, 4, 148, 139, 30, .T2_UnsignedWilds, 1, .M4, .L1a, 4570, 1316, 1551, 1163⟩
def p5_2077_rs : HouseholdLedgerCert :=
  ⟨.P5, 2077, .PureRS, 73, .EastAsia, ⟨1567, 4566, 2902, 965⟩, ⟨1749, 2237, 3058, 2956⟩, 28, 2, 200, 196, 61, .T1_KycGated, 1, .M5, .L1a, 3990, 2012, 1012, 4255⟩
def p5_2077_rl : HouseholdLedgerCert :=
  ⟨.P5, 2077, .PureRL, 73, .EastAsia, ⟨614, 3745, 3858, 1783⟩, ⟨1900, 1974, 2903, 3223⟩, 17, 3, 322, 305, 56, .T1_KycGated, 1, .M5, .L1a, 2780, 2140, 1004, 9209⟩
def p5_2077_re : HouseholdLedgerCert :=
  ⟨.P5, 2077, .PureRE, 73, .EastAsia, ⟨198, 2966, 4019, 2817⟩, ⟨2007, 1920, 2780, 3293⟩, 11, 3, 369, 358, 52, .T1_KycGated, 1, .M5, .L1a, 1650, 1925, 1006, 13829⟩
/-- P6 · 阿米娜·奥蒂诺 (Amina Otieno) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p6_2035_rs : HouseholdLedgerCert :=
  ⟨.P6, 2035, .PureRS, 37, .AfricaMENALatAm, ⟨4822, 3945, 772, 461⟩, ⟨2145, 3604, 1873, 2378⟩, 45, 3, 126, 127, 69, .T1_KycGated, 1, .M5, .L1a, 4760, 474, 3492, 24⟩
def p6_2035_rl : HouseholdLedgerCert :=
  ⟨.P6, 2035, .PureRL, 37, .AfricaMENALatAm, ⟨4568, 3889, 964, 579⟩, ⟨2126, 3587, 1863, 2424⟩, 45, 4, 126, 128, 64, .T1_KycGated, 1, .M5, .L1a, 4760, 470, 3492, 31⟩
def p6_2035_re : HouseholdLedgerCert :=
  ⟨.P6, 2035, .PureRE, 37, .AfricaMENALatAm, ⟨3791, 3736, 1572, 901⟩, ⟨2156, 3490, 1827, 2527⟩, 43, 5, 139, 143, 60, .T1_KycGated, 1, .M5, .L1a, 4580, 469, 3494, 42⟩
def p6_2077_rs : HouseholdLedgerCert :=
  ⟨.P6, 2077, .PureRS, 79, .AfricaMENALatAm, ⟨1343, 4913, 2603, 1141⟩, ⟨2090, 2823, 2336, 2751⟩, 15, 12, 180, 185, 57, .T1_KycGated, 2, .M5, .L1a, 5250, 1022, 4532, 106⟩
def p6_2077_rl : HouseholdLedgerCert :=
  ⟨.P6, 2077, .PureRL, 79, .AfricaMENALatAm, ⟨465, 4620, 3087, 1828⟩, ⟨2199, 2357, 2030, 3414⟩, 13, 20, 277, 286, 52, .T1_KycGated, 2, .M5, .L1a, 4070, 1009, 4522, 236⟩
def p6_2077_re : HouseholdLedgerCert :=
  ⟨.P6, 2077, .PureRE, 79, .AfricaMENALatAm, ⟨163, 3792, 3202, 2843⟩, ⟨2319, 2193, 1822, 3666⟩, 8, 27, 315, 331, 48, .T1_KycGated, 2, .M5, .L1a, 2980, 994, 4549, 369⟩
/-- P7 · 埃里克·索尔贝格 (Erik Solberg) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p7_2035_rs : HouseholdLedgerCert :=
  ⟨.P7, 2035, .PureRS, 35, .NonTerritorialEnclaves, ⟨2294, 6273, 891, 542⟩, ⟨2340, 1917, 1530, 4213⟩, 34, 19, 144, 145, 53, .T0_HardwarePoP, 2, .M3, .L1a, 4300, 663, 41, 648⟩
def p7_2035_rl : HouseholdLedgerCert :=
  ⟨.P7, 2035, .PureRL, 35, .NonTerritorialEnclaves, ⟨2109, 6146, 1083, 662⟩, ⟨2298, 1889, 1508, 4305⟩, 34, 45, 144, 150, 48, .T0_HardwarePoP, 2, .M3, .L1a, 4300, 653, 44, 824⟩
def p7_2035_re : HouseholdLedgerCert :=
  ⟨.P7, 2035, .PureRE, 35, .NonTerritorialEnclaves, ⟨1601, 5767, 1661, 971⟩, ⟨2286, 1778, 1441, 4495⟩, 32, 104, 164, 181, 44, .T0_HardwarePoP, 2, .M3, .L1a, 4120, 726, 44, 1131⟩
def p7_2077_rs : HouseholdLedgerCert :=
  ⟨.P7, 2077, .PureRS, 77, .NonTerritorialEnclaves, ⟨198, 7311, 1453, 1038⟩, ⟨2089, 1311, 1918, 4682⟩, 17, 1400, 233, 238, 26, .T0_HardwarePoP, 3, .M3, .L3a, 3140, 2754, 384, 2929⟩
def p7_2077_rl : HouseholdLedgerCert :=
  ⟨.P7, 2077, .PureRL, 77, .NonTerritorialEnclaves, ⟨41, 6691, 1785, 1483⟩, ⟨1934, 929, 1467, 5670⟩, 15, 10479, 395, 415, 21, .T0_HardwarePoP, 3, .M3, .L3a, 1960, 2688, 618, 7145⟩
def p7_2077_re : HouseholdLedgerCert :=
  ⟨.P7, 2077, .PureRE, 77, .NonTerritorialEnclaves, ⟨6, 5699, 1965, 2330⟩, ⟨1917, 843, 1247, 5993⟩, 10, 20434, 459, 510, 17, .T0_HardwarePoP, 3, .M3, .L3a, 880, 2959, 622, 11428⟩
/-- P8 · 米莉亚姆·科瓦尔斯基 (Miriam Kowalski) — Pure-Regime Counterfactuals (2035 & 2077). -/
def p8_2035_rs : HouseholdLedgerCert :=
  ⟨.P8, 2035, .PureRS, -14, .NorthAmerica, ⟨2233, 7767, 0, 0⟩, ⟨1506, 2897, 2440, 3157⟩, 42, 0, 124, 119, 91, .T0_HardwarePoP, 0, .M1, .L1b, 4940, 6578, 400, 406⟩
def p8_2035_rl : HouseholdLedgerCert :=
  ⟨.P8, 2035, .PureRL, -14, .NorthAmerica, ⟨2231, 7769, 0, 0⟩, ⟨1504, 2897, 2438, 3161⟩, 40, 0, 124, 119, 91, .T0_HardwarePoP, 0, .M1, .L1b, 4930, 6572, 400, 480⟩
def p8_2035_re : HouseholdLedgerCert :=
  ⟨.P8, 2035, .PureRE, -14, .NorthAmerica, ⟨2191, 7809, 0, 0⟩, ⟨1501, 2844, 2402, 3253⟩, 38, 0, 135, 132, 91, .T0_HardwarePoP, 0, .M1, .L1b, 4750, 6570, 401, 598⟩
def p8_2077_rs : HouseholdLedgerCert :=
  ⟨.P8, 2077, .PureRS, 28, .NorthAmerica, ⟨1455, 8545, 0, 0⟩, ⟨1251, 2570, 2600, 3579⟩, 38, 0, 173, 163, 96, .T0_HardwarePoP, 0, .M1, .L1b, 4260, 3027, 380, 1378⟩
def p8_2077_rl : HouseholdLedgerCert :=
  ⟨.P8, 2077, .PureRL, 28, .NorthAmerica, ⟨1280, 8720, 0, 0⟩, ⟨1280, 2384, 2439, 3897⟩, 36, 0, 262, 247, 96, .T0_HardwarePoP, 0, .M1, .L1b, 3070, 2994, 377, 2520⟩
def p8_2077_re : HouseholdLedgerCert :=
  ⟨.P8, 2077, .PureRE, 28, .NorthAmerica, ⟨1133, 8867, 0, 0⟩, ⟨1286, 2356, 2308, 4050⟩, 34, 0, 297, 285, 96, .T0_HardwarePoP, 0, .M1, .L1b, 1990, 2963, 378, 3437⟩

/-- Complete 48-snapshot Pure-Regime counterfactual matrix (`8 personas × 2 epochs × 3 pure regimes`). -/
def allCounterfactual48 : List HouseholdLedgerCert := [
  p1_2035_rs, p1_2035_rl, p1_2035_re, p1_2077_rs, p1_2077_rl, p1_2077_re,
  p2_2035_rs, p2_2035_rl, p2_2035_re, p2_2077_rs, p2_2077_rl, p2_2077_re,
  p3_2035_rs, p3_2035_rl, p3_2035_re, p3_2077_rs, p3_2077_rl, p3_2077_re,
  p4_2035_rs, p4_2035_rl, p4_2035_re, p4_2077_rs, p4_2077_rl, p4_2077_re,
  p5_2035_rs, p5_2035_rl, p5_2035_re, p5_2077_rs, p5_2077_rl, p5_2077_re,
  p6_2035_rs, p6_2035_rl, p6_2035_re, p6_2077_rs, p6_2077_rl, p6_2077_re,
  p7_2035_rs, p7_2035_rl, p7_2035_re, p7_2077_rs, p7_2077_rl, p7_2077_re,
  p8_2035_rs, p8_2035_rl, p8_2035_re, p8_2077_rs, p8_2077_rl, p8_2077_re
]

/-- Paired 2077 `(Pure R_S, Pure R_L, Pure R_E)` counterfactual triples across all 8 personas. -/
def all2077CounterfactualTriples : List (HouseholdLedgerCert × HouseholdLedgerCert × HouseholdLedgerCert) := [
  (p1_2077_rs, p1_2077_rl, p1_2077_re),
  (p2_2077_rs, p2_2077_rl, p2_2077_re),
  (p3_2077_rs, p3_2077_rl, p3_2077_re),
  (p4_2077_rs, p4_2077_rl, p4_2077_re),
  (p5_2077_rs, p5_2077_rl, p5_2077_re),
  (p6_2077_rs, p6_2077_rl, p6_2077_re),
  (p7_2077_rs, p7_2077_rl, p7_2077_re),
  (p8_2077_rs, p8_2077_rl, p8_2077_re)
]

/-- Calibrated 2077 `④A` *Ordnung* Covenant Sanctuary witness instantiating `TripartiteGame.SanctuarySystem`
     directly with Miriam Kowalski's (`P8`) 2077 household autonomy + archival royalty ledger (`8752 ≥ 6094`). -/
def miriamOrdnungSanctuary2077 : SanctuarySystem :=
  { rEffBps       := 20183
    rFBpsYr       := 391
    vExprop       := 1200
    cEnforce      := 950
    vUniqPV       := 800
    cCov          := 300
    expDeterrence := 600
    cInfiltrate   := 1800
    extGainLeaked := 450
    cEnhPlusOrd   := 1100
    yAutBps       := 6252
    yRoyBps       := 2500
    ySubBps       := 6094
    epsSpillBpsYr := 60 }

/-! ============================================================================
    Section 3: Machine-Checked Core Micro-Historical Theorems
    ============================================================================ -/

private theorem allMixture40_valid_bool :
    allMixture40.all checkHouseholdCertValid = true := by decide

private theorem allCounterfactual48_valid_bool :
    allCounterfactual48.all checkHouseholdCertValid = true := by decide

/-- **Core Micro-History Theorem 1 (`all_eight_personas_budget_conservation`)**:
    All 8 personas × 5 cross-sections (`40` Bayesian-mixture income ledgers + `40` expenditure ledgers),
    as well as all `48` pure-regime counterfactual snapshots (`2035` & `2077` under `Pure R_S / R_L / R_E`),
    satisfy strict non-negativity and exact `10,000 Bps` budget conservation (`totalBps = 10000`). -/
theorem all_eight_personas_budget_conservation :
    allMixture40.length = 40 ∧
    (∀ c ∈ allMixture40,
      VerifiedHouseholdLedger c ∧
      c.income.totalBps = bpsScale ∧
      c.expenditure.totalBps = bpsScale) ∧
    allCounterfactual48.length = 48 ∧
    (∀ c ∈ allCounterfactual48,
      VerifiedHouseholdLedger c ∧
      c.income.totalBps = bpsScale ∧
      c.expenditure.totalBps = bpsScale) := by
  refine ⟨by decide, fun c hc => ?_, by decide, fun c hc => ?_⟩
  · have hv := checkHouseholdCertValid_sound (List.all_eq_true.mp allMixture40_valid_bool c hc)
    exact ⟨hv, hv.income_conserved, hv.expend_conserved⟩
  · have hv := checkHouseholdCertValid_sound (List.all_eq_true.mp allCounterfactual48_valid_bool c hc)
    exact ⟨hv, hv.income_conserved, hv.expend_conserved⟩

/-- **Core Micro-History Theorem 2 (`real_welfare_six_bloc_strict_ordering_2077`)**:
    In 2077, regional `B2` real service welfare multipliers (`1.00x = 100`) and persona household
    purchasing-power welfare indices strictly order across all six civilizational blocs:
    `Enclaves (P7: 369) > EastAsia (P1: 302) > IndoASEAN (P3: 289) > AfricaMENALatAm (P6: 262) > NorthAmerica (P2: 248) > Europe (P4: 181)`,
    with regulated Europe falling strictly below half of deregulated Protocol Enclaves (`2 × 181 < 369`). -/
theorem real_welfare_six_bloc_strict_ordering_2077 :
    p7_2077.blocWelfareMult_x100 = 369 ∧
    p1_2077.blocWelfareMult_x100 = 302 ∧
    p3_2077.blocWelfareMult_x100 = 289 ∧
    p6_2077.blocWelfareMult_x100 = 262 ∧
    p2_2077.blocWelfareMult_x100 = 248 ∧
    p4_2077.blocWelfareMult_x100 = 181 ∧
    p4_2077.blocWelfareMult_x100 < p2_2077.blocWelfareMult_x100 ∧
    p2_2077.blocWelfareMult_x100 < p6_2077.blocWelfareMult_x100 ∧
    p6_2077.blocWelfareMult_x100 < p3_2077.blocWelfareMult_x100 ∧
    p3_2077.blocWelfareMult_x100 < p1_2077.blocWelfareMult_x100 ∧
    p1_2077.blocWelfareMult_x100 < p7_2077.blocWelfareMult_x100 ∧
    p4_2077.householdWelfareIdx < p2_2077.householdWelfareIdx ∧
    p2_2077.householdWelfareIdx < p6_2077.householdWelfareIdx ∧
    p6_2077.householdWelfareIdx < p3_2077.householdWelfareIdx ∧
    p3_2077.householdWelfareIdx < p1_2077.householdWelfareIdx ∧
    p1_2077.householdWelfareIdx < p7_2077.householdWelfareIdx ∧
    2 * p4_2077.blocWelfareMult_x100 < p7_2077.blocWelfareMult_x100 := by
  decide

/-- **Core Micro-History Theorem 3 (`europe_labor_vs_welfare_paradox_p4`)**:
    German physician Dr. Hannah Weber (`P4`) in Bloc ③ Europe retains the highest regional labor
    income share (`4130 Bps = 41.3%`, strictly exceeding all other five blocs) and `> 5400 Bps`
    personal labor + `39 bit/s` bedside presence share, yet her bloc and household real service
    welfare (`181` / `192`) sit strictly below East Asia (`P1: 302 / 311`) and Protocol Enclaves
    (`P7: 369 / 388`), witnessing the `B2` slow-clock labor-protection vs deregulation trade-off. -/
theorem europe_labor_vs_welfare_paradox_p4 :
    p4_2077.blocLaborShareBps = 4130 ∧
    p6_2077.blocLaborShareBps < p4_2077.blocLaborShareBps ∧
    p3_2077.blocLaborShareBps < p4_2077.blocLaborShareBps ∧
    p2_2077.blocLaborShareBps < p4_2077.blocLaborShareBps ∧
    p1_2077.blocLaborShareBps < p4_2077.blocLaborShareBps ∧
    p7_2077.blocLaborShareBps < p4_2077.blocLaborShareBps ∧
    bpsHalf < p4_2077.income.earnedAndRentBps ∧
    p4_2077.blocComputeShareBps < p4_2026.blocComputeShareBps ∧
    p4_2077.blocWelfareMult_x100 < p1_2077.blocWelfareMult_x100 ∧
    p4_2077.blocWelfareMult_x100 < p7_2077.blocWelfareMult_x100 ∧
    p4_2077.householdWelfareIdx < p1_2077.householdWelfareIdx ∧
    p4_2077.householdWelfareIdx < p7_2077.householdWelfareIdx ∧
    witnessBaumolProtocolCity.q1 < witnessBaumolProtocolCity.q2 :=
  ⟨by decide, by decide, by decide, by decide, by decide, by decide,
   by decide, by decide, by decide, by decide, by decide, by decide,
   witness_baumol_5x_real_welfare_drops_nominal_share⟩

/-- **Core Micro-History Theorem 4 (`indo_asean_dual_squeeze_and_b2_rebound_p3`)**:
    Indian engineer Priya Nair (`P3`) suffers a `> 50%` (`8874 → 3138 Bps`, `-5736 Bps`) cliff drop
    in routine BPO wage share from `2026` to `2035` under the `13×/yr` inference + `<$1.50/hr` robot
    dual squeeze (`witness_indo_asean_dual_squeeze_2029`), pivots into dual-stack open-weight AI
    coordination (`852 → 4850 Bps`), and achieves strictly monotone real welfare expansion across
    all 5 snapshots with a `> 2×` rebound from `2035` to `2077` (`128 → 294`, bloc `B2: 133 → 289`). -/
theorem indo_asean_dual_squeeze_and_b2_rebound_p3 :
    witnessIndoAsean2026.bpoArbitrageBroken 3 ∧
    witnessIndoAsean2026.mfgLadderClosed ∧
    2 * p3_2035.income.wageLaborBps < p3_2026.income.wageLaborBps ∧
    5500 < p3_2026.income.wageLaborBps - p3_2035.income.wageLaborBps ∧
    p3_2026.income.skillOrAgentRentBps + 3500 < p3_2035.income.skillOrAgentRentBps ∧
    isStrictlyIncreasingInt (p3Timeline.map (fun c => c.householdWelfareIdx)) = true ∧
    isStrictlyIncreasingInt (p3Timeline.map (fun c => c.blocWelfareMult_x100)) = true ∧
    2 * p3_2035.householdWelfareIdx < p3_2077.householdWelfareIdx ∧
    2 * p3_2035.blocWelfareMult_x100 < p3_2077.blocWelfareMult_x100 :=
  ⟨witness_indo_asean_dual_squeeze_2029.1,
   witness_indo_asean_dual_squeeze_2029.2.2,
   by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

/-- **Core Micro-History Theorem 5 (`m4_lotus_eater_rent_squeeze_and_m5_recovery_p5`)**:
    Japanese humanities graduate Sato Kenta (`P5`) in his `2050` Osaka `M4` Lotus-Eater capsule phase
    exhibits near-zero routine wage (`222 < 300 Bps`), `> 50%` `UBI + UBC` transfer dependence
    (`9602 > 5000 Bps`), strict lifetime peak positional housing rent (`5300 Bps`), and personal
    offline `K_audit` collapse below the `25%` Allee cliff (`14%`); relocating to the Nagano `M5`
    offline craft commune (`2065 → 2077`) slashes housing rent by `> 3200 Bps` (`5300 → 2015 → 1904 Bps`)
    and restores both offline craft rent (`176 → 3823 → 3706 Bps`) and `K_audit` (`52% → 56% > 25%`). -/
theorem m4_lotus_eater_rent_squeeze_and_m5_recovery_p5 :
    p5_2050.meaningAttractor = .M4 ∧
    p5_2050.epistemicTier = .T2_UnsignedWilds ∧
    p5_2050.income.wageLaborBps < 300 ∧
    bpsHalf < p5_2050.income.transferAndUbcBps ∧
    9000 < p5_2050.income.transferAndUbcBps ∧
    p5_2026.expenditure.housingPositionalBps < p5_2050.expenditure.housingPositionalBps ∧
    p5_2035.expenditure.housingPositionalBps < p5_2050.expenditure.housingPositionalBps ∧
    p5_2065.expenditure.housingPositionalBps + 3200 < p5_2050.expenditure.housingPositionalBps ∧
    p5_2077.expenditure.housingPositionalBps ≤ p5_2065.expenditure.housingPositionalBps ∧
    p5_2050.kAuditPersonalPct < 25 ∧
    25 < p5_2065.kAuditPersonalPct ∧
    p5_2065.kAuditPersonalPct < p5_2077.kAuditPersonalPct ∧
    p5_2050.income.skillOrAgentRentBps + 3500 < p5_2065.income.skillOrAgentRentBps ∧
    p5_2065.meaningAttractor = .M5 ∧
    p5_2077.meaningAttractor = .M5 := by
  decide

/-- **Core Micro-History Theorem 6 (`sanctuary_l1b_endogenous_solvency_p8`)**:
    Cradle-Reversal `L1b` youth archivist Miriam Kowalski (`P8`) in the `④A` *Ordnung* Covenant
    Sanctuary satisfies across all `2050 / 2065 / 2077` household snapshots:
    (1) Strictly zero external `UBI` and `UBC` dependence (`scwfGeorgistUbiBps = 0 ∧ ubcComputeVoucherBps = 0`);
    (2) Strictly zero in-household AI agents (`personalAgentsRobots = 0`) and `T0` / `M1` / `K_audit ≥ 93%`;
    (3) Endogenous sanctuary autonomy + `T0` oral-archive royalty (`skillOrAgentRentBps`) strictly
        covering all basic expenditures (`basicSubsistenceBps < skillOrAgentRentBps`, `SC-4'` closure);
    (4) Full five-condition `SanctuarySystem.satisfiesSCE` (`SC-1..SC-5'`) verification. -/
theorem sanctuary_l1b_endogenous_solvency_p8 :
    (∀ c ∈ [p8_2050, p8_2065, p8_2077],
      c.income.scwfGeorgistUbiBps = 0 ∧
      c.income.ubcComputeVoucherBps = 0 ∧
      c.personalAgentsRobots = 0 ∧
      c.bioLayer = .L1b ∧
      c.epistemicTier = .T0_HardwarePoP ∧
      c.meaningAttractor = .M1 ∧
      90 < c.kAuditPersonalPct ∧
      c.expenditure.basicSubsistenceBps < c.income.skillOrAgentRentBps) ∧
    miriamOrdnungSanctuary2077.yAutBps + miriamOrdnungSanctuary2077.yRoyBps =
      p8_2077.income.skillOrAgentRentBps ∧
    miriamOrdnungSanctuary2077.ySubBps = p8_2077.expenditure.basicSubsistenceBps ∧
    miriamOrdnungSanctuary2077.satisfiesSCE := by
  have hall : ([p8_2050, p8_2065, p8_2077] : List HouseholdLedgerCert).all (fun c =>
    decide (c.income.scwfGeorgistUbiBps = 0 ∧
            c.income.ubcComputeVoucherBps = 0 ∧
            c.personalAgentsRobots = 0 ∧
            c.bioLayer = .L1b ∧
            c.epistemicTier = .T0_HardwarePoP ∧
            c.meaningAttractor = .M1 ∧
            90 < c.kAuditPersonalPct ∧
            c.expenditure.basicSubsistenceBps < c.income.skillOrAgentRentBps)) = true := by decide
  exact ⟨fun c hc => of_decide_eq_true (List.all_eq_true.mp hall c hc),
         by decide, by decide, by decide⟩

/-- **Core Micro-History Theorem 7 (`enclave_vs_africa_compute_gap_and_peculium_p6_p7`)**:
    In 2077, Erik Solberg's (`P7`) Protocol Enclave bloc commands `> 22×` (specifically `> 22.8×`)
    higher per-capita physical compute density than Amina Otieno's (`P6`) Africa-MENA-LatAm bloc
    (`28.07% / 5.55 亿` vs `10.04% / 45.60 亿`), yet `P6` leverages `L_P = 2` *Peculium*-bonded
    micro-fleet dispatch (`zeemanPeculiumLP2.det = 684 > 0`) and Rift Valley geothermal `SCWF`
    dividends (`3084 Bps`) to achieve `> 2.5×` real welfare growth over her 2026 baseline (`262` / `270`). -/
theorem enclave_vs_africa_compute_gap_and_peculium_p6_p7 :
    22 * p6_2077.blocComputeShareBps * p7_2077.blocPopMillions <
      p7_2077.blocComputeShareBps * p6_2077.blocPopMillions ∧
    228 * p6_2077.blocComputeShareBps * p7_2077.blocPopMillions <
      10 * p7_2077.blocComputeShareBps * p6_2077.blocPopMillions ∧
    p6_2077.legalPersonhoodLv = 2 ∧
    p7_2077.legalPersonhoodLv = 3 ∧
    zeemanPeculiumLP2.det = 684 ∧
    0 < zeemanPeculiumLP2.det ∧
    3000 < p6_2077.income.scwfGeorgistUbiBps ∧
    4000 < p6_2077.income.skillOrAgentRentBps ∧
    5 * p6_2026.blocWelfareMult_x100 < 2 * p6_2077.blocWelfareMult_x100 ∧
    5 * p6_2026.householdWelfareIdx < 2 * p6_2077.householdWelfareIdx := by
  decide

/-- **Supplementary Micro-History Theorem 8 (`east_asia_ecto_trough_and_na_grid_cliff_p1_p2`)**:
    Bridges `P1` Chen Jianguo (East Asia) and `P2` Marcus Miller (North America) to upstream
    decadal & regional theorems: East Asia embodied robot density (`12,017 / 10k`) exceeds `4×`
    North America (`2,862 / 10k`) while `R_care` + `K_audit ≥ 68%` bridge the `2048–2067` `B4`
    ectogenesis lag trough; North America labor share drops `5280 → 2820 Bps` amid positional
    rent expansion (`2799 → 3676 Bps`), while `P2`'s `K_audit ≥ 74% > 25%` preserves cold-start rent. -/
theorem east_asia_ecto_trough_and_na_grid_cliff_p1_p2 :
    4 * p2_2077.blocRobotDensityPer10k < p1_2077.blocRobotDensityPer10k ∧
    p1_2077.blocRobotDensityPer10k = 12017 ∧
    eastAsiaEcto2048System.ectoAdultStock 2065 = 0 ∧
    eastAsiaEcto2048System.tsrBaseQ 2075 < eastAsiaEcto2048System.tsrEctoQ 2075 (by decide) ∧
    p2_2077.blocLaborShareBps + 2400 < p2_2026.blocLaborShareBps ∧
    p2_2026.expenditure.housingPositionalBps + 800 < p2_2050.expenditure.housingPositionalBps ∧
    65 < p1_2077.kAuditPersonalPct ∧
    70 < p2_2077.kAuditPersonalPct ∧
    4000 < p2_2077.income.skillOrAgentRentBps :=
  ⟨by decide, by decide,
   witness_ecto_2048_trough_2065_then_reversal_2075.1,
   witness_ecto_2048_trough_2065_then_reversal_2075.2.2.2,
   by decide, by decide, by decide, by decide, by decide⟩

/-- **Supplementary Micro-History Theorem 9 (`three_regime_counterfactual_bifurcation_2035_2077`)**:
    Across all 8 personas at the 2077 horizon, counterfactual household & bloc welfare strictly
    order `Pure R_S < Pure R_L < Pure R_E`, routine labor wage share strictly contracts
    `Pure R_E < Pure R_L < Pure R_S`, while Sanctuary `P8` preserves `scwfGeorgistUbiBps = 0`
    and `basicSubsistenceBps < skillOrAgentRentBps` across all three pure regimes. -/
theorem three_regime_counterfactual_bifurcation_2035_2077 :
    (∀ t ∈ all2077CounterfactualTriples,
      t.1.householdWelfareIdx < t.2.1.householdWelfareIdx ∧
      t.2.1.householdWelfareIdx < t.2.2.householdWelfareIdx ∧
      t.1.blocWelfareMult_x100 < t.2.1.blocWelfareMult_x100 ∧
      t.2.1.blocWelfareMult_x100 < t.2.2.blocWelfareMult_x100 ∧
      t.2.2.income.wageLaborBps < t.2.1.income.wageLaborBps ∧
      t.2.1.income.wageLaborBps < t.1.income.wageLaborBps) ∧
    (∀ c ∈ [p8_2035_rs, p8_2035_rl, p8_2035_re, p8_2077_rs, p8_2077_rl, p8_2077_re],
      c.income.scwfGeorgistUbiBps = 0 ∧
      c.income.ubcComputeVoucherBps = 0 ∧
      c.expenditure.basicSubsistenceBps < c.income.skillOrAgentRentBps) := by
  have h1 : all2077CounterfactualTriples.all (fun t =>
    decide (t.1.householdWelfareIdx < t.2.1.householdWelfareIdx ∧
            t.2.1.householdWelfareIdx < t.2.2.householdWelfareIdx ∧
            t.1.blocWelfareMult_x100 < t.2.1.blocWelfareMult_x100 ∧
            t.2.1.blocWelfareMult_x100 < t.2.2.blocWelfareMult_x100 ∧
            t.2.2.income.wageLaborBps < t.2.1.income.wageLaborBps ∧
            t.2.1.income.wageLaborBps < t.1.income.wageLaborBps)) = true := by decide
  have h2 : ([p8_2035_rs, p8_2035_rl, p8_2035_re, p8_2077_rs, p8_2077_rl, p8_2077_re] :
    List HouseholdLedgerCert).all (fun c =>
      decide (c.income.scwfGeorgistUbiBps = 0 ∧
              c.income.ubcComputeVoucherBps = 0 ∧
              c.expenditure.basicSubsistenceBps < c.income.skillOrAgentRentBps)) = true := by decide
  exact ⟨fun t ht => of_decide_eq_true (List.all_eq_true.mp h1 t ht),
         fun c hc => of_decide_eq_true (List.all_eq_true.mp h2 c hc)⟩

/-- **Capstone Master Theorem (`micro_lives_2027_2077_master_certificate`)**:
    Single unified conjunction encapsulating all core micro-historical household conservation,
    six-bloc `B2` welfare ordering, European slow-clock paradox, Indian dual-squeeze & rebound,
    Japanese `M4 → M5` rent squeeze & craft recovery, `L1b` Sanctuary endogenous `SC-4'` solvency,
    Enclave-vs-Africa `> 22×` compute gap & `L_P = 2` *Peculium* resilience, East Asia / North America
    physical technician trajectories, and three-regime counterfactual bifurcations. -/
theorem micro_lives_2027_2077_master_certificate :
    (allMixture40.length = 40 ∧
      (∀ c ∈ allMixture40,
        VerifiedHouseholdLedger c ∧ c.income.totalBps = bpsScale ∧ c.expenditure.totalBps = bpsScale) ∧
      allCounterfactual48.length = 48 ∧
      (∀ c ∈ allCounterfactual48,
        VerifiedHouseholdLedger c ∧ c.income.totalBps = bpsScale ∧ c.expenditure.totalBps = bpsScale)) ∧
    (p4_2077.blocWelfareMult_x100 < p2_2077.blocWelfareMult_x100 ∧
      p2_2077.blocWelfareMult_x100 < p6_2077.blocWelfareMult_x100 ∧
      p6_2077.blocWelfareMult_x100 < p3_2077.blocWelfareMult_x100 ∧
      p3_2077.blocWelfareMult_x100 < p1_2077.blocWelfareMult_x100 ∧
      p1_2077.blocWelfareMult_x100 < p7_2077.blocWelfareMult_x100) ∧
    (p4_2077.blocLaborShareBps = 4130 ∧
      p4_2077.blocWelfareMult_x100 < p1_2077.blocWelfareMult_x100 ∧
      2 * p4_2077.blocWelfareMult_x100 < p7_2077.blocWelfareMult_x100) ∧
    (witnessIndoAsean2026.bpoArbitrageBroken 3 ∧
      2 * p3_2035.income.wageLaborBps < p3_2026.income.wageLaborBps ∧
      2 * p3_2035.householdWelfareIdx < p3_2077.householdWelfareIdx) ∧
    (p5_2050.income.wageLaborBps < 300 ∧
      bpsHalf < p5_2050.income.transferAndUbcBps ∧
      p5_2065.expenditure.housingPositionalBps + 3200 < p5_2050.expenditure.housingPositionalBps ∧
      p5_2050.kAuditPersonalPct < 25 ∧ 25 < p5_2065.kAuditPersonalPct) ∧
    ((∀ c ∈ [p8_2050, p8_2065, p8_2077],
        c.income.scwfGeorgistUbiBps = 0 ∧
        c.income.ubcComputeVoucherBps = 0 ∧
        c.personalAgentsRobots = 0 ∧
        c.bioLayer = .L1b ∧
        c.epistemicTier = .T0_HardwarePoP ∧
        c.meaningAttractor = .M1 ∧
        90 < c.kAuditPersonalPct ∧
        c.expenditure.basicSubsistenceBps < c.income.skillOrAgentRentBps) ∧
      miriamOrdnungSanctuary2077.satisfiesSCE) ∧
    (22 * p6_2077.blocComputeShareBps * p7_2077.blocPopMillions <
      p7_2077.blocComputeShareBps * p6_2077.blocPopMillions ∧
      p6_2077.legalPersonhoodLv = 2 ∧
      5 * p6_2026.householdWelfareIdx < 2 * p6_2077.householdWelfareIdx) ∧
    (4 * p2_2077.blocRobotDensityPer10k < p1_2077.blocRobotDensityPer10k ∧
      (∀ t ∈ all2077CounterfactualTriples,
        t.1.householdWelfareIdx < t.2.1.householdWelfareIdx ∧
        t.2.1.householdWelfareIdx < t.2.2.householdWelfareIdx ∧
        t.1.blocWelfareMult_x100 < t.2.1.blocWelfareMult_x100 ∧
        t.2.1.blocWelfareMult_x100 < t.2.2.blocWelfareMult_x100 ∧
        t.2.2.income.wageLaborBps < t.2.1.income.wageLaborBps ∧
        t.2.1.income.wageLaborBps < t.1.income.wageLaborBps)) :=
  ⟨all_eight_personas_budget_conservation,
   ⟨real_welfare_six_bloc_strict_ordering_2077.2.2.2.2.2.2.1,
    real_welfare_six_bloc_strict_ordering_2077.2.2.2.2.2.2.2.1,
    real_welfare_six_bloc_strict_ordering_2077.2.2.2.2.2.2.2.2.1,
    real_welfare_six_bloc_strict_ordering_2077.2.2.2.2.2.2.2.2.2.1,
    real_welfare_six_bloc_strict_ordering_2077.2.2.2.2.2.2.2.2.2.2.1⟩,
   ⟨europe_labor_vs_welfare_paradox_p4.1,
    europe_labor_vs_welfare_paradox_p4.2.2.2.2.2.2.2.2.1,
    real_welfare_six_bloc_strict_ordering_2077.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2⟩,
   ⟨indo_asean_dual_squeeze_and_b2_rebound_p3.1,
    indo_asean_dual_squeeze_and_b2_rebound_p3.2.2.1,
    indo_asean_dual_squeeze_and_b2_rebound_p3.2.2.2.2.2.2.2.1⟩,
   ⟨m4_lotus_eater_rent_squeeze_and_m5_recovery_p5.2.2.1,
    m4_lotus_eater_rent_squeeze_and_m5_recovery_p5.2.2.2.1,
    m4_lotus_eater_rent_squeeze_and_m5_recovery_p5.2.2.2.2.2.2.2.1,
    m4_lotus_eater_rent_squeeze_and_m5_recovery_p5.2.2.2.2.2.2.2.2.2.1,
    m4_lotus_eater_rent_squeeze_and_m5_recovery_p5.2.2.2.2.2.2.2.2.2.2.1⟩,
   ⟨sanctuary_l1b_endogenous_solvency_p8.1,
    sanctuary_l1b_endogenous_solvency_p8.2.2.2⟩,
   ⟨enclave_vs_africa_compute_gap_and_peculium_p6_p7.1,
    enclave_vs_africa_compute_gap_and_peculium_p6_p7.2.2.1,
    enclave_vs_africa_compute_gap_and_peculium_p6_p7.2.2.2.2.2.2.2.2.2⟩,
   ⟨east_asia_ecto_trough_and_na_grid_cliff_p1_p2.1,
    three_regime_counterfactual_bifurcation_2035_2077.1⟩⟩

end MicroLivesProofs
end FutureHistory
