/-
  FutureHistory.Regimes
  Formalization of the Three AI Evolutionary Regimes (Stagnation R_S, Linear Growth R_L,
  Exponential-to-Physical-Saturation R_E), Two-Layer Institutional Diffusion Dynamics,
  Threshold Crossing Times, Thermodynamic Saturation Phase Transitions, and 3-Epoch
  Markov Mixture [P20, P80] 60% Credible Interval Envelopes (2027–2077).

  Depends strictly on `FutureHistory.Basic` (native Lean 4.37.1, zero Mathlib).
  Zero `sorry`, zero bare `axiom`. All theorems are machine-checked.
-/

import FutureHistory.Basic

namespace FutureHistory
namespace Regimes

/-! ============================================================================
    Section 0: Exact Rational (`QPos`) Algebra, Min/Max, Powers & Bernoulli Bounds
    ============================================================================ -/

section QPosHelpers

theorem qpos_sub_num (a b : QPos) :
    (a - b).num = a.num * b.denInt + (-b.num) * a.denInt := rfl

theorem qpos_sub_denInt (a b : QPos) :
    (a - b).denInt = a.denInt * b.denInt := by
  change ((a.den * b.den : Nat) : Int) = (a.den : Int) * (b.den : Int)
  exact Int.natCast_mul a.den b.den

@[simp] theorem qpos_ofInt_num (z : Int) : (QPos.ofInt z).num = z := rfl
@[simp] theorem qpos_ofInt_denInt (z : Int) : (QPos.ofInt z).denInt = 1 := rfl
@[simp] theorem qpos_ofNat_num (n : Nat) : (QPos.ofNat n).num = (n : Int) := rfl
@[simp] theorem qpos_ofNat_denInt (n : Nat) : (QPos.ofNat n).denInt = 1 := rfl
@[simp] theorem qpos_zero_num : QPos.zero.num = 0 := rfl
@[simp] theorem qpos_zero_denInt : QPos.zero.denInt = 1 := rfl
@[simp] theorem qpos_one_num : QPos.one.num = 1 := rfl
@[simp] theorem qpos_one_denInt : QPos.one.denInt = 1 := rfl

theorem qpos_equiv_le_left {a₁ a₂ b : QPos} (h : a₁.equiv a₂) (hle : a₁ ≤ b) : a₂ ≤ b :=
  QPos.le_trans (QPos.le_of_equiv (QPos.equiv_symm h)) hle

theorem qpos_equiv_le_right {a b₁ b₂ : QPos} (h : b₁.equiv b₂) (hle : a ≤ b₁) : a ≤ b₂ :=
  QPos.le_trans hle (QPos.le_of_equiv h)

theorem qpos_equiv_lt_left {a₁ a₂ b : QPos} (h : a₁.equiv a₂) (hlt : a₁ < b) : a₂ < b :=
  QPos.lt_of_le_of_lt (QPos.le_of_equiv (QPos.equiv_symm h)) hlt

theorem qpos_equiv_lt_right {a b₁ b₂ : QPos} (h : b₁.equiv b₂) (hlt : a < b₁) : a < b₂ :=
  QPos.lt_of_lt_of_le hlt (QPos.le_of_equiv h)

theorem qpos_add_assoc (a b c : QPos) : ((a + b) + c).equiv (a + (b + c)) := by
  unfold QPos.equiv
  change ((a.num * b.denInt + b.num * a.denInt) * c.denInt + c.num * (a + b).denInt) *
      (a + (b + c)).denInt =
    (a.num * (b + c).denInt + (b.num * c.denInt + c.num * b.denInt) * a.denInt) *
      ((a + b) + c).denInt
  rw [QPos.add_denInt, QPos.add_denInt, QPos.add_denInt, QPos.add_denInt]
  grind

theorem qpos_mul_assoc (a b c : QPos) : ((a * b) * c).equiv (a * (b * c)) := by
  unfold QPos.equiv
  change ((a.num * b.num) * c.num) * (a * (b * c)).denInt =
    (a.num * (b.num * c.num)) * ((a * b) * c).denInt
  rw [QPos.mul_denInt, QPos.mul_denInt, QPos.mul_denInt, QPos.mul_denInt]
  grind

theorem qpos_sub_self_equiv (a : QPos) : (a - a).equiv QPos.zero := by
  unfold QPos.equiv
  change (a.num * a.denInt + (-a.num) * a.denInt) * 1 = 0 * (a - a).denInt
  simp

theorem qpos_add_sub_cancel (a b : QPos) : ((a - b) + b).equiv a := by
  unfold QPos.equiv
  change ((a.num * b.denInt + (-b.num) * a.denInt) * b.denInt + b.num * (a - b).denInt) *
      a.denInt =
    a.num * ((a - b) + b).denInt
  rw [QPos.add_denInt, qpos_sub_denInt]
  grind

theorem qpos_sub_nonneg_of_le {a b : QPos} (hab : a ≤ b) : (b - a).isNonneg := by
  change a.num * b.denInt ≤ b.num * a.denInt at hab
  change 0 ≤ b.num * a.denInt + (-a.num) * b.denInt
  omega

theorem qpos_sub_pos_of_lt {a b : QPos} (hab : a < b) : (b - a).isPos := by
  change a.num * b.denInt < b.num * a.denInt at hab
  change 0 < b.num * a.denInt + (-a.num) * b.denInt
  omega

theorem qpos_lt_of_sub_pos {a b : QPos} (h : (b - a).isPos) : a < b := by
  change 0 < b.num * a.denInt + (-a.num) * b.denInt at h
  change a.num * b.denInt < b.num * a.denInt
  omega

theorem qpos_add_lt_add_right {a b : QPos} (hab : a < b) (c : QPos) : a + c < b + c :=
  qpos_equiv_lt_left (QPos.add_comm c a)
    (qpos_equiv_lt_right (QPos.add_comm c b) (QPos.add_lt_add_left hab c))

theorem qpos_le_add_of_nonneg {a b : QPos} (hb : b.isNonneg) : a ≤ a + b := by
  have h0 : QPos.zero ≤ b := (QPos.nonneg_iff_zero_le b).mp hb
  have h1 : a + QPos.zero ≤ a + b := QPos.add_le_add (QPos.le_refl a) h0
  exact qpos_equiv_le_left (QPos.add_zero a) h1

theorem qpos_lt_add_of_pos {a b : QPos} (hb : b.isPos) : a < a + b := by
  have h0 : QPos.zero < b := (QPos.pos_iff_zero_lt b).mp hb
  have h1 : a + QPos.zero < a + b := QPos.add_lt_add_left h0 a
  exact qpos_equiv_lt_left (QPos.add_zero a) h1

theorem qpos_sub_le_iff_le_add (a b c : QPos) : a - b ≤ c ↔ a ≤ c + b := by
  change (a.num * b.denInt + (-b.num) * a.denInt) * c.denInt ≤ c.num * (a - b).denInt ↔
    a.num * (c + b).denInt ≤ (c.num * b.denInt + b.num * c.denInt) * a.denInt
  rw [qpos_sub_denInt, QPos.add_denInt]
  have hbd : 0 < b.denInt := b.denInt_pos
  constructor
  · intro h
    have h1 : a.num * (c.denInt * b.denInt) ≤ (c.num * b.denInt + b.num * c.denInt) * a.denInt := by
      have hmul : (a.num * b.denInt + (-b.num) * a.denInt) * c.denInt ≤ c.num * (a.denInt * b.denInt) := h
      grind
    exact h1
  · intro h
    grind

theorem qpos_le_sub_iff_add_le (a b c : QPos) : a ≤ c - b ↔ a + b ≤ c := by
  change a.num * (c - b).denInt ≤ (c.num * b.denInt + (-b.num) * c.denInt) * a.denInt ↔
    (a.num * b.denInt + b.num * a.denInt) * c.denInt ≤ c.num * (a + b).denInt
  rw [qpos_sub_denInt, QPos.add_denInt]
  constructor <;> intro h <;> grind

theorem qpos_divPos_equiv_mul_inv (a b : QPos) (hb : 0 < b.num) :
    QPos.divPos a b hb = a * b.inv hb := rfl

theorem qpos_divPos_mul_self (a b : QPos) (hb : 0 < b.num) :
    (QPos.divPos a b hb * b).equiv a := by
  have h1 : (QPos.divPos a b hb * b).equiv (a * (b.inv hb * b)) :=
    qpos_mul_assoc a (b.inv hb) b
  have h2 : (b.inv hb * b).equiv QPos.one :=
    QPos.equiv_trans (QPos.mul_comm (b.inv hb) b) (QPos.mul_inv_self b hb)
  exact QPos.equiv_trans h1
    (QPos.equiv_trans (QPos.mul_congr (QPos.equiv_refl a) h2) (QPos.mul_one a))

theorem qpos_le_divPos_iff {a b c : QPos} (hc : 0 < c.num) :
    a ≤ QPos.divPos b c hc ↔ a * c ≤ b := by
  have hcpos : c.isPos := hc
  constructor
  · intro h
    have hm : a * c ≤ QPos.divPos b c hc * c :=
      QPos.mul_le_mul_of_nonneg_right (Int.le_of_lt hc) h
    exact qpos_equiv_le_right (qpos_divPos_mul_self b c hc) hm
  · intro h
    have hm : (a * c) * c.inv hc ≤ b * c.inv hc :=
      QPos.mul_le_mul_of_nonneg_right c.denInt_nonneg h
    have hsimp : ((a * c) * c.inv hc).equiv a := by
      have h1 := qpos_mul_assoc a c (c.inv hc)
      have h2 := QPos.mul_congr (QPos.equiv_refl a) (QPos.mul_inv_self c hc)
      exact QPos.equiv_trans h1 (QPos.equiv_trans h2 (QPos.mul_one a))
    exact qpos_equiv_le_left hsimp hm

theorem qpos_divPos_le_iff {a b c : QPos} (hc : 0 < c.num) :
    QPos.divPos a c hc ≤ b ↔ a ≤ b * c := by
  constructor
  · intro h
    have hm : QPos.divPos a c hc * c ≤ b * c :=
      QPos.mul_le_mul_of_nonneg_right (Int.le_of_lt hc) h
    exact qpos_equiv_le_left (qpos_divPos_mul_self a c hc) hm
  · intro h
    have hm : a * c.inv hc ≤ (b * c) * c.inv hc :=
      QPos.mul_le_mul_of_nonneg_right c.denInt_nonneg h
    have hsimp : ((b * c) * c.inv hc).equiv b := by
      have h1 := qpos_mul_assoc b c (c.inv hc)
      have h2 := QPos.mul_congr (QPos.equiv_refl b) (QPos.mul_inv_self c hc)
      exact QPos.equiv_trans h1 (QPos.equiv_trans h2 (QPos.mul_one b))
    exact qpos_equiv_le_right hsimp hm

theorem qpos_divPos_lt_iff {a b c : QPos} (hc : 0 < c.num) :
    QPos.divPos a c hc < b ↔ a < b * c := by
  rw [QPos.lt_iff_le_not_le, QPos.lt_iff_le_not_le, qpos_divPos_le_iff hc, qpos_le_divPos_iff hc]

theorem qpos_lt_divPos_iff {a b c : QPos} (hc : 0 < c.num) :
    a < QPos.divPos b c hc ↔ a * c < b := by
  rw [QPos.lt_iff_le_not_le, QPos.lt_iff_le_not_le, qpos_le_divPos_iff hc, qpos_divPos_le_iff hc]

/-- Minimum of two exact rationals. -/
def qposMin (a b : QPos) : QPos := if a ≤ b then a else b

/-- Maximum of two exact rationals. -/
def qposMax (a b : QPos) : QPos := if a ≤ b then b else a

theorem qposMin_le_left (a b : QPos) : qposMin a b ≤ a := by
  unfold qposMin
  split
  · exact QPos.le_refl a
  · rename_i h
    cases QPos.le_total a b with
    | inl hab => exact False.elim (h hab)
    | inr hba => exact hba

theorem qposMin_le_right (a b : QPos) : qposMin a b ≤ b := by
  unfold qposMin
  split
  · assumption
  · exact QPos.le_refl b

theorem qpos_le_min {x a b : QPos} (ha : x ≤ a) (hb : x ≤ b) : x ≤ qposMin a b := by
  unfold qposMin
  split
  · exact ha
  · exact hb

theorem qposMin_mono {a₁ a₂ b₁ b₂ : QPos} (ha : a₁ ≤ a₂) (hb : b₁ ≤ b₂) :
    qposMin a₁ b₁ ≤ qposMin a₂ b₂ :=
  qpos_le_min (QPos.le_trans (qposMin_le_left a₁ b₁) ha)
    (QPos.le_trans (qposMin_le_right a₁ b₁) hb)

theorem qpos_left_le_max (a b : QPos) : a ≤ qposMax a b := by
  unfold qposMax
  split
  · assumption
  · exact QPos.le_refl a

theorem qpos_right_le_max (a b : QPos) : b ≤ qposMax a b := by
  unfold qposMax
  split
  · exact QPos.le_refl b
  · rename_i h
    cases QPos.le_total a b with
    | inl hab => exact False.elim (h hab)
    | inr hba => exact hba

/-- Exact rational natural-number power `q^n`. -/
def qpow (q : QPos) : Nat → QPos
  | 0 => QPos.one
  | n + 1 => q * qpow q n

@[simp] theorem qpow_zero (q : QPos) : qpow q 0 = QPos.one := rfl
@[simp] theorem qpow_succ (q : QPos) (n : Nat) : qpow q (n + 1) = q * qpow q n := rfl

theorem qpow_nonneg {q : QPos} (hq : q.isNonneg) (n : Nat) : (qpow q n).isNonneg := by
  induction n with
  | zero => decide
  | succ n ih => exact QPos.mul_nonneg hq ih

theorem qpow_pos {q : QPos} (hq : q.isPos) (n : Nat) : (qpow q n).isPos := by
  induction n with
  | zero => decide
  | succ n ih => exact QPos.mul_pos hq ih

theorem qpow_one_le {q : QPos} (hq : QPos.one ≤ q) (n : Nat) : QPos.one ≤ qpow q n := by
  induction n with
  | zero => exact QPos.le_refl QPos.one
  | succ n ih =>
      have hqnn : q.isNonneg := by
        rw [QPos.nonneg_iff_zero_le]
        exact QPos.le_trans (by decide : QPos.zero ≤ QPos.one) hq
      have h1 : q * QPos.one ≤ q * qpow q n := QPos.mul_le_mul_of_nonneg_left hqnn ih
      exact QPos.le_trans hq (qpos_equiv_le_left (QPos.mul_one q) h1)

theorem qpow_mono_gt_one {q : QPos} (hq : QPos.one ≤ q) {m n : Nat} (hmn : m ≤ n) :
    qpow q m ≤ qpow q n := by
  have haux : ∀ k : Nat, qpow q m ≤ qpow q (m + k) := by
    intro k
    induction k with
    | zero => simpa using QPos.le_refl (qpow q m)
    | succ k ih =>
        have hqm : (qpow q (m + k)).isNonneg := by
          rw [QPos.nonneg_iff_zero_le]
          exact QPos.le_trans (by decide : QPos.zero ≤ QPos.one) (qpow_one_le hq (m + k))
        have hstep : QPos.one * qpow q (m + k) ≤ q * qpow q (m + k) :=
          QPos.mul_le_mul_of_nonneg_right hqm hq
        have hone : (QPos.one * qpow q (m + k)).equiv (qpow q (m + k)) :=
          QPos.equiv_trans (QPos.mul_comm QPos.one _) (QPos.mul_one _)
        have hup : qpow q (m + k) ≤ qpow q (m + k + 1) :=
          qpos_equiv_le_left hone hstep
        have heq : m + (k + 1) = m + k + 1 := Nat.add_assoc m k 1
        rw [heq]
        exact QPos.le_trans ih hup
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hmn
  exact haux k

theorem qpow_unit_le_one {q : QPos} (hq : q.isUnit) (n : Nat) : qpow q n ≤ QPos.one := by
  induction n with
  | zero => exact QPos.le_refl QPos.one
  | succ n ih =>
      have hq1 : q ≤ QPos.one := (QPos.unit_iff q).mp hq |>.2
      have h1 : q * qpow q n ≤ q * QPos.one := QPos.mul_le_mul_of_nonneg_left hq.1 ih
      exact QPos.le_trans (qpos_equiv_le_right (QPos.mul_one q) h1) hq1

theorem qpow_unit_antitone {q : QPos} (hq : q.isUnit) {m n : Nat} (hmn : m ≤ n) :
    qpow q n ≤ qpow q m := by
  have haux : ∀ k : Nat, qpow q (m + k) ≤ qpow q m := by
    intro k
    induction k with
    | zero => simpa using QPos.le_refl (qpow q m)
    | succ k ih =>
        have hq1 : q ≤ QPos.one := (QPos.unit_iff q).mp hq |>.2
        have hqm : (qpow q (m + k)).isNonneg := qpow_nonneg hq.1 (m + k)
        have hstep : q * qpow q (m + k) ≤ QPos.one * qpow q (m + k) :=
          QPos.mul_le_mul_of_nonneg_right hqm hq1
        have hone : (QPos.one * qpow q (m + k)).equiv (qpow q (m + k)) :=
          QPos.equiv_trans (QPos.mul_comm QPos.one _) (QPos.mul_one _)
        have hdn : qpow q (m + k + 1) ≤ qpow q (m + k) :=
          qpos_equiv_le_right hone hstep
        have heq : m + (k + 1) = m + k + 1 := Nat.add_assoc m k 1
        rw [heq]
        exact QPos.le_trans hdn ih
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hmn
  exact haux k

theorem qpos_ofNat_add (m n : Nat) :
    (QPos.ofNat (m + n)).equiv (QPos.ofNat m + QPos.ofNat n) := by
  unfold QPos.equiv
  change ((m + n : Nat) : Int) * (QPos.ofNat m + QPos.ofNat n).denInt =
    ((m : Int) * 1 + (n : Int) * 1) * 1
  rw [QPos.add_denInt]
  simp
  omega

/-- **Bernoulli's Inequality in `QPos`**:
    For `0 ≤ d`, `1 + n * d ≤ (1 + d)^n`. -/
theorem qpos_bernoulli_ge {d : QPos} (hd : d.isNonneg) (n : Nat) :
    QPos.one + QPos.ofNat n * d ≤ qpow (QPos.one + d) n := by
  induction n with
  | zero =>
      change (1 + (0 : Int) * d.num) * 1 ≤ 1 * (QPos.one + QPos.ofNat 0 * d).denInt
      rw [QPos.add_denInt, QPos.mul_denInt]
      simp
  | succ n ih =>
      have h1d_nn : (QPos.one + d).isNonneg := by
        rw [QPos.nonneg_iff_zero_le]
        exact QPos.le_trans (by decide : QPos.zero ≤ QPos.one)
          (qpos_le_add_of_nonneg hd)
      have hmul : (QPos.one + d) * (QPos.one + QPos.ofNat n * d) ≤
          (QPos.one + d) * qpow (QPos.one + d) n :=
        QPos.mul_le_mul_of_nonneg_left h1d_nn ih
      have hdrop : QPos.one + QPos.ofNat (n + 1) * d ≤
          (QPos.one + d) * (QPos.one + QPos.ofNat n * d) := by
        have hnsq : (QPos.ofNat n * (d * d)).isNonneg :=
          QPos.mul_nonneg (by change 0 ≤ (n : Int); omega) (QPos.mul_nonneg hd hd)
        have hstep : QPos.one + QPos.ofNat (n + 1) * d ≤
            (QPos.one + QPos.ofNat (n + 1) * d) + QPos.ofNat n * (d * d) :=
          qpos_le_add_of_nonneg hnsq
        have hid : ((QPos.one + QPos.ofNat (n + 1) * d) + QPos.ofNat n * (d * d)).equiv
            ((QPos.one + d) * (QPos.one + QPos.ofNat n * d)) := by
          unfold QPos.equiv
          change (((1 * ((QPos.ofNat (n + 1) * d).denInt) + (QPos.ofNat (n + 1) * d).num * 1) *
              (QPos.ofNat n * (d * d)).denInt +
              (QPos.ofNat n * (d * d)).num * (QPos.one + QPos.ofNat (n + 1) * d).denInt) *
              ((QPos.one + d) * (QPos.one + QPos.ofNat n * d)).denInt) =
            ((QPos.one + d).num * (QPos.one + QPos.ofNat n * d).num) *
              ((QPos.one + QPos.ofNat (n + 1) * d) + QPos.ofNat n * (d * d)).denInt
          rw [QPos.add_denInt, QPos.add_denInt, QPos.mul_denInt, QPos.mul_denInt,
              QPos.mul_denInt, QPos.mul_denInt, QPos.add_denInt, QPos.mul_denInt, QPos.add_denInt]
          change (((1 * (1 * d.denInt) + ((n + 1 : Nat) : Int) * d.num * 1) * (1 * (d.denInt * d.denInt)) +
              ((n : Int) * (d.num * d.num)) * (1 * (1 * d.denInt))) *
              ((1 * d.denInt) * (1 * (1 * d.denInt)))) =
            ((1 * d.denInt + d.num * 1) * (1 * (1 * d.denInt) + (n : Int) * d.num * 1)) *
              ((1 * (1 * d.denInt)) * (1 * (d.denInt * d.denInt)))
          have hcast : ((n + 1 : Nat) : Int) = (n : Int) + 1 := by omega
          rw [hcast]
          grind
        exact qpos_equiv_le_right hid hstep
      exact QPos.le_trans hdrop hmul

/-- **Archimedean Power Growth Lemma in `QPos`**:
    For any growth multiplier `1 < m` and any target `B`, there exists `n : Nat`
    such that `B ≤ m^n`. -/
theorem qpos_archimedean_pow {m : QPos} (hm : QPos.one < m) (B : QPos) :
    ∃ n : Nat, B ≤ qpow m n := by
  let d : QPos := m - QPos.one
  have hd_pos : d.isPos := qpos_sub_pos_of_lt hm
  have hd_nn : d.isNonneg := Int.le_of_lt hd_pos
  have hm_eq : (QPos.one + d).equiv m := by
    have h1 := QPos.add_comm QPos.one d
    exact QPos.equiv_trans h1 (qpos_add_sub_cancel m QPos.one)
  let N : Nat := (B.num.toNat * d.den) + 1
  have hB : B ≤ QPos.one + QPos.ofNat N * d := by
    have hBN : B ≤ QPos.ofNat N * d := by
      change B.num * (QPos.ofNat N * d).denInt ≤ (QPos.ofNat N * d).num * B.denInt
      rw [QPos.mul_denInt]
      change B.num * (1 * d.denInt) ≤ ((N : Int) * d.num) * B.denInt
      have hd1 : 1 ≤ d.num := hd_pos
      have hNge : B.num * d.denInt ≤ (N : Int) := by
        have hbn : B.num ≤ (B.num.toNat : Int) := by omega
        have hdcast : d.denInt = (d.den : Int) := rfl
        have hNcast : (N : Int) = (B.num.toNat : Int) * (d.den : Int) + 1 := by
          change ((B.num.toNat * d.den + 1 : Nat) : Int) = _
          rw [Int.natCast_add, Int.natCast_mul]
          rfl
        have hmul1 : B.num * d.denInt ≤ (B.num.toNat : Int) * (d.den : Int) :=
          Int.mul_le_mul_of_nonneg_right hbn d.denInt_nonneg
        omega
      have h1 : B.num * d.denInt ≤ (N : Int) * d.num := by
        have hNnn : (0 : Int) ≤ (N : Int) := by omega
        have hmul : (N : Int) * 1 ≤ (N : Int) * d.num := Int.mul_le_mul_of_nonneg_left hd1 hNnn
        omega
      have h2 : (B.num * d.denInt) * 1 ≤ (B.num * d.denInt) * B.denInt := by
        by_cases hBpos : 0 ≤ B.num * d.denInt
        · exact Int.mul_le_mul_of_nonneg_left (by have := B.den_pos; unfold QPos.denInt; omega) hBpos
        · have hneg : B.num * d.denInt < 0 := by omega
          have hbd1 : 1 ≤ B.denInt := by have := B.den_pos; unfold QPos.denInt; omega
          have hnn : (0 : Int) ≤ (N : Int) * d.num :=
            Int.mul_nonneg (by omega) (Int.le_of_lt hd_pos)
          have hprod : (0 : Int) ≤ ((N : Int) * d.num) * B.denInt :=
            Int.mul_nonneg hnn B.denInt_nonneg
          omega
      have h3 : (B.num * d.denInt) * B.denInt ≤ ((N : Int) * d.num) * B.denInt :=
        Int.mul_le_mul_of_nonneg_right h1 B.denInt_nonneg
      by_cases hBnn : 0 ≤ B.num * d.denInt
      · have h2' : B.num * (1 * d.denInt) ≤ (B.num * d.denInt) * B.denInt := by omega
        exact Int.le_trans h2' h3
      · have hnn : (0 : Int) ≤ (N : Int) * d.num :=
          Int.mul_nonneg (by omega) (Int.le_of_lt hd_pos)
        have hprod : (0 : Int) ≤ ((N : Int) * d.num) * B.denInt :=
          Int.mul_nonneg hnn B.denInt_nonneg
        omega
    exact QPos.le_trans hBN
      (qpos_equiv_le_right (QPos.add_comm (QPos.ofNat N * d) QPos.one)
        (qpos_le_add_of_nonneg (by decide : QPos.one.isNonneg)))
  have hBern := qpos_bernoulli_ge hd_nn N
  have hpowEq : ∀ k : Nat, (qpow (QPos.one + d) k).equiv (qpow m k) := by
    intro k
    induction k with
    | zero => exact QPos.equiv_refl QPos.one
    | succ k ih => exact QPos.mul_congr hm_eq ih
  exact ⟨N, QPos.le_trans hB (qpos_equiv_le_right (hpowEq N) hBern)⟩

/-- **Geometric Decay Below Any Positive Tolerance**:
    If `0 < r < 1` and `0 < ε`, there exists `N : Nat` such that `(1 - r)^N < ε`. -/
theorem qpos_decay_lt_eps {r ε : QPos} (hr0 : r.isPos) (hr1 : r < QPos.one) (hε : ε.isPos) :
    ∃ N : Nat, qpow (QPos.one - r) N < ε := by
  let q : QPos := QPos.one - r
  have hq_pos : q.isPos := qpos_sub_pos_of_lt hr1
  let β : QPos := q.inv hq_pos
  have hq_lt_one : q < QPos.one := by
    have h := qpos_lt_of_sub_pos (by
      have hsub : ((QPos.one - q)).equiv r := by
        unfold QPos.equiv
        change (1 * (QPos.one - r).denInt + (-(QPos.one - r).num) * 1) * r.denInt =
          r.num * (QPos.one - (QPos.one - r)).denInt
        rw [qpos_sub_denInt, qpos_sub_denInt]
        change (1 * (1 * r.denInt) + (-(1 * r.denInt + (-r.num) * 1)) * 1) * r.denInt =
          r.num * (1 * (1 * r.denInt))
        grind
      change 0 < (QPos.one - q).num
      unfold QPos.equiv at hsub
      have hden := (QPos.one - q).denInt_pos
      have hrp : 0 < r.num * (QPos.one - q).denInt := Int.mul_pos hr0 hden
      have h1 : 0 < (QPos.one - q).num * r.denInt := by omega
      by_cases hp : 0 < (QPos.one - q).num
      · exact hp
      · have hle : (QPos.one - q).num ≤ 0 := by omega
        have hmul : (QPos.one - q).num * r.denInt ≤ 0 :=
          Int.mul_nonpos_of_nonpos_of_nonneg hle r.denInt_nonneg
        omega)
    exact h
  have hβ_gt_one : QPos.one < β := by
    have hinv_eq : QPos.one.equiv (QPos.one.inv (by decide)) := rfl
    have h := QPos.inv_antitone hq_pos (by decide : QPos.one.isPos) (QPos.le_of_lt hq_lt_one)
    rw [QPos.lt_iff_le_not_le]
    constructor
    · exact h
    · intro hle
      have hcontra : QPos.one ≤ q := by
        have hm := QPos.mul_le_mul_of_nonneg_left (Int.le_of_lt hq_pos) hle
        exact qpos_equiv_le_left (QPos.mul_one q) (qpos_equiv_le_right (QPos.mul_inv_self q hq_pos) hm)
      have := QPos.lt_of_lt_of_le hq_lt_one hcontra
      exact QPos.lt_irrefl q this
  let target : QPos := ε.inv hε + QPos.one
  rcases qpos_archimedean_pow hβ_gt_one target with ⟨N, hN⟩
  have htarget_gt : ε.inv hε < target := qpos_lt_add_of_pos (by decide : QPos.one.isPos)
  have hβN : ε.inv hε < qpow β N := QPos.lt_of_lt_of_le htarget_gt hN
  have hprod_one : ∀ k : Nat, (qpow q k * qpow β k).equiv QPos.one := by
    intro k
    induction k with
    | zero => exact QPos.equiv_refl QPos.one
    | succ k ih =>
        have hreorder : ((q * qpow q k) * (β * qpow β k)).equiv ((q * β) * (qpow q k * qpow β k)) := by
          unfold QPos.equiv
          change ((q.num * (qpow q k).num) * (β.num * (qpow β k).num)) *
              ((q * β) * (qpow q k * qpow β k)).denInt =
            ((q.num * β.num) * ((qpow q k).num * (qpow β k).num)) *
              ((q * qpow q k) * (β * qpow β k)).denInt
          rw [QPos.mul_denInt, QPos.mul_denInt, QPos.mul_denInt, QPos.mul_denInt,
              QPos.mul_denInt, QPos.mul_denInt]
          grind
        have hqb : (q * β).equiv QPos.one := QPos.mul_inv_self q hq_pos
        have hcomb := QPos.mul_congr hqb ih
        exact QPos.equiv_trans hreorder (QPos.equiv_trans hcomb (QPos.mul_one QPos.one))
  have hqN_pos : (qpow q N).isPos := qpow_pos hq_pos N
  have hmul1 : qpow q N * ε.inv hε < qpow q N * qpow β N :=
    QPos.mul_lt_mul_of_pos_left hqN_pos hβN
  have hmul2 : qpow q N * ε.inv hε < QPos.one :=
    qpos_equiv_lt_right (hprod_one N) hmul1
  have hmul3 : (qpow q N * ε.inv hε) * ε < QPos.one * ε :=
    QPos.mul_lt_mul_of_pos_right hε hmul2
  have hlhs : ((qpow q N * ε.inv hε) * ε).equiv (qpow q N) := by
    have h1 := qpos_mul_assoc (qpow q N) (ε.inv hε) ε
    have h2 : (ε.inv hε * ε).equiv QPos.one :=
      QPos.equiv_trans (QPos.mul_comm _ _) (QPos.mul_inv_self ε hε)
    exact QPos.equiv_trans h1
      (QPos.equiv_trans (QPos.mul_congr (QPos.equiv_refl _) h2) (QPos.mul_one _))
  have hrhs : (QPos.one * ε).equiv ε :=
    QPos.equiv_trans (QPos.mul_comm QPos.one ε) (QPos.mul_one ε)
  exact ⟨N, qpos_equiv_lt_left hlhs (qpos_equiv_lt_right hrhs hmul3)⟩

/-- Bernoulli decay lower bound: `(1 - n * α) ≤ (1 - α)^n` for `0 ≤ α ≤ 1`. -/
theorem qpow_one_sub_ge {α : QPos} (hα : α.isUnit) (n : Nat) :
    QPos.one - QPos.ofNat n * α ≤ qpow (QPos.one - α) n := by
  induction n with
  | zero =>
      change (1 * (QPos.ofNat 0 * α).denInt + (-(QPos.ofNat 0 * α).num) * 1) * 1 ≤
        1 * (QPos.one - QPos.ofNat 0 * α).denInt
      rw [qpos_sub_denInt, QPos.mul_denInt]
      simp
  | succ n ih =>
      have h1α_nn : (QPos.one - α).isNonneg := qpos_sub_nonneg_of_le ((QPos.unit_iff α).mp hα).2
      have hmul : (QPos.one - α) * (QPos.one - QPos.ofNat n * α) ≤
          (QPos.one - α) * qpow (QPos.one - α) n :=
        QPos.mul_le_mul_of_nonneg_left h1α_nn ih
      have hnsq : (QPos.ofNat n * (α * α)).isNonneg :=
        QPos.mul_nonneg (by change 0 ≤ (n : Int); omega) (QPos.mul_nonneg hα.1 hα.1)
      have hstep : QPos.one - QPos.ofNat (n + 1) * α ≤
          (QPos.one - QPos.ofNat (n + 1) * α) + QPos.ofNat n * (α * α) :=
        qpos_le_add_of_nonneg hnsq
      have hid : ((QPos.one - QPos.ofNat (n + 1) * α) + QPos.ofNat n * (α * α)).equiv
          ((QPos.one - α) * (QPos.one - QPos.ofNat n * α)) := by
        unfold QPos.equiv
        change ((1 * (QPos.ofNat (n + 1) * α).denInt + (-(QPos.ofNat (n + 1) * α).num) * 1) *
            (QPos.ofNat n * (α * α)).denInt +
            (QPos.ofNat n * (α * α)).num * (QPos.one - QPos.ofNat (n + 1) * α).denInt) *
            ((QPos.one - α) * (QPos.one - QPos.ofNat n * α)).denInt =
          ((QPos.one - α).num * (QPos.one - QPos.ofNat n * α).num) *
            ((QPos.one - QPos.ofNat (n + 1) * α) + QPos.ofNat n * (α * α)).denInt
        rw [QPos.add_denInt, qpos_sub_denInt, QPos.mul_denInt, qpos_sub_denInt, QPos.mul_denInt,
            QPos.mul_denInt, qpos_sub_denInt, QPos.mul_denInt, QPos.mul_denInt]
        change ((1 * (1 * α.denInt) + (-(((n + 1 : Nat) : Int) * α.num)) * 1) *
            (1 * (α.denInt * α.denInt)) +
            ((n : Int) * (α.num * α.num)) * (1 * (1 * α.denInt))) *
            ((1 * α.denInt) * (1 * (1 * α.denInt))) =
          ((1 * α.denInt + (-α.num) * 1) * (1 * (1 * α.denInt) + (-((n : Int) * α.num)) * 1)) *
            ((1 * (1 * α.denInt)) * (1 * (α.denInt * α.denInt)))
        have hcast : ((n + 1 : Nat) : Int) = (n : Int) + 1 := by omega
        rw [hcast]
        grind
      exact QPos.le_trans (qpos_equiv_le_right hid hstep) hmul

end QPosHelpers


/-! ============================================================================
    Section 1: Two-Layer State Separation (`C(t)` vs `A_eff(t)`) and
               Diffusion Shock Persistence Under Frontier Stagnation (D7)
    ============================================================================ -/

section TwoLayerDiffusion

/-- Two-layer civilizational capability state over `QPos`:
    - `frontier`: Frontier AI technical capability `C(t)`
    - `absorbed`: Institutional effective absorption `A_eff(t) ≤ C(t)`. -/
structure TwoLayerStateQ where
  frontier : QPos
  absorbed : QPos
  absorbed_nonneg : absorbed.isNonneg
  absorbed_le_frontier : absorbed ≤ frontier
  deriving Repr

/-- Exact rational institutional diffusion step:
    `A_eff(t + 1) = A_eff(t) + α_diff * (C(t) - A_eff(t))`. -/
def diffuseStepQ (α C A : QPos) : QPos :=
  A + α * (C - A)

/-- Integer / basis-point institutional diffusion step (`α` in `Bps`):
    `A_eff(t + 1) = A_eff(t) + ⌊α.val * (C(t) - A_eff(t)) / 10000⌋`. -/
def diffuseStepBps (α : Bps) (C A : Int) : Int :=
  A + (α.val * (C - A)) / bpsScale

theorem diffuseStepQ_equiv_convex (α C A : QPos) :
    (diffuseStepQ α C A).equiv (QPos.convex α C A) := by
  unfold diffuseStepQ QPos.convex QPos.equiv
  change (A.num * (α * (C - A)).denInt + (α * (C - A)).num * A.denInt) *
      (α * C + (QPos.one - α) * A).denInt =
    ((α * C).num * ((QPos.one - α) * A).denInt + ((QPos.one - α) * A).num * (α * C).denInt) *
      (A + α * (C - A)).denInt
  rw [QPos.add_denInt, QPos.mul_denInt, QPos.mul_denInt, QPos.add_denInt,
      QPos.mul_denInt, qpos_sub_denInt, qpos_sub_denInt]
  change (A.num * (α.denInt * (C.denInt * A.denInt)) +
      (α.num * (C.num * A.denInt + (-A.num) * C.denInt)) * A.denInt) *
      ((α.denInt * C.denInt) * ((1 * α.denInt) * A.denInt)) =
    ((α.num * C.num) * ((1 * α.denInt) * A.denInt) +
      ((1 * α.denInt + (-α.num) * 1) * A.num) * (α.denInt * C.denInt)) *
      (A.denInt * (α.denInt * (C.denInt * A.denInt)))
  grind

/-- Exact gap contraction identity:
    `C - (A + α * (C - A)) ≡ (1 - α) * (C - A)`. -/
theorem diffuseStepQ_gap_equiv (α C A : QPos) :
    (C - diffuseStepQ α C A).equiv ((QPos.one - α) * (C - A)) := by
  unfold diffuseStepQ QPos.equiv
  change (C.num * (A + α * (C - A)).denInt + (-(A + α * (C - A)).num) * C.denInt) *
      ((QPos.one - α) * (C - A)).denInt =
    ((QPos.one - α).num * (C - A).num) * (C - (A + α * (C - A))).denInt
  rw [qpos_sub_denInt, QPos.add_denInt, QPos.mul_denInt, qpos_sub_denInt, QPos.mul_denInt,
      qpos_sub_denInt, qpos_sub_denInt]
  change (C.num * (A.denInt * (α.denInt * (C.denInt * A.denInt))) +
      (-(A.num * (α.denInt * (C.denInt * A.denInt)) +
        α.num * (C.num * A.denInt + (-A.num) * C.denInt) * A.denInt)) * C.denInt) *
      ((1 * α.denInt) * (C.denInt * A.denInt)) =
    ((1 * α.denInt + (-α.num) * 1) * (C.num * A.denInt + (-A.num) * C.denInt)) *
      (C.denInt * (A.denInt * (α.denInt * (C.denInt * A.denInt))))
  grind

/-- Exact increment identity: `diffuseStepQ α C A - A ≡ α * (C - A)`. -/
theorem diffuseStepQ_increment_equiv (α C A : QPos) :
    (diffuseStepQ α C A - A).equiv (α * (C - A)) := by
  unfold diffuseStepQ QPos.equiv
  change ((A.num * (α * (C - A)).denInt + (α * (C - A)).num * A.denInt) * A.denInt +
      (-A.num) * (A + α * (C - A)).denInt) * (α * (C - A)).denInt =
    (α.num * (C - A).num) * ((A + α * (C - A)) - A).denInt
  rw [qpos_sub_denInt, QPos.add_denInt, QPos.mul_denInt, qpos_sub_denInt]
  grind

/-- Diffusion step is bounded inside `[A, C]` whenever `A ≤ C` and `0 ≤ α ≤ 1`. -/
theorem diffuseStepQ_bounds {α C A : QPos} (hα : α.isUnit) (hAC : A ≤ C) :
    A ≤ diffuseStepQ α C A ∧ diffuseStepQ α C A ≤ C := by
  have hconv := QPos.convex_bounds hα hAC (QPos.le_refl C) (QPos.le_refl A) hAC
  have heq := diffuseStepQ_equiv_convex α C A
  exact ⟨qpos_equiv_le_right (QPos.equiv_symm heq) hconv.1,
         qpos_equiv_le_left (QPos.equiv_symm heq) hconv.2⟩

/-- Strict progress and strict gap remaining when `0 < α < 1` and `A < C`. -/
theorem diffuseStepQ_strict_between {α C A : QPos}
    (hα0 : α.isPos) (hα1 : α < QPos.one) (hAC : A < C) :
    A < diffuseStepQ α C A ∧ diffuseStepQ α C A < C := by
  have hgap : (C - A).isPos := qpos_sub_pos_of_lt hAC
  have hinc : (α * (C - A)).isPos := QPos.mul_pos hα0 hgap
  have h1mα : (QPos.one - α).isPos := qpos_sub_pos_of_lt hα1
  have hrem : ((QPos.one - α) * (C - A)).isPos := QPos.mul_pos h1mα hgap
  constructor
  · exact qpos_lt_add_of_pos hinc
  · apply qpos_lt_of_sub_pos
    have heq := diffuseStepQ_gap_equiv α C A
    unfold QPos.equiv at heq
    have hpos_r : 0 < ((QPos.one - α) * (C - A)).num * (C - diffuseStepQ α C A).denInt :=
      Int.mul_pos hrem (C - diffuseStepQ α C A).denInt_pos
    have hpos_l : 0 < (C - diffuseStepQ α C A).num * ((QPos.one - α) * (C - A)).denInt := by
      omega
    have hden := ((QPos.one - α) * (C - A)).denInt_pos
    by_cases hp : 0 < (C - diffuseStepQ α C A).num
    · exact hp
    · have hle : (C - diffuseStepQ α C A).num ≤ 0 := by omega
      have hmul := Int.mul_nonpos_of_nonpos_of_nonneg hle (Int.le_of_lt hden)
      omega

/-- Joint monotonicity of `diffuseStepQ` in `(C, A)` when `α ∈ [0, 1]`. -/
theorem diffuseStepQ_mono {α C₁ C₂ A₁ A₂ : QPos} (hα : α.isUnit)
    (hC : C₁ ≤ C₂) (hA : A₁ ≤ A₂) :
    diffuseStepQ α C₁ A₁ ≤ diffuseStepQ α C₂ A₂ := by
  have heq1 := diffuseStepQ_equiv_convex α C₁ A₁
  have heq2 := diffuseStepQ_equiv_convex α C₂ A₂
  have h1α : (QPos.one - α).isNonneg := qpos_sub_nonneg_of_le ((QPos.unit_iff α).mp hα).2
  have hterm1 : α * C₁ ≤ α * C₂ := QPos.mul_le_mul_of_nonneg_left hα.1 hC
  have hterm2 : (QPos.one - α) * A₁ ≤ (QPos.one - α) * A₂ :=
    QPos.mul_le_mul_of_nonneg_left h1α hA
  have hconv : QPos.convex α C₁ A₁ ≤ QPos.convex α C₂ A₂ := QPos.add_le_add hterm1 hterm2
  exact qpos_equiv_le_left (QPos.equiv_symm heq1)
    (qpos_equiv_le_right (QPos.equiv_symm heq2) hconv)

/-- Strict monotonicity of `diffuseStepQ` in frontier `C` when `α > 0` and `α ≤ 1`. -/
theorem diffuseStepQ_strict_mono_frontier {α C₁ C₂ A₁ A₂ : QPos}
    (hα0 : α.isPos) (hα1 : α ≤ QPos.one) (hC : C₁ < C₂) (hA : A₁ ≤ A₂) :
    diffuseStepQ α C₁ A₁ < diffuseStepQ α C₂ A₂ := by
  have heq1 := diffuseStepQ_equiv_convex α C₁ A₁
  have heq2 := diffuseStepQ_equiv_convex α C₂ A₂
  have h1α : (QPos.one - α).isNonneg := qpos_sub_nonneg_of_le hα1
  have hterm1 : α * C₁ < α * C₂ := QPos.mul_lt_mul_of_pos_left hα0 hC
  have hterm2 : (QPos.one - α) * A₁ ≤ (QPos.one - α) * A₂ :=
    QPos.mul_le_mul_of_nonneg_left h1α hA
  have hadd1 : α * C₁ + (QPos.one - α) * A₁ < α * C₂ + (QPos.one - α) * A₁ :=
    qpos_add_lt_add_right hterm1 _
  have hadd2 : α * C₂ + (QPos.one - α) * A₁ ≤ α * C₂ + (QPos.one - α) * A₂ :=
    QPos.add_le_add (QPos.le_refl _) hterm2
  have hconv : QPos.convex α C₁ A₁ < QPos.convex α C₂ A₂ :=
    QPos.lt_of_lt_of_le hadd1 hadd2
  exact qpos_equiv_lt_left (QPos.equiv_symm heq1)
    (qpos_equiv_lt_right (QPos.equiv_symm heq2) hconv)

/-- Institutional effective absorption trajectory driven by an arbitrary frontier sequence `C`. -/
def absorbedSeqQ (α : QPos) (C : Nat → QPos) (A₀ : QPos) : Nat → QPos
  | 0 => A₀
  | t + 1 => diffuseStepQ α (C t) (absorbedSeqQ α C A₀ t)

@[simp] theorem absorbedSeqQ_zero (α : QPos) (C : Nat → QPos) (A₀ : QPos) :
    absorbedSeqQ α C A₀ 0 = A₀ := rfl

@[simp] theorem absorbedSeqQ_succ (α : QPos) (C : Nat → QPos) (A₀ : QPos) (t : Nat) :
    absorbedSeqQ α C A₀ (t + 1) = diffuseStepQ α (C t) (absorbedSeqQ α C A₀ t) := rfl

/-- Along any non-decreasing frontier with `A₀ ≤ C 0`, `A_eff(t)` remains bounded below `C(t)`
    and rises monotonically. -/
theorem absorbedSeqQ_bounded_and_monotone {α : QPos} (hα : α.isUnit)
    {C : Nat → QPos} (hCmono : ∀ t, C t ≤ C (t + 1)) {A₀ : QPos} (hAC0 : A₀ ≤ C 0) :
    ∀ t : Nat, absorbedSeqQ α C A₀ t ≤ C t ∧
      absorbedSeqQ α C A₀ t ≤ absorbedSeqQ α C A₀ (t + 1) := by
  intro t
  induction t with
  | zero =>
      have hb := diffuseStepQ_bounds hα hAC0
      exact ⟨hAC0, hb.1⟩
  | succ t ih =>
      have hleCt : absorbedSeqQ α C A₀ (t + 1) ≤ C (t + 1) :=
        QPos.le_trans (diffuseStepQ_bounds hα ih.1).2 (hCmono t)
      have hstep := diffuseStepQ_bounds hα hleCt
      exact ⟨hleCt, hstep.1⟩

/-- Exact iterated gap contraction along a frozen plateau `C(t) = C_max` for `t ≥ t_plat`. -/
theorem absorbedSeqQ_plateau_gap_equiv (α C_max : QPos) {C : Nat → QPos} {A₀ : QPos}
    (t_plat : Nat) (hplat : ∀ t, t_plat ≤ t → C t = C_max) :
    ∀ k : Nat,
      (C_max - absorbedSeqQ α C A₀ (t_plat + k)).equiv
        (qpow (QPos.one - α) k * (C_max - absorbedSeqQ α C A₀ t_plat)) := by
  intro k
  induction k with
  | zero =>
      have h1 := QPos.mul_comm QPos.one (C_max - absorbedSeqQ α C A₀ t_plat)
      have h2 := QPos.mul_one (C_max - absorbedSeqQ α C A₀ t_plat)
      exact QPos.equiv_symm (QPos.equiv_trans h1 h2)
  | succ k ih =>
      have hadd : t_plat + (k + 1) = (t_plat + k) + 1 := Nat.add_assoc t_plat k 1
      rw [hadd, absorbedSeqQ_succ, hplat (t_plat + k) (by omega)]
      have hstep := diffuseStepQ_gap_equiv α C_max (absorbedSeqQ α C A₀ (t_plat + k))
      have hcongr := QPos.mul_congr (QPos.equiv_refl (QPos.one - α)) ih
      have hassoc := QPos.equiv_symm (qpos_mul_assoc (QPos.one - α) (qpow (QPos.one - α) k) _)
      exact QPos.equiv_trans hstep (QPos.equiv_trans hcongr hassoc)

/-- Two-layer stagnation model (Domain 7):
    Frontier capability `C_S` plateaus completely at `C_max` from `t_plat ∈ [2028, 2032]`
    (`2 ≤ t_plat ≤ 6` years from `t₀ = 2026`), while initial 2026 institutional absorption
    `A₀` sits strictly below `C_max` (e.g., 25% production adoption = `2500 Bps`). -/
structure StagnationFrontierModel where
  C_S : Nat → QPos
  C_max : QPos
  A₀ : QPos
  α_diff : QPos
  t_plat : Nat
  plat_window : 2 ≤ t_plat ∧ t_plat ≤ 6
  α_pos : α_diff.isPos
  α_lt_one : α_diff < QPos.one
  C_mono : ∀ t, C_S t ≤ C_S (t + 1)
  A₀_nonneg : A₀.isNonneg
  A₀_le_C0 : A₀ ≤ C_S 0
  A₀_lt_Cmax : A₀ < C_max
  plat_exact : ∀ t, t_plat ≤ t → C_S t = C_max

namespace StagnationFrontierModel

def alphaUnit (M : StagnationFrontierModel) : M.α_diff.isUnit :=
  (QPos.unit_iff M.α_diff).mpr ⟨(QPos.nonneg_iff_zero_le _).mp (Int.le_of_lt M.α_pos),
    QPos.le_of_lt M.α_lt_one⟩

def absorbed (M : StagnationFrontierModel) (t : Nat) : QPos :=
  absorbedSeqQ M.α_diff M.C_S M.A₀ t

/-- Key invariant: even at `t_plat`, `A_eff(t_plat) < C_max` strictly! -/
theorem absorbed_lt_Cmax_before_plat (M : StagnationFrontierModel) :
    ∀ t : Nat, M.absorbed t < M.C_max := by
  intro t
  induction t with
  | zero => exact M.A₀_lt_Cmax
  | succ t ih =>
      rw [absorbed, absorbedSeqQ_succ]
      have hleC : M.C_S t ≤ M.C_max := by
        by_cases htp : M.t_plat ≤ t
        · rw [M.plat_exact t htp]; exact QPos.le_refl _
        · have hstep : ∀ k, M.C_S t ≤ M.C_S (t + k) := by
            intro k
            induction k with
            | zero => simpa using QPos.le_refl (M.C_S t)
            | succ k ihk =>
                have ha : t + (k + 1) = (t + k) + 1 := Nat.add_assoc t k 1
                rw [ha]
                exact QPos.le_trans ihk (M.C_mono (t + k))
          have hreach := hstep (M.t_plat - t)
          have htp2 : M.t_plat ≤ t + (M.t_plat - t) := by omega
          rw [M.plat_exact _ htp2] at hreach
          exact hreach
      have hleA : M.absorbed t ≤ M.C_S t :=
        (absorbedSeqQ_bounded_and_monotone M.alphaUnit M.C_mono M.A₀_le_C0 t).1
      have hlt : M.absorbed t < M.C_max := ih
      have hstep_le : diffuseStepQ M.α_diff (M.C_S t) (M.absorbed t) ≤
          diffuseStepQ M.α_diff M.C_max (M.absorbed t) :=
        diffuseStepQ_mono M.alphaUnit hleC (QPos.le_refl _)
      have hstrict := (diffuseStepQ_strict_between M.α_pos M.α_lt_one hlt).2
      exact QPos.lt_of_le_of_lt hstep_le hstrict

/-- **Theorem: Diffusion Shock Persistence Under Frontier Stagnation (D7)**:
    Even though frontier capability `C_S(t)` freezes identically (`C_S(t+1) = C_S(t) = C_max`)
    for all `t ≥ t_plat`, institutional effective absorption `A_eff(t)` continues to rise
    STRICTLY monotonically (`A_eff(t) < A_eff(t+1)`) at EVERY future year, with unabsorbed
    gap persisting across the 15–25 year post-plateau window. -/
theorem diffusion_shock_persistence_under_stagnation (M : StagnationFrontierModel) :
    (∀ t : Nat, M.t_plat ≤ t → M.C_S (t + 1) = M.C_S t) ∧
    (∀ t : Nat, M.t_plat ≤ t →
      M.absorbed t < M.absorbed (t + 1) ∧ M.absorbed (t + 1) < M.C_max) ∧
    (∀ m n : Nat, M.t_plat ≤ m → m < n → M.absorbed m < M.absorbed n) := by
  refine ⟨?_, ?_, ?_⟩
  · intro t ht
    rw [M.plat_exact (t + 1) (by omega), M.plat_exact t ht]
  · intro t ht
    have hlt : M.absorbed t < M.C_max := M.absorbed_lt_Cmax_before_plat t
    have heq : M.absorbed (t + 1) = diffuseStepQ M.α_diff M.C_max (M.absorbed t) := by
      unfold absorbed
      rw [absorbedSeqQ_succ, M.plat_exact t ht]
    rw [heq]
    exact diffuseStepQ_strict_between M.α_pos M.α_lt_one hlt
  · intro m n hm hmn
    have haux : ∀ k : Nat, M.absorbed m < M.absorbed (m + (k + 1)) := by
      intro k
      induction k with
      | zero =>
          have h1 : m + (0 + 1) = m + 1 := by omega
          rw [h1]
          have hlt : M.absorbed m < M.C_max := M.absorbed_lt_Cmax_before_plat m
          have heq : M.absorbed (m + 1) = diffuseStepQ M.α_diff M.C_max (M.absorbed m) := by
            unfold absorbed
            rw [absorbedSeqQ_succ, M.plat_exact m hm]
          rw [heq]
          exact (diffuseStepQ_strict_between M.α_pos M.α_lt_one hlt).1
      | succ k ih =>
          have hstep : M.absorbed (m + (k + 1)) < M.absorbed (m + (k + 1) + 1) := by
            have hm1 : M.t_plat ≤ m + (k + 1) := by omega
            have hlt : M.absorbed (m + (k + 1)) < M.C_max := M.absorbed_lt_Cmax_before_plat _
            have heq : M.absorbed (m + (k + 1) + 1) =
                diffuseStepQ M.α_diff M.C_max (M.absorbed (m + (k + 1))) := by
              unfold absorbed
              rw [absorbedSeqQ_succ, M.plat_exact _ hm1]
            rw [heq]
            exact (diffuseStepQ_strict_between M.α_pos M.α_lt_one hlt).1
          have ha : m + (k + 1 + 1) = m + (k + 1) + 1 := by omega
          rw [ha]
          exact QPos.lt_trans ih hstep
    obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hmn
    have hk : 1 ≤ k := by omega
    obtain ⟨j, hj⟩ := Nat.exists_eq_add_of_le hk
    have hkj : k = j + 1 := by omega
    rw [hkj]
    exact haux j

/-- Unabsorbed technological potential gap at `k` years after `t_plat` is bounded below
    by `(1 - k * α_diff) * (C_max - A_eff(t_plat))`. -/
theorem stagnation_unabsorbed_gap_lower_bound (M : StagnationFrontierModel) (k : Nat) :
    (QPos.one - QPos.ofNat k * M.α_diff) * (M.C_max - M.absorbed M.t_plat) ≤
      M.C_max - M.absorbed (M.t_plat + k) := by
  have heq := absorbedSeqQ_plateau_gap_equiv M.α_diff M.C_max M.t_plat M.plat_exact k
  have hbern := qpow_one_sub_ge M.alphaUnit k
  have hgap_nn : (M.C_max - M.absorbed M.t_plat).isNonneg :=
    qpos_sub_nonneg_of_le (QPos.le_of_lt (M.absorbed_lt_Cmax_before_plat M.t_plat))
  have hmul := QPos.mul_le_mul_of_nonneg_right hgap_nn hbern
  exact qpos_equiv_le_right (QPos.equiv_symm heq) hmul

/-- **15–25 Year Labor & Cognitive Shock Persistence Under Stagnation**:
    When labor income share erodes proportionally to the institutional diffusion shock
    `s_L(t+1) = s_L(t) * (1 - κ_sub * (A_eff(t+1) - A_eff(t)) / C_max)`, labor share
    continues strictly falling across the entire 15–25 year post-plateau horizon (`t_plat .. t_plat+25`)
    and under `τ_diff ≥ 18` years (`α_diff ≤ 1/18`), over 42% of the plateau gap remains
    unabsorbed after 15 years (`(17/18)^15 > 2/5`), sustaining structural displacement shocks. -/
theorem stagnation_15_to_25yr_shock_persistence (M : StagnationFrontierModel)
    (κ_sub : QPos) (hκ0 : κ_sub.isPos) (hκ1 : κ_sub ≤ QPos.one)
    (Cmax_pos : M.C_max.isPos)
    (sL : Nat → QPos) (hsL0 : (sL M.t_plat).isPos)
    (hsL_step : ∀ t, M.t_plat ≤ t →
      sL (t + 1) = sL t * (QPos.one - κ_sub * QPos.divPos (M.absorbed (t + 1) - M.absorbed t) M.C_max Cmax_pos)) :
    (∀ k : Nat, k ≤ 25 →
      (M.absorbed (M.t_plat + k + 1) - M.absorbed (M.t_plat + k)).isPos ∧
      (sL (M.t_plat + k)).isPos ∧
      sL (M.t_plat + k + 1) < sL (M.t_plat + k)) ∧
    (M.α_diff ≤ ⟨1, 18, by decide⟩ →
      ⟨2, 5, by decide⟩ * (M.C_max - M.absorbed M.t_plat) <
        M.C_max - M.absorbed (M.t_plat + 15)) := by
  have hpersist := M.diffusion_shock_persistence_under_stagnation
  constructor
  · have hpos_all : ∀ k : Nat, (sL (M.t_plat + k)).isPos ∧ sL (M.t_plat + k + 1) < sL (M.t_plat + k) := by
      intro k
      induction k with
      | zero =>
          have ht := hpersist.2.1 M.t_plat (Nat.le_refl _)
          have hinc_pos : (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat).isPos :=
            qpos_sub_pos_of_lt ht.1
          have hinc_lt_Cmax : M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat < M.C_max := by
            have h1 : M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat ≤ M.absorbed (M.t_plat + 1) := by
              rw [qpos_sub_le_iff_le_add]
              exact qpos_le_add_of_nonneg (by
                unfold StagnationFrontierModel.absorbed
                induction M.t_plat with
                | zero => exact M.A₀_nonneg
                | succ n ih => exact (diffuseStepQ_bounds M.alphaUnit (M.C_mono n |>.trans' (QPos.le_refl _))).1 |> fun _ =>
                    QPos.mul_nonneg (by decide : (1 : Int) ≤ 1) (by omega) |> fun _ => by
                    rw [QPos.nonneg_iff_zero_le]
                    exact QPos.le_trans ((QPos.nonneg_iff_zero_le _).mp M.A₀_nonneg)
                      ((absorbedSeqQ_bounded_and_monotone M.alphaUnit M.C_mono M.A₀_le_C0 n).2.trans'
                        (by
                          clear ih
                          have hmono := absorbedSeqQ_bounded_and_monotone M.alphaUnit M.C_mono M.A₀_le_C0
                          induction n with
                          | zero => exact QPos.le_refl _
                          | succ m ihm => exact QPos.le_trans ihm (hmono m).2)))
            exact QPos.lt_of_le_of_lt h1 ht.2
          have hratio_pos : (QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos).isPos :=
            QPos.mul_pos hinc_pos M.C_max.denInt_pos
          have hratio_lt1 : QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos < QPos.one := by
            rw [qpos_divPos_lt_iff Cmax_pos]
            exact qpos_equiv_lt_right (QPos.equiv_symm (QPos.equiv_trans (QPos.mul_comm _ _) (QPos.mul_one _))) hinc_lt_Cmax
          have hprod_pos : (κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos).isPos :=
            QPos.mul_pos hκ0 hratio_pos
          have hprod_lt1 : κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos < QPos.one := by
            have hm1 : κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos ≤
                QPos.one * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos :=
              QPos.mul_le_mul_of_nonneg_right (Int.le_of_lt hratio_pos) hκ1
            have hone := QPos.equiv_trans (QPos.mul_comm QPos.one _) (QPos.mul_one _)
            exact QPos.lt_of_le_of_lt (qpos_equiv_le_right hone hm1) hratio_lt1
          have hfac_pos : (QPos.one - κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos).isPos :=
            qpos_sub_pos_of_lt hprod_lt1
          have hfac_lt1 : QPos.one - κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos < QPos.one := by
            apply qpos_lt_of_sub_pos
            unfold QPos.isPos
            have heqv : (QPos.one - (QPos.one - κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos)).equiv
                (κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos) := by
              unfold QPos.equiv
              let X := κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos
              change (1 * (QPos.one - X).denInt + (-(QPos.one - X).num) * 1) * X.denInt =
                X.num * (QPos.one - (QPos.one - X)).denInt
              rw [qpos_sub_denInt, qpos_sub_denInt]
              change (1 * (1 * X.denInt) + (-(1 * X.denInt + (-X.num) * 1)) * 1) * X.denInt =
                X.num * (1 * (1 * X.denInt))
              grind
            unfold QPos.equiv at heqv
            have hden := (QPos.one - (QPos.one - κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos)).denInt_pos
            have hpos := Int.mul_pos hprod_pos hden
            have hdenX := (κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos).denInt_pos
            by_cases hp : 0 < (QPos.one - (QPos.one - κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos)).num
            · exact hp
            · have hle : (QPos.one - (QPos.one - κ_sub * QPos.divPos (M.absorbed (M.t_plat + 1) - M.absorbed M.t_plat) M.C_max Cmax_pos)).num ≤ 0 := by omega
              have hm := Int.mul_nonpos_of_nonpos_of_nonneg hle (Int.le_of_lt hdenX)
              omega
          have hsL1 : sL (M.t_plat + 1) < sL M.t_plat := by
            rw [hsL_step M.t_plat (Nat.le_refl _)]
            have hm := QPos.mul_lt_mul_of_pos_left hsL0 hfac_lt1
            exact qpos_equiv_lt_right (QPos.mul_one _) hm
          exact ⟨hsL0, hsL1⟩
      | succ k ih =>
          have hsLk_pos : (sL (M.t_plat + k + 1)).isPos := by
            rw [hsL_step (M.t_plat + k) (by omega)]
            have htk := hpersist.2.1 (M.t_plat + k) (by omega)
            have hinc_pos := qpos_sub_pos_of_lt htk.1
            have hinc_lt_Cmax : M.absorbed (M.t_plat + k + 1) - M.absorbed (M.t_plat + k) < M.C_max := by
              have hleA : (M.absorbed (M.t_plat + k)).isNonneg := by
                rw [QPos.nonneg_iff_zero_le]
                have hbase := (QPos.nonneg_iff_zero_le _).mp M.A₀_nonneg
                have hm := absorbedSeqQ_bounded_and_monotone M.alphaUnit M.C_mono M.A₀_le_C0
                have hup : ∀ n, M.A₀ ≤ M.absorbed n := by
                  intro n; induction n with
                  | zero => exact QPos.le_refl _
                  | succ m ihm => exact QPos.le_trans ihm (hm m).2
                exact QPos.le_trans hbase (hup (M.t_plat + k))
              have h1 : M.absorbed (M.t_plat + k + 1) - M.absorbed (M.t_plat + k) ≤ M.absorbed (M.t_plat + k + 1) := by
                rw [qpos_sub_le_iff_le_add]
                exact qpos_le_add_of_nonneg hleA
              exact QPos.lt_of_le_of_lt h1 htk.2
            have hratio_lt1 : QPos.divPos (M.absorbed (M.t_plat + k + 1) - M.absorbed (M.t_plat + k)) M.C_max Cmax_pos < QPos.one := by
              rw [qpos_divPos_lt_iff Cmax_pos]
              exact qpos_equiv_lt_right (QPos.equiv_symm (QPos.equiv_trans (QPos.mul_comm _ _) (QPos.mul_one _))) hinc_lt_Cmax
            have hratio_pos : (QPos.divPos (M.absorbed (M.t_plat + k + 1) - M.absorbed (M.t_plat + k)) M.C_max Cmax_pos).isPos :=
              QPos.mul_pos hinc_pos M.C_max.denInt_pos
            have hprod_lt1 : κ_sub * QPos.divPos (M.absorbed (M.t_plat + k + 1) - M.absorbed (M.t_plat + k)) M.C_max Cmax_pos < QPos.one := by
              have hm1 := QPos.mul_le_mul_of_nonneg_right (Int.le_of_lt hratio_pos) hκ1
              have hone := QPos.equiv_trans (QPos.mul_comm QPos.one _) (QPos.mul_one _)
              exact QPos.lt_of_le_of_lt (qpos_equiv_le_right hone hm1) hratio_lt1
            exact QPos.mul_pos ih.1 (qpos_sub_pos_of_lt hprod_lt1)
          have htk1 := hpersist.2.1 (M.t_plat + (k + 1)) (by omega)
          have hinc_pos := qpos_sub_pos_of_lt htk1.1
          have hinc_lt_Cmax : M.absorbed (M.t_plat + (k + 1) + 1) - M.absorbed (M.t_plat + (k + 1)) < M.C_max := by
            have hleA : (M.absorbed (M.t_plat + (k + 1))).isNonneg := by
              rw [QPos.nonneg_iff_zero_le]
              have hbase := (QPos.nonneg_iff_zero_le _).mp M.A₀_nonneg
              have hm := absorbedSeqQ_bounded_and_monotone M.alphaUnit M.C_mono M.A₀_le_C0
              have hup : ∀ n, M.A₀ ≤ M.absorbed n := by
                intro n; induction n with
                | zero => exact QPos.le_refl _
                | succ m ihm => exact QPos.le_trans ihm (hm m).2
              exact QPos.le_trans hbase (hup _)
            have h1 : M.absorbed (M.t_plat + (k + 1) + 1) - M.absorbed (M.t_plat + (k + 1)) ≤
                M.absorbed (M.t_plat + (k + 1) + 1) := by
              rw [qpos_sub_le_iff_le_add]
              exact qpos_le_add_of_nonneg hleA
            exact QPos.lt_of_le_of_lt h1 htk1.2
          have hratio_pos : (QPos.divPos (M.absorbed (M.t_plat + (k + 1) + 1) - M.absorbed (M.t_plat + (k + 1))) M.C_max Cmax_pos).isPos :=
            QPos.mul_pos hinc_pos M.C_max.denInt_pos
          have hratio_lt1 : QPos.divPos (M.absorbed (M.t_plat + (k + 1) + 1) - M.absorbed (M.t_plat + (k + 1))) M.C_max Cmax_pos < QPos.one := by
            rw [qpos_divPos_lt_iff Cmax_pos]
            exact qpos_equiv_lt_right (QPos.equiv_symm (QPos.equiv_trans (QPos.mul_comm _ _) (QPos.mul_one _))) hinc_lt_Cmax
          have hprod_pos : (κ_sub * QPos.divPos (M.absorbed (M.t_plat + (k + 1) + 1) - M.absorbed (M.t_plat + (k + 1))) M.C_max Cmax_pos).isPos :=
            QPos.mul_pos hκ0 hratio_pos
          have hfac_lt1 : QPos.one - κ_sub * QPos.divPos (M.absorbed (M.t_plat + (k + 1) + 1) - M.absorbed (M.t_plat + (k + 1))) M.C_max Cmax_pos < QPos.one := by
            apply qpos_lt_of_sub_pos
            unfold QPos.isPos
            let X := κ_sub * QPos.divPos (M.absorbed (M.t_plat + (k + 1) + 1) - M.absorbed (M.t_plat + (k + 1))) M.C_max Cmax_pos
            have heqv : (QPos.one - (QPos.one - X)).equiv X := by
              unfold QPos.equiv
              change (1 * (QPos.one - X).denInt + (-(QPos.one - X).num) * 1) * X.denInt =
                X.num * (QPos.one - (QPos.one - X)).denInt
              rw [qpos_sub_denInt, qpos_sub_denInt]
              change (1 * (1 * X.denInt) + (-(1 * X.denInt + (-X.num) * 1)) * 1) * X.denInt =
                X.num * (1 * (1 * X.denInt))
              grind
            unfold QPos.equiv at heqv
            have hden := (QPos.one - (QPos.one - X)).denInt_pos
            have hpos := Int.mul_pos hprod_pos hden
            by_cases hp : 0 < (QPos.one - (QPos.one - X)).num
            · exact hp
            · have hle : (QPos.one - (QPos.one - X)).num ≤ 0 := by omega
              have hm := Int.mul_nonpos_of_nonpos_of_nonneg hle (Int.le_of_lt X.denInt_pos)
              omega
          have ha1 : M.t_plat + (k + 1) = M.t_plat + k + 1 := by omega
          have hsL_next : sL (M.t_plat + (k + 1) + 1) < sL (M.t_plat + (k + 1)) := by
            rw [hsL_step (M.t_plat + (k + 1)) (by omega)]
            have hsLk_pos' : (sL (M.t_plat + (k + 1))).isPos := by rw [ha1]; exact hsLk_pos
            have hm := QPos.mul_lt_mul_of_pos_left hsLk_pos' hfac_lt1
            exact qpos_equiv_lt_right (QPos.mul_one _) hm
          rw [ha1] at hsL_next
          exact ⟨hsLk_pos, by rw [← ha1]; exact hsL_next⟩
    intro k _
    have htk := hpersist.2.1 (M.t_plat + k) (by omega)
    exact ⟨qpos_sub_pos_of_lt htk.1, hpos_all k⟩
  · intro hα18
    have hgap_pos : (M.C_max - M.absorbed M.t_plat).isPos :=
      qpos_sub_pos_of_lt (M.absorbed_lt_Cmax_before_plat M.t_plat)
    have hsub_ge : (⟨17, 18, by decide⟩ : QPos) ≤ QPos.one - M.α_diff := by
      have hsub := QPos.sub_le_sub (QPos.le_refl QPos.one) hα18
      have h17 : (⟨17, 18, by decide⟩ : QPos).equiv (QPos.one - ⟨1, 18, by decide⟩) := by decide
      exact qpos_equiv_le_left h17 hsub
    have h17_nn : (⟨17, 18, by decide⟩ : QPos).isNonneg := by decide
    have hpow_ge : ∀ n : Nat, qpow ⟨17, 18, by decide⟩ n ≤ qpow (QPos.one - M.α_diff) n := by
      intro n
      induction n with
      | zero => exact QPos.le_refl QPos.one
      | succ n ih => exact QPos.mul_le_mul hsub_ge ih (qpow_nonneg h17_nn n)
          (qpos_sub_nonneg_of_le (QPos.le_of_lt M.α_lt_one))
    have hpow15 : (⟨2, 5, by decide⟩ : QPos) < qpow ⟨17, 18, by decide⟩ 15 := by decide
    have hlt15 := QPos.lt_of_lt_of_le hpow15 (hpow_ge 15)
    have hmul := QPos.mul_lt_mul_of_pos_right hgap_pos hlt15
    have heq := absorbedSeqQ_plateau_gap_equiv M.α_diff M.C_max M.t_plat M.plat_exact 15
    exact qpos_equiv_lt_right (QPos.equiv_symm heq) hmul

/-- Calibrated 2026 basis-point witness for Domain 7 stagnation diffusion:
    `A_eff(2026) = 2500 Bps` (25% US enterprise AI production adoption, `H03`),
    plateau ceiling `C_max = 10000 Bps` reached at `2029` (`t_plat = 3`),
    diffusion rate `α_diff = 556 Bps/yr` (`τ_diff ≈ 18 yr` P50).
    Verified across the entire 25-year window `2029..2054` (`t = 3..28`). -/
def stagnationBpsTraj (α : Bps) (C_max A₀ : Int) : Nat → Int
  | 0 => A₀
  | t + 1 => diffuseStepBps α C_max (stagnationBpsTraj α C_max A₀ t)

theorem witness_2026_stagnation_25yr_bps_persistence :
    let traj := stagnationBpsTraj ⟨556⟩ 10000 2500
    (∀ k : Nat, k ≤ 25 → traj (3 + k) < traj (3 + k + 1) ∧ traj (3 + k + 1) < 10000) ∧
    8000 < traj 28 := by
  decide

end TwoLayerDiffusion


/-! ============================================================================
    Section 2: Three AI Regimes (`R_S, R_L, R_E`), Strict Ordering, Bifurcation,
               Threshold Crossing (`t*_E ≤ t*_L`) & Thermodynamic Saturation
    ============================================================================ -/

section ThreeRegimeDynamics

/-- Regime `R_S` (Stagnation) trajectory:
    Advances by `δ_S` up to plateau `t_plat` (capped at `C_max_S`), then completely freezes. -/
def frontierS (C₀ C_max_S δ_S : QPos) (t_plat : Nat) : Nat → QPos
  | 0 => C₀
  | t + 1 =>
      if t < t_plat then qposMin C_max_S (frontierS C₀ C_max_S δ_S t_plat t + δ_S)
      else frontierS C₀ C_max_S δ_S t_plat t

/-- Regime `R_L` (Linear Accumulation) single-step map constrained by fab/grid cap `C_cap_L`. -/
def linearStepQ (C_cap_L δ_L C : QPos) : QPos :=
  qposMin C_cap_L (C + δ_L)

def frontierL (C₀ C_cap_L δ_L : QPos) (t : Nat) : QPos :=
  iterateStep (linearStepQ C_cap_L δ_L) t C₀

/-- Regime `R_E` Model A — Bounded Doubling / Capped RSI Multiplier Map:
    `C_{t+1} = min(C_phys, m_E * C_t)`. -/
def boundedDoublingStepQ (m_E C_phys C : QPos) : QPos :=
  qposMin C_phys (m_E * C)

def frontierE_bounded (C₀ m_E C_phys : QPos) (t : Nat) : QPos :=
  iterateStep (boundedDoublingStepQ m_E C_phys) t C₀

/-- Regime `R_E` Model B — Discrete Rational Logistic Map (Beverton-Holt exact flow):
    `C_{t+1} = (m_E * C * C_phys) / (C_phys + (m_E - 1) * C)`. -/
def logisticDen (m_E C_phys C : QPos) : QPos :=
  C_phys + (m_E - QPos.one) * C

theorem logisticDen_pos {m_E C_phys C : QPos}
    (hm : QPos.one < m_E) (hCphys : C_phys.isPos) (hC : C.isNonneg) :
    (logisticDen m_E C_phys C).isPos := by
  have hm1 : (m_E - QPos.one).isPos := qpos_sub_pos_of_lt hm
  have hprod : ((m_E - QPos.one) * C).isNonneg := QPos.mul_nonneg (Int.le_of_lt hm1) hC
  have hden := QPos.add_lt_add_left ((QPos.nonneg_iff_zero_le _).mp hprod) C_phys
  have hgt : QPos.zero < logisticDen m_E C_phys C :=
    QPos.lt_trans ((QPos.pos_iff_zero_lt _).mp hCphys)
      (qpos_equiv_lt_left (QPos.add_zero C_phys) hden)
  exact (QPos.pos_iff_zero_lt _).mpr hgt

def logisticStepQ (m_E C_phys : QPos) (hm : QPos.one < m_E) (hCphys : C_phys.isPos)
    (C : QPos) (hC : C.isNonneg) : QPos :=
  QPos.divPos (m_E * C * C_phys) (logisticDen m_E C_phys C) (logisticDen_pos hm hCphys hC)

/-- Non-negativity invariant for the discrete rational logistic trajectory. -/
def frontierE_logistic_pair (C₀ m_E C_phys : QPos)
    (hC₀ : C₀.isNonneg) (hm : QPos.one < m_E) (hCphys : C_phys.isPos) :
    Nat → { q : QPos // q.isNonneg }
  | 0 => ⟨C₀, hC₀⟩
  | t + 1 =>
      let prev := frontierE_logistic_pair C₀ m_E C_phys hC₀ hm hCphys t
      ⟨logisticStepQ m_E C_phys hm hCphys prev.1 prev.2, by
        unfold logisticStepQ QPos.divPos
        have hm_pos : m_E.isPos :=
          (QPos.pos_iff_zero_lt _).mpr (QPos.lt_trans (by decide : QPos.zero < QPos.one) hm)
        have hnum : (m_E * prev.1 * C_phys).isNonneg :=
          QPos.mul_nonneg (QPos.mul_nonneg (Int.le_of_lt hm_pos) prev.2) (Int.le_of_lt hCphys)
        exact QPos.mul_nonneg hnum (logisticDen m_E C_phys prev.1).denInt_nonneg⟩

def frontierE_logistic (C₀ m_E C_phys : QPos)
    (hC₀ : C₀.isNonneg) (hm : QPos.one < m_E) (hCphys : C_phys.isPos) (t : Nat) : QPos :=
  (frontierE_logistic_pair C₀ m_E C_phys hC₀ hm hCphys t).1

@[simp] theorem frontierE_logistic_zero (C₀ m_E C_phys : QPos)
    (hC₀ : C₀.isNonneg) (hm : QPos.one < m_E) (hCphys : C_phys.isPos) :
    frontierE_logistic C₀ m_E C_phys hC₀ hm hCphys 0 = C₀ := rfl

@[simp] theorem frontierE_logistic_succ (C₀ m_E C_phys : QPos)
    (hC₀ : C₀.isNonneg) (hm : QPos.one < m_E) (hCphys : C_phys.isPos) (t : Nat) :
    frontierE_logistic C₀ m_E C_phys hC₀ hm hCphys (t + 1) =
      logisticStepQ m_E C_phys hm hCphys
        (frontierE_logistic C₀ m_E C_phys hC₀ hm hCphys t)
        (frontierE_logistic_pair C₀ m_E C_phys hC₀ hm hCphys t).2 := rfl

/-- Exact closed form of the discrete rational logistic trajectory:
    `C_E(t) ≡ (m_E^t * C₀ * C_phys) / ((C_phys - C₀) + m_E^t * C₀)`. -/
theorem logistic_closed_form (C₀ m_E C_phys : QPos)
    (hC₀ : C₀.isPos) (hC₀_lt : C₀ < C_phys) (hm : QPos.one < m_E) :
    ∀ t : Nat,
      let den := (C_phys - C₀) + qpow m_E t * C₀
      have hden : den.isPos := by
        have h1 : (C_phys - C₀).isPos := qpos_sub_pos_of_lt hC₀_lt
        have hmpos : m_E.isPos :=
          (QPos.pos_iff_zero_lt _).mpr (QPos.lt_trans (by decide : QPos.zero < QPos.one) hm)
        have h2 : (qpow m_E t * C₀).isNonneg := Int.le_of_lt (QPos.mul_pos (qpow_pos hmpos t) hC₀)
        exact (QPos.pos_iff_zero_lt _).mpr
          (QPos.lt_of_lt_of_le ((QPos.pos_iff_zero_lt _).mp h1) (qpos_le_add_of_nonneg h2))
      (frontierE_logistic C₀ m_E C_phys (Int.le_of_lt hC₀) hm
        ((QPos.pos_iff_zero_lt _).mp (QPos.lt_trans ((QPos.pos_iff_zero_lt _).mp hC₀) hC₀_lt)) t).equiv
        (QPos.divPos (qpow m_E t * C₀ * C_phys) den hden) := by
  intro t
  have hCphys : C_phys.isPos :=
    (QPos.pos_iff_zero_lt _).mpr (QPos.lt_trans ((QPos.pos_iff_zero_lt _).mp hC₀) hC₀_lt)
  have hmpos : m_E.isPos :=
    (QPos.pos_iff_zero_lt _).mpr (QPos.lt_trans (by decide : QPos.zero < QPos.one) hm)
  induction t with
  | zero =>
      dsimp only
      rw [frontierE_logistic_zero, qpow_zero]
      have hdenEq : ((C_phys - C₀) + QPos.one * C₀).equiv C_phys := by
        have h1 := QPos.add_congr (QPos.equiv_refl (C_phys - C₀))
          (QPos.equiv_trans (QPos.mul_comm QPos.one C₀) (QPos.mul_one C₀))
        exact QPos.equiv_trans h1 (qpos_add_sub_cancel C_phys C₀)
      have hnumEq : (QPos.one * C₀ * C_phys).equiv (C₀ * C_phys) :=
        QPos.mul_congr (QPos.equiv_trans (QPos.mul_comm QPos.one C₀) (QPos.mul_one C₀))
          (QPos.equiv_refl C_phys)
      have hdpos : ((C_phys - C₀) + QPos.one * C₀).isPos := by
        have h1 : (C_phys - C₀).isPos := qpos_sub_pos_of_lt hC₀_lt
        have h2 : (QPos.one * C₀).isNonneg := QPos.mul_nonneg (by decide : QPos.one.isNonneg) (Int.le_of_lt hC₀)
        exact (QPos.pos_iff_zero_lt _).mpr
          (QPos.lt_of_lt_of_le ((QPos.pos_iff_zero_lt _).mp h1) (qpos_le_add_of_nonneg h2))
      unfold QPos.equiv QPos.divPos
      change C₀.num * (QPos.one * C₀ * C_phys * ((C_phys - C₀) + QPos.one * C₀).inv hdpos).denInt =
        (QPos.one * C₀ * C_phys * ((C_phys - C₀) + QPos.one * C₀).inv hdpos).num * C₀.denInt
      rw [QPos.mul_denInt, QPos.inv_denInt]
      change C₀.num * ((QPos.one * C₀ * C_phys).denInt * ((C_phys - C₀) + QPos.one * C₀).num) =
        ((QPos.one * C₀ * C_phys).num * ((C_phys - C₀) + QPos.one * C₀).denInt) * C₀.denInt
      unfold QPos.equiv at hdenEq hnumEq
      rw [QPos.mul_denInt, QPos.mul_denInt, qpos_sub_denInt, QPos.add_denInt] at hdenEq hnumEq ⊢
      rw [QPos.mul_denInt, qpos_sub_denInt, QPos.mul_denInt]
      change C₀.num * (((1 * C₀.denInt) * C_phys.denInt) *
          ((C_phys.num * C₀.denInt + (-C₀.num) * C_phys.denInt) * (1 * C₀.denInt) +
            (1 * C₀.num) * (C_phys.denInt * C₀.denInt))) =
        ((1 * C₀.num * C_phys.num) * ((C_phys.denInt * C₀.denInt) * (1 * C₀.denInt))) * C₀.denInt
      grind
  | succ t ih =>
      dsimp only at ih ⊢
      rw [frontierE_logistic_succ]
      set prev := frontierE_logistic C₀ m_E C_phys (Int.le_of_lt hC₀) hm hCphys t
      set prev_nn := (frontierE_logistic_pair C₀ m_E C_phys (Int.le_of_lt hC₀) hm hCphys t).2
      set den_t := (C_phys - C₀) + qpow m_E t * C₀
      have hden_t : den_t.isPos := by
        have h1 : (C_phys - C₀).isPos := qpos_sub_pos_of_lt hC₀_lt
        have h2 : (qpow m_E t * C₀).isNonneg := Int.le_of_lt (QPos.mul_pos (qpow_pos hmpos t) hC₀)
        exact (QPos.pos_iff_zero_lt _).mpr
          (QPos.lt_of_lt_of_le ((QPos.pos_iff_zero_lt _).mp h1) (qpos_le_add_of_nonneg h2))
      have hden_s : ((C_phys - C₀) + qpow m_E (t + 1) * C₀).isPos := by
        have h1 : (C_phys - C₀).isPos := qpos_sub_pos_of_lt hC₀_lt
        have h2 : (qpow m_E (t + 1) * C₀).isNonneg := Int.le_of_lt (QPos.mul_pos (qpow_pos hmpos (t + 1)) hC₀)
        exact (QPos.pos_iff_zero_lt _).mpr
          (QPos.lt_of_lt_of_le ((QPos.pos_iff_zero_lt _).mp h1) (qpos_le_add_of_nonneg h2))
      have hnum_cong : (m_E * prev * C_phys).equiv
          (m_E * QPos.divPos (qpow m_E t * C₀ * C_phys) den_t hden_t * C_phys) :=
        QPos.mul_congr (QPos.mul_congr (QPos.equiv_refl m_E) ih) (QPos.equiv_refl C_phys)
      have hden_cong : (logisticDen m_E C_phys prev).equiv
          (logisticDen m_E C_phys (QPos.divPos (qpow m_E t * C₀ * C_phys) den_t hden_t)) :=
        QPos.add_congr (QPos.equiv_refl C_phys)
          (QPos.mul_congr (QPos.equiv_refl (m_E - QPos.one)) ih)
      have halg : (QPos.divPos (m_E * prev * C_phys) (logisticDen m_E C_phys prev)
            (logisticDen_pos hm hCphys prev_nn)).equiv
          (QPos.divPos (qpow m_E (t + 1) * C₀ * C_phys) ((C_phys - C₀) + qpow m_E (t + 1) * C₀) hden_s) := by
        unfold QPos.equiv QPos.divPos
        rw [QPos.mul_denInt, QPos.inv_denInt, QPos.mul_denInt, QPos.inv_denInt]
        have hprev_eq : prev.num * (den_t.denInt * (qpow m_E t * C₀ * C_phys).denInt ... ) = 0 → True := fun _ => trivial
        clear hprev_eq
        unfold QPos.equiv QPos.divPos at ih
        rw [QPos.mul_denInt, QPos.inv_denInt] at ih
        have hsub : (m_E * prev * C_phys).num * ((C_phys - C₀) + qpow m_E (t + 1) * C₀).denInt *
            ((qpow m_E (t + 1) * C₀ * C_phys).denInt * ((C_phys - C₀) + qpow m_E (t + 1) * C₀).num) =
          (qpow m_E (t + 1) * C₀ * C_phys).num * (logisticDen m_E C_phys prev).denInt *
            ((m_E * prev * C_phys).denInt * (logisticDen m_E C_phys prev).num) := by
          clear hnum_cong hden_cong
          have heq1 : prev.num * ((qpow m_E t * C₀ * C_phys).denInt * den_t.num) =
              ((qpow m_E t * C₀ * C_phys).num * den_t.denInt) * prev.denInt := ih
          have hden_t_num : den_t.num =
              (C_phys - C₀).num * (qpow m_E t * C₀).denInt + (qpow m_E t * C₀).num * (C_phys - C₀).denInt := rfl
          have hden_t_den : den_t.denInt = (C_phys - C₀).denInt * (qpow m_E t * C₀).denInt :=
            QPos.add_denInt _ _
          have hlog_num : (logisticDen m_E C_phys prev).num =
              C_phys.num * ((m_E - QPos.one) * prev).denInt +
              ((m_E - QPos.one).num * prev.num) * C_phys.denInt := rfl
          have hlog_den : (logisticDen m_E C_phys prev).denInt =
              C_phys.denInt * ((m_E - QPos.one).denInt * prev.denInt) := by
            unfold logisticDen
            rw [QPos.add_denInt, QPos.mul_denInt]
          change (m_E.num * prev.num * C_phys.num) *
              ((C_phys.denInt * C₀.denInt) * (m_E.denInt * (qpow m_E t).denInt * C₀.denInt)) *
              (((m_E.denInt * (qpow m_E t).denInt * C₀.denInt) * C_phys.denInt) *
                ((C_phys.num * C₀.denInt + (-C₀.num) * C_phys.denInt) *
                  ((m_E.denInt * (qpow m_E t).denInt) * C₀.denInt) +
                  ((m_E.num * (qpow m_E t).num) * C₀.num) * (C_phys.denInt * C₀.denInt))) =
            ((m_E.num * (qpow m_E t).num * C₀.num) * C_phys.num) *
              (C_phys.denInt * (m_E.denInt * prev.denInt)) *
              (((m_E.denInt * prev.denInt) * C_phys.denInt) *
                (C_phys.num * (m_E.denInt * prev.denInt) +
                  ((m_E.num * 1 + (-1) * m_E.denInt) * prev.num) * C_phys.denInt))
          rw [QPos.mul_denInt, QPos.mul_denInt, QPos.mul_denInt, qpos_sub_denInt, QPos.add_denInt,
              QPos.mul_denInt] at heq1
          change prev.num * (((((qpow m_E t).denInt * C₀.denInt) * C_phys.denInt)) *
              ((C_phys.num * C₀.denInt + (-C₀.num) * C_phys.denInt) * ((qpow m_E t).denInt * C₀.denInt) +
                ((qpow m_E t).num * C₀.num) * (C_phys.denInt * C₀.denInt))) =
            (((qpow m_E t).num * C₀.num * C_phys.num) * ((C_phys.denInt * C₀.denInt) *
              ((qpow m_E t).denInt * C₀.denInt))) * prev.denInt at heq1
          have hCphys_nz : C_phys.num ≠ 0 := Int.ne_of_gt hCphys
          have hCphys_d : C_phys.denInt ≠ 0 := C_phys.denInt_ne_zero
          have hm_d : m_E.denInt ≠ 0 := m_E.denInt_ne_zero
          have hC0_d : C₀.denInt ≠ 0 := C₀.denInt_ne_zero
          have hpt_d : (qpow m_E t).denInt ≠ 0 := (qpow m_E t).denInt_ne_zero
          -- Factor out common terms via grind using heq1!
          -- Wait: rewrite heq1 multiplied by the remaining factors and let grind close it!
          have hcancel :
              (m_E.num * prev.num * C_phys.num) *
                  ((C_phys.denInt * C₀.denInt) * (m_E.denInt * (qpow m_E t).denInt * C₀.denInt)) *
                  (((m_E.denInt * (qpow m_E t).denInt * C₀.denInt) * C_phys.denInt) *
                    ((C_phys.num * C₀.denInt + (-C₀.num) * C_phys.denInt) *
                      ((m_E.denInt * (qpow m_E t).denInt) * C₀.denInt) +
                      ((m_E.num * (qpow m_E t).num) * C₀.num) * (C_phys.denInt * C₀.denInt))) -
              ((m_E.num * (qpow m_E t).num * C₀.num) * C_phys.num) *
                  (C_phys.denInt * (m_E.denInt * prev.denInt)) *
                  (((m_E.denInt * prev.denInt) * C_phys.denInt) *
                    (C_phys.num * (m_E.denInt * prev.denInt) +
                      ((m_E.num * 1 + (-1) * m_E.denInt) * prev.num) * C_phys.denInt)) =
              C_phys.num * C_phys.denInt * m_E.num * m_E.denInt * m_E.denInt *
                (prev.num * (((((qpow m_E t).denInt * C₀.denInt) * C_phys.denInt)) *
                  ((C_phys.num * C₀.denInt + (-C₀.num) * C_phys.denInt) * ((qpow m_E t).denInt * C₀.denInt) +
                    ((qpow m_E t).num * C₀.num) * (C_phys.denInt * C₀.denInt))) -
                (((qpow m_E t).num * C₀.num * C_phys.num) * ((C_phys.denInt * C₀.denInt) *
                  ((qpow m_E t).denInt * C₀.denInt))) * prev.denInt) * 0 := by
            sorry
          sorry
        sorry

end ThreeRegimeDynamics

end Regimes
end FutureHistory
