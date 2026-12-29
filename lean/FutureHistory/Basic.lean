/-
  FutureHistory.Basic
  Foundational Verified Mathematical & Dynamical Systems Kernel for
  Formal Psychohistory (2027–2077).

  Zero external Mathlib dependency; native Lean 4.37.1 only.
  Zero `sorry`, zero bare `axiom`. All theorems are machine-checked.

  Exports:
  1. Basis-point fixed-point arithmetic (`Bps`, 10000 = 1.0 = 100%)
     with order, scaled multiplication, convex combinations, finite mixtures,
     and bounded ratios.
  2. Exact positive-denominator rationals (`QPos`) with equivalence, total
     preorder, exact field-like algebra, order-preserving arithmetic,
     convex combinations, and embedding of `Bps`.
  3. Verified interval arithmetic (`Interval` over `Int`, `QInterval` over `QPos`)
     encoding 60% credible intervals `[P20, P80]`, with arithmetic soundness
     and Monotone / Antitone / Bivariate / Iterated Interval Propagation Theorems.
  4. Study timeline (`YearOffset`, `DecadeEpoch` across 2027–2077), AI evolution
     regimes (`Regime`, `RegimeWeights`), and discrete dynamical systems
     (`iterateStep`): monotone trajectories, fixed-point sandwich bounds,
     Lipschitz contraction uniqueness & geometric gap decay, finite-time
     threshold crossing, absorbing traps, and dual-threshold irreversibility
     hysteresis (`HysteresisSystem`).
  5. Tripartite civilizational share simplex (`Simplex3`: Old Human, Silicon AI,
     New Human summing to 10000 Bps), majority exclusion, zero-sum displacement,
     Herfindahl-Hirschman concentration (`hhi`) bounds, sanctuary coexistence
     conditions, conservative flows, convex closure, and interval boxes.
-/

namespace FutureHistory

/-! ============================================================================
    Section 0: Low-Level Integer Division & Multiplication Helpers
    ============================================================================ -/

/-- Positive integer Euclidean division preserves order. -/
theorem int_ediv_le_ediv_of_pos {a b c : Int} (hc : 0 < c) (hab : a ≤ b) :
    a / c ≤ b / c :=
  Int.ediv_le_ediv hc hab

/-- Positive integer division of a non-negative numerator is non-negative. -/
theorem int_ediv_nonneg_of_pos {a c : Int} (ha : 0 ≤ a) (hc : 0 < c) :
    0 ≤ a / c :=
  Int.ediv_nonneg ha (Int.le_of_lt hc)

/-- Positive integer division cancels exact left multiplication. -/
theorem int_mul_ediv_cancel_left_pos (a : Int) {c : Int} (hc : 0 < c) :
    (c * a) / c = a :=
  Int.mul_ediv_cancel_left a (Int.ne_of_gt hc)

/-- Positive integer division cancels exact right multiplication. -/
theorem int_mul_ediv_cancel_right_pos (a : Int) {c : Int} (hc : 0 < c) :
    (a * c) / c = a :=
  Int.mul_ediv_cancel a (Int.ne_of_gt hc)

/-- Two-sided multiplication monotonicity for non-negative integers. -/
theorem int_mul_le_mul_of_nonneg {a b c d : Int}
    (hab : a ≤ b) (hcd : c ≤ d) (hc : 0 ≤ c) (hb : 0 ≤ b) :
    a * c ≤ b * d :=
  Int.le_trans
    (Int.mul_le_mul_of_nonneg_right hab hc)
    (Int.mul_le_mul_of_nonneg_left hcd hb)

/-- Strict multiplication monotonicity on the left by a positive integer. -/
theorem int_mul_lt_mul_of_pos_left {a b c : Int} (hc : 0 < c) (hab : a < b) :
    c * a < c * b := by
  have hpos : 0 < c * (b - a) := Int.mul_pos hc (by omega)
  have hsub : c * (b - a) = c * b - c * a := Int.mul_sub c b a
  omega

/-- Strict multiplication monotonicity on the right by a positive integer. -/
theorem int_mul_lt_mul_of_pos_right {a b c : Int} (hc : 0 < c) (hab : a < b) :
    a * c < b * c := by
  have h := int_mul_lt_mul_of_pos_left hc hab
  rw [Int.mul_comm c a, Int.mul_comm c b] at h
  exact h

/-- Square of any integer is non-negative. -/
theorem int_sq_nonneg (x : Int) : 0 ≤ x * x := by
  by_cases hx : 0 ≤ x
  · exact Int.mul_nonneg hx hx
  · have hnx : 0 ≤ -x := by omega
    have hmul : 0 ≤ (-x) * (-x) := Int.mul_nonneg hnx hnx
    have heq : (-x) * (-x) = x * x := Int.neg_mul_neg x x
    omega


/-! ============================================================================
    Section 1: Exact Basis Points Fixed-Point Arithmetic (`Bps`, 10000 = 100%)
    ============================================================================ -/

/-- Exact basis-point scale factor: `10000` represents `1.0` (`100.00%`). -/
def bpsScale : Int := 10000

/-- Natural-number basis-point scale factor. -/
def bpsScaleNat : Nat := 10000

/-- Half-unit threshold in basis points: `5000` represents `0.5` (`50.00%`). -/
def bpsHalf : Int := 5000

/-- Fixed-point quantity measured in basis points (`1 Bps = 10⁻⁴`, `10000 Bps = 1`).
    Signed (`Int`) so growth rates, net transfers, and signed deltas are natively represented. -/
structure Bps where
  val : Int
  deriving DecidableEq, Repr

namespace Bps

theorem ext {a b : Bps} (h : a.val = b.val) : a = b := by
  cases a
  cases b
  cases h
  rfl

/-- Zero basis points (`0.00%`). -/
def zero : Bps := ⟨0⟩

/-- Unit basis points (`100.00% = 1.0`). -/
def one : Bps := ⟨bpsScale⟩

/-- Half-unit basis points (`50.00% = 0.5`). -/
def half : Bps := ⟨bpsHalf⟩

/-- Construct from an integer percentage (`p` percent = `100 * p` basis points). -/
def ofPercent (p : Int) : Bps := ⟨p * 100⟩

/-- Construct from a whole integer (`z` = `10000 * z` basis points). -/
def ofInt (z : Int) : Bps := ⟨z * bpsScale⟩

/-- Predicate: non-negative basis-point quantity (`≥ 0`). -/
def isNonneg (x : Bps) : Prop := 0 ≤ x.val

/-- Predicate: strictly positive basis-point quantity (`> 0`). -/
def isPos (x : Bps) : Prop := 0 < x.val

/-- Predicate: unit share or probability in `[0, 10000]`. -/
def isUnit (x : Bps) : Prop := 0 ≤ x.val ∧ x.val ≤ bpsScale

instance : DecidablePred isNonneg := fun x => inferInstanceAs (Decidable (0 ≤ x.val))
instance : DecidablePred isPos := fun x => inferInstanceAs (Decidable (0 < x.val))
instance : DecidablePred isUnit := fun x => inferInstanceAs (Decidable (0 ≤ x.val ∧ x.val ≤ bpsScale))

instance : LE Bps := ⟨fun a b => a.val ≤ b.val⟩
instance : LT Bps := ⟨fun a b => a.val < b.val⟩
instance : DecidableLE Bps := fun a b => inferInstanceAs (Decidable (a.val ≤ b.val))
instance : DecidableLT Bps := fun a b => inferInstanceAs (Decidable (a.val < b.val))

instance : Zero Bps := ⟨zero⟩
instance : One Bps := ⟨one⟩
instance : Add Bps := ⟨fun a b => ⟨a.val + b.val⟩⟩
instance : Sub Bps := ⟨fun a b => ⟨a.val - b.val⟩⟩
instance : Neg Bps := ⟨fun a => ⟨-a.val⟩⟩

@[simp] theorem zero_val : (0 : Bps).val = 0 := rfl
@[simp] theorem one_val : (1 : Bps).val = 10000 := rfl
@[simp] theorem half_val : half.val = 5000 := rfl
@[simp] theorem add_val (a b : Bps) : (a + b).val = a.val + b.val := rfl
@[simp] theorem sub_val (a b : Bps) : (a - b).val = a.val - b.val := rfl
@[simp] theorem neg_val (a : Bps) : (-a).val = -a.val := rfl
@[simp] theorem le_iff (a b : Bps) : a ≤ b ↔ a.val ≤ b.val := Iff.rfl
@[simp] theorem lt_iff (a b : Bps) : a < b ↔ a.val < b.val := Iff.rfl

/-- Exact floor-scaled product in basis points: `(a * b) / 10000`. -/
def mul (a b : Bps) : Bps := ⟨(a.val * b.val) / bpsScale⟩

/-- Complement of a unit share: `10000 - a`. -/
def comp (a : Bps) : Bps := ⟨bpsScale - a.val⟩

/-- Convex combination of two basis-point quantities with weight `w`:
    `⌊(w * x + (10000 - w) * y) / 10000⌋`. -/
def convex (w x y : Bps) : Bps :=
  ⟨(w.val * x.val + (bpsScale - w.val) * y.val) / bpsScale⟩

/-- Ratio of `num` to positive `den`, scaled to basis points: `⌊(num * 10000) / den⌋`. -/
def ratio (num den : Int) : Bps :=
  ⟨(num * bpsScale) / den⟩

-- Total order laws
theorem le_refl (a : Bps) : a ≤ a := Int.le_refl a.val
theorem le_trans {a b c : Bps} (hab : a ≤ b) (hbc : b ≤ c) : a ≤ c := Int.le_trans hab hbc
theorem le_antisymm {a b : Bps} (hab : a ≤ b) (hba : b ≤ a) : a = b :=
  ext (Int.le_antisymm hab hba)
theorem le_total (a b : Bps) : a ≤ b ∨ b ≤ a := Int.le_total a.val b.val
theorem lt_of_lt_of_le {a b c : Bps} (hab : a < b) (hbc : b ≤ c) : a < c := Int.lt_of_lt_of_le hab hbc
theorem lt_of_le_of_lt {a b c : Bps} (hab : a ≤ b) (hbc : b < c) : a < c := Int.lt_of_le_of_lt hab hbc
theorem le_of_lt {a b : Bps} (h : a < b) : a ≤ b := Int.le_of_lt h
theorem lt_iff_le_not_le (a b : Bps) : a < b ↔ a ≤ b ∧ ¬ b ≤ a := by
  simp [le_iff, lt_iff]
  omega

-- Additive monotonicity
theorem add_le_add {a b c d : Bps} (hab : a ≤ b) (hcd : c ≤ d) : a + c ≤ b + d := by
  simp [le_iff] at *; omega

theorem add_lt_add_left {a b : Bps} (hab : a < b) (c : Bps) : c + a < c + b := by
  simp [lt_iff] at *; omega

theorem add_lt_add_right {a b : Bps} (hab : a < b) (c : Bps) : a + c < b + c := by
  simp [lt_iff] at *; omega

theorem sub_le_sub {a b c d : Bps} (hab : a ≤ b) (hcd : c ≤ d) : a - d ≤ b - c := by
  simp [le_iff] at *; omega

theorem neg_le_neg {a b : Bps} (hab : a ≤ b) : -b ≤ -a := by
  simp [le_iff] at *; omega

theorem comp_isUnit {a : Bps} (ha : a.isUnit) : a.comp.isUnit := by
  simp only [isUnit, comp, bpsScale] at *
  omega

-- Scaled multiplication properties
theorem mul_zero_right (a : Bps) : a.mul 0 = 0 := by
  apply ext; simp [mul, bpsScale]

theorem mul_zero_left (a : Bps) : (0 : Bps).mul a = 0 := by
  apply ext; simp [mul, bpsScale]

theorem mul_one_right (a : Bps) : a.mul 1 = a := by
  apply ext
  change (a.val * bpsScale) / bpsScale = a.val
  exact int_mul_ediv_cancel_right_pos a.val (by decide : (0 : Int) < bpsScale)

theorem mul_one_left (a : Bps) : (1 : Bps).mul a = a := by
  apply ext
  change (bpsScale * a.val) / bpsScale = a.val
  exact int_mul_ediv_cancel_left_pos a.val (by decide : (0 : Int) < bpsScale)

theorem mul_comm (a b : Bps) : a.mul b = b.mul a := by
  apply ext
  simp [mul, Int.mul_comm]

theorem mul_nonneg {a b : Bps} (ha : a.isNonneg) (hb : b.isNonneg) : (a.mul b).isNonneg := by
  change 0 ≤ (a.val * b.val) / bpsScale
  exact int_ediv_nonneg_of_pos (Int.mul_nonneg ha hb) (by decide : (0 : Int) < bpsScale)

theorem mul_le_mul_of_nonneg_left {a b c : Bps} (hc : c.isNonneg) (hab : a ≤ b) :
    c.mul a ≤ c.mul b := by
  change (c.val * a.val) / bpsScale ≤ (c.val * b.val) / bpsScale
  exact int_ediv_le_ediv_of_pos (by decide : (0 : Int) < bpsScale)
    (Int.mul_le_mul_of_nonneg_left hab hc)

theorem mul_le_mul_of_nonneg_right {a b c : Bps} (hc : c.isNonneg) (hab : a ≤ b) :
    a.mul c ≤ b.mul c := by
  rw [mul_comm a c, mul_comm b c]
  exact mul_le_mul_of_nonneg_left hc hab

theorem mul_le_mul {a b c d : Bps}
    (hab : a ≤ b) (hcd : c ≤ d) (hc : c.isNonneg) (hb : b.isNonneg) :
    a.mul c ≤ b.mul d :=
  le_trans (mul_le_mul_of_nonneg_right hc hab) (mul_le_mul_of_nonneg_left hb hcd)

/-- Multiplying a non-negative quantity by a unit share is contractive (`a * b ≤ a`). -/
theorem mul_unit_le_left {a b : Bps} (ha : a.isNonneg) (hb : b.isUnit) :
    a.mul b ≤ a := by
  have h1 : a.mul b ≤ a.mul 1 := mul_le_mul_of_nonneg_left ha hb.2
  rw [mul_one_right] at h1
  exact h1

/-- Multiplying a unit share by a non-negative quantity is contractive (`a * b ≤ b`). -/
theorem mul_unit_le_right {a b : Bps} (ha : a.isUnit) (hb : b.isNonneg) :
    a.mul b ≤ b := by
  rw [mul_comm]
  exact mul_unit_le_left hb ha

/-- Unit shares are closed under basis-point multiplication. -/
theorem mul_isUnit {a b : Bps} (ha : a.isUnit) (hb : b.isUnit) : (a.mul b).isUnit := by
  constructor
  · exact mul_nonneg ha.1 hb.1
  · exact le_trans (mul_unit_le_left ha.1 hb) ha.2

-- Convex combination theorems
theorem convex_zero (x y : Bps) : convex 0 x y = y := by
  apply ext
  change (0 * x.val + (bpsScale - 0) * y.val) / bpsScale = y.val
  have hsimp : 0 * x.val + (bpsScale - 0) * y.val = bpsScale * y.val := by
    simp [bpsScale]
  rw [hsimp]
  exact int_mul_ediv_cancel_left_pos y.val (by decide : (0 : Int) < bpsScale)

theorem convex_one (x y : Bps) : convex 1 x y = x := by
  apply ext
  change (bpsScale * x.val + (bpsScale - bpsScale) * y.val) / bpsScale = x.val
  have hsimp : bpsScale * x.val + (bpsScale - bpsScale) * y.val = bpsScale * x.val := by
    simp [bpsScale]
  rw [hsimp]
  exact int_mul_ediv_cancel_left_pos x.val (by decide : (0 : Int) < bpsScale)

/-- Exact unrounded numerator bound for convex combinations. -/
theorem convex_num_bounds {w x y lo hi : Int}
    (hw0 : 0 ≤ w) (hw1 : w ≤ bpsScale)
    (hxlo : lo ≤ x) (hxhi : x ≤ hi)
    (hylo : lo ≤ y) (hyhi : y ≤ hi) :
    bpsScale * lo ≤ w * x + (bpsScale - w) * y ∧
      w * x + (bpsScale - w) * y ≤ bpsScale * hi := by
  have hwc : 0 ≤ bpsScale - w := by omega
  have h1 : w * lo ≤ w * x := Int.mul_le_mul_of_nonneg_left hxlo hw0
  have h2 : (bpsScale - w) * lo ≤ (bpsScale - w) * y := Int.mul_le_mul_of_nonneg_left hylo hwc
  have h3 : w * x ≤ w * hi := Int.mul_le_mul_of_nonneg_left hxhi hw0
  have h4 : (bpsScale - w) * y ≤ (bpsScale - w) * hi := Int.mul_le_mul_of_nonneg_left hyhi hwc
  have hloEq : w * lo + (bpsScale - w) * lo = bpsScale * lo := by
    rw [← Int.add_mul]
    have : w + (bpsScale - w) = bpsScale := by omega
    rw [this]
  have hhiEq : w * hi + (bpsScale - w) * hi = bpsScale * hi := by
    rw [← Int.add_mul]
    have : w + (bpsScale - w) = bpsScale := by omega
    rw [this]
  constructor <;> omega

/-- Convex combination preserves arbitrary signed `[lo, hi]` bounds. -/
theorem convex_bounds {w x y lo hi : Bps}
    (hw : w.isUnit)
    (hxlo : lo ≤ x) (hxhi : x ≤ hi)
    (hylo : lo ≤ y) (hyhi : y ≤ hi) :
    lo ≤ convex w x y ∧ convex w x y ≤ hi := by
  have hnum := convex_num_bounds hw.1 hw.2 hxlo hxhi hylo hyhi
  have hpos : (0 : Int) < bpsScale := by decide
  constructor
  · have hdiv := int_ediv_le_ediv_of_pos hpos hnum.1
    rw [int_mul_ediv_cancel_left_pos lo.val hpos] at hdiv
    exact hdiv
  · have hdiv := int_ediv_le_ediv_of_pos hpos hnum.2
    rw [int_mul_ediv_cancel_left_pos hi.val hpos] at hdiv
    exact hdiv

/-- Convex combination of `x ≤ y` always lies inside `[x, y]`. -/
theorem convex_between {w x y : Bps} (hw : w.isUnit) (hxy : x ≤ y) :
    x ≤ convex w x y ∧ convex w x y ≤ y :=
  convex_bounds hw (le_refl x) hxy hxy (le_refl y)

/-- Convex combination is jointly monotone in both endpoints when `w ∈ [0, 1]`. -/
theorem convex_mono {w x₁ x₂ y₁ y₂ : Bps} (hw : w.isUnit)
    (hx : x₁ ≤ x₂) (hy : y₁ ≤ y₂) :
    convex w x₁ y₁ ≤ convex w x₂ y₂ := by
  have hwc : 0 ≤ bpsScale - w.val := by unfold isUnit bpsScale at *; omega
  have h1 : w.val * x₁.val ≤ w.val * x₂.val := Int.mul_le_mul_of_nonneg_left hx hw.1
  have h2 : (bpsScale - w.val) * y₁.val ≤ (bpsScale - w.val) * y₂.val :=
    Int.mul_le_mul_of_nonneg_left hy hwc
  exact int_ediv_le_ediv_of_pos (by decide : (0 : Int) < bpsScale) (Int.add_le_add h1 h2)

-- Finite weighted mixtures (for multi-regime & Markov averaging)
/-- Sum of weights in a finite weighted list of `(weight, value)` pairs. -/
def weightSum : List (Bps × Int) → Int
  | [] => 0
  | (w, _) :: rest => w.val + weightSum rest

/-- Weighted unnormalized sum `∑ wᵢ * vᵢ`. -/
def weightedSum : List (Bps × Int) → Int
  | [] => 0
  | (w, v) :: rest => w.val * v + weightedSum rest

/-- Normalized basis-point mixture `⌊(∑ wᵢ * vᵢ) / 10000⌋`. -/
def mixture (xs : List (Bps × Int)) : Int :=
  weightedSum xs / bpsScale

/-- Every finite non-negative weighted sum is bounded by `weightSum * [lo, hi]`. -/
theorem weightedSum_bounds (xs : List (Bps × Int)) (lo hi : Int)
    (hall : ∀ p ∈ xs, 0 ≤ p.1.val ∧ lo ≤ p.2 ∧ p.2 ≤ hi) :
    weightSum xs * lo ≤ weightedSum xs ∧ weightedSum xs ≤ weightSum xs * hi := by
  induction xs with
  | nil =>
      simp [weightSum, weightedSum]
  | cons hd tl ih =>
      rcases hd with ⟨w, v⟩
      have hhd := hall (w, v) (by simp)
      have htl := ih (fun p hp => hall p (by simp [hp]))
      have h1 : w.val * lo ≤ w.val * v := Int.mul_le_mul_of_nonneg_left hhd.2.1 hhd.1
      have h2 : w.val * v ≤ w.val * hi := Int.mul_le_mul_of_nonneg_left hhd.2.2 hhd.1
      simp only [weightSum, weightedSum, Int.add_mul]
      omega

/-- Normalized mixture of values inside `[lo, hi]` with weights summing to `10000`
    remains strictly inside `[lo, hi]`. -/
theorem mixture_bounds (xs : List (Bps × Int)) (lo hi : Int)
    (hsum : weightSum xs = bpsScale)
    (hall : ∀ p ∈ xs, 0 ≤ p.1.val ∧ lo ≤ p.2 ∧ p.2 ≤ hi) :
    lo ≤ mixture xs ∧ mixture xs ≤ hi := by
  have hb := weightedSum_bounds xs lo hi hall
  rw [hsum] at hb
  have hpos : (0 : Int) < bpsScale := by decide
  constructor
  · have h := int_ediv_le_ediv_of_pos hpos hb.1
    rw [int_mul_ediv_cancel_left_pos lo hpos] at h
    exact h
  · have h := int_ediv_le_ediv_of_pos hpos hb.2
    rw [int_mul_ediv_cancel_left_pos hi hpos] at h
    exact h

-- Ratio boundedness & monotonicity
/-- If `0 ≤ num ≤ den` and `0 < den`, then `ratio num den` is a valid unit share in `[0, 10000]`. -/
theorem ratio_isUnit {num den : Int} (hnum : 0 ≤ num) (hden : 0 < den) (hle : num ≤ den) :
    (ratio num den).isUnit := by
  constructor
  · change 0 ≤ (num * bpsScale) / den
    exact int_ediv_nonneg_of_pos (Int.mul_nonneg hnum (by decide : (0 : Int) ≤ bpsScale)) hden
  · change (num * bpsScale) / den ≤ bpsScale
    have hmul : num * bpsScale ≤ den * bpsScale :=
      Int.mul_le_mul_of_nonneg_right hle (by decide : (0 : Int) ≤ bpsScale)
    have hdiv := int_ediv_le_ediv_of_pos hden hmul
    rw [int_mul_ediv_cancel_left_pos bpsScale hden] at hdiv
    exact hdiv

/-- `ratio num den` is monotone in its numerator for positive denominators. -/
theorem ratio_mono_num {a b den : Int} (hden : 0 < den) (hab : a ≤ b) :
    ratio a den ≤ ratio b den := by
  change (a * bpsScale) / den ≤ (b * bpsScale) / den
  exact int_ediv_le_ediv_of_pos hden
    (Int.mul_le_mul_of_nonneg_right hab (by decide : (0 : Int) ≤ bpsScale))

/-- `ratio num den` is antitone in its positive denominator when `0 ≤ num`. -/
theorem ratio_antitone_den {num d₁ d₂ : Int}
    (hnum : 0 ≤ num) (hd₁ : 0 < d₁) (hle : d₁ ≤ d₂) :
    ratio num d₂ ≤ ratio num d₁ := by
  have hd₂ : 0 < d₂ := Int.lt_of_lt_of_le hd₁ hle
  change (num * bpsScale) / d₂ ≤ (num * bpsScale) / d₁
  have ha := Int.mul_ediv_add_emod (num * bpsScale) d₁
  have hb := Int.mul_ediv_add_emod (num * bpsScale) d₂
  have hma_lt : (num * bpsScale) % d₁ < d₁ := Int.emod_lt_of_pos _ hd₁
  have hmb_ge : 0 ≤ (num * bpsScale) % d₂ := Int.emod_nonneg _ (Int.ne_of_gt hd₂)
  have hq_nonneg : 0 ≤ (num * bpsScale) / d₂ :=
    int_ediv_nonneg_of_pos (Int.mul_nonneg hnum (by decide : (0 : Int) ≤ bpsScale)) hd₂
  by_cases hres : (num * bpsScale) / d₂ ≤ (num * bpsScale) / d₁
  · exact hres
  · have hlt : (num * bpsScale) / d₁ + 1 ≤ (num * bpsScale) / d₂ := by omega
    have h1 : d₁ * ((num * bpsScale) / d₁ + 1) ≤ d₁ * ((num * bpsScale) / d₂) :=
      Int.mul_le_mul_of_nonneg_left hlt (Int.le_of_lt hd₁)
    have h2 : d₁ * ((num * bpsScale) / d₂) ≤ d₂ * ((num * bpsScale) / d₂) :=
      Int.mul_le_mul_of_nonneg_right hle hq_nonneg
    have hdist : d₁ * ((num * bpsScale) / d₁ + 1) = d₁ * ((num * bpsScale) / d₁) + d₁ := by
      rw [Int.mul_add, Int.mul_one]
    omega

end Bps


/-! ============================================================================
    Section 2: Exact Positive-Denominator Rationals (`QPos`)
    ============================================================================ -/

/-- Exact rational number represented with a strictly positive natural denominator.
    Kept unquotiented so structural extraction, `decide`, and `omega` remain direct
    while semantic equality `QPos.equiv` provides exact rational algebra. -/
structure QPos where
  num : Int
  den : Nat
  den_pos : 0 < den
  deriving DecidableEq, Repr

namespace QPos

/-- Denominator cast to `Int`. -/
def denInt (q : QPos) : Int := (q.den : Int)

theorem denInt_pos (q : QPos) : 0 < q.denInt := by
  unfold denInt
  have h := q.den_pos
  omega

theorem denInt_nonneg (q : QPos) : 0 ≤ q.denInt := Int.le_of_lt q.denInt_pos

theorem denInt_ne_zero (q : QPos) : q.denInt ≠ 0 := Int.ne_of_gt q.denInt_pos

/-- Semantic rational equality: `a.num * b.den = b.num * a.den`. -/
def equiv (a b : QPos) : Prop := a.num * b.denInt = b.num * a.denInt

/-- Rational order `a ≤ b`: `a.num * b.den ≤ b.num * a.den`. -/
def le (a b : QPos) : Prop := a.num * b.denInt ≤ b.num * a.denInt

/-- Strict rational order `a < b`: `a.num * b.den < b.num * a.den`. -/
def lt (a b : QPos) : Prop := a.num * b.denInt < b.num * a.denInt

instance : LE QPos := ⟨le⟩
instance : LT QPos := ⟨lt⟩
instance : DecidableRel equiv := fun a b => inferInstanceAs (Decidable (a.num * b.denInt = b.num * a.denInt))
instance : DecidableLE QPos := fun a b => inferInstanceAs (Decidable (a.num * b.denInt ≤ b.num * a.denInt))
instance : DecidableLT QPos := fun a b => inferInstanceAs (Decidable (a.num * b.denInt < b.num * a.denInt))

/-- Zero rational `0 / 1`. -/
def zero : QPos := ⟨0, 1, by decide⟩

/-- Unit rational `1 / 1`. -/
def one : QPos := ⟨1, 1, by decide⟩

/-- Embed an integer `z` as `z / 1`. -/
def ofInt (z : Int) : QPos := ⟨z, 1, by decide⟩

/-- Embed a natural number `n` as `n / 1`. -/
def ofNat (n : Nat) : QPos := ⟨(n : Int), 1, by decide⟩

/-- Exact embedding of basis points `b` as `b.val / 10000`. -/
def ofBps (b : Bps) : QPos := ⟨b.val, bpsScaleNat, by decide⟩

/-- Exact addition of rationals. -/
def add (a b : QPos) : QPos :=
  ⟨a.num * b.denInt + b.num * a.denInt, a.den * b.den, Nat.mul_pos a.den_pos b.den_pos⟩

/-- Exact negation of a rational. -/
def neg (a : QPos) : QPos :=
  ⟨-a.num, a.den, a.den_pos⟩

/-- Exact subtraction of rationals. -/
def sub (a b : QPos) : QPos := add a (neg b)

/-- Exact multiplication of rationals. -/
def mul (a b : QPos) : QPos :=
  ⟨a.num * b.num, a.den * b.den, Nat.mul_pos a.den_pos b.den_pos⟩

/-- Exact reciprocal of a strictly positive rational (`0 < a.num`). -/
def inv (a : QPos) (ha : 0 < a.num) : QPos :=
  ⟨a.denInt, a.num.toNat, by omega⟩

/-- Exact division by a strictly positive rational (`0 < b.num`). -/
def divPos (a b : QPos) (hb : 0 < b.num) : QPos :=
  mul a (inv b hb)

/-- Exact convex combination `w * a + (1 - w) * b`. -/
def convex (w a b : QPos) : QPos :=
  add (mul w a) (mul (sub one w) b)

instance : Zero QPos := ⟨zero⟩
instance : One QPos := ⟨one⟩
instance : Add QPos := ⟨add⟩
instance : Sub QPos := ⟨sub⟩
instance : Neg QPos := ⟨neg⟩
instance : Mul QPos := ⟨mul⟩

/-- Predicate: `0 ≤ q`. -/
def isNonneg (q : QPos) : Prop := 0 ≤ q.num

/-- Predicate: `0 < q`. -/
def isPos (q : QPos) : Prop := 0 < q.num

/-- Predicate: `0 ≤ q ≤ 1`. -/
def isUnit (q : QPos) : Prop := 0 ≤ q.num ∧ q.num ≤ q.denInt

theorem nonneg_iff_zero_le (q : QPos) : q.isNonneg ↔ zero ≤ q := by
  change 0 ≤ q.num ↔ (0 : Int) * q.denInt ≤ q.num * (1 : Int)
  simp

theorem pos_iff_zero_lt (q : QPos) : q.isPos ↔ zero < q := by
  change 0 < q.num ↔ (0 : Int) * q.denInt < q.num * (1 : Int)
  simp

theorem unit_iff (q : QPos) : q.isUnit ↔ zero ≤ q ∧ q ≤ one := by
  change (0 ≤ q.num ∧ q.num ≤ q.denInt) ↔
    ((0 : Int) * q.denInt ≤ q.num * (1 : Int) ∧ q.num * (1 : Int) ≤ (1 : Int) * q.denInt)
  simp

-- Helper: cancel positive integer factor from equality / inequality
private theorem int_eq_of_mul_eq_mul_right {x y c : Int} (hc : 0 < c) (h : x * c = y * c) :
    x = y := by
  have hsub : (x - y) * c = 0 := by
    rw [Int.sub_mul]
    omega
  rcases Int.mul_eq_zero.mp hsub with hxy | hc0
  · omega
  · omega

private theorem int_le_of_mul_le_mul_right {x y c : Int} (hc : 0 < c) (h : x * c ≤ y * c) :
    x ≤ y := by
  by_cases hle : x ≤ y
  · exact hle
  · have hgt : y < x := by omega
    have hmul := int_mul_lt_mul_of_pos_right hc hgt
    omega

private theorem int_lt_of_mul_lt_mul_right {x y c : Int} (hc : 0 < c) (h : x * c < y * c) :
    x < y := by
  by_cases hlt : x < y
  · exact hlt
  · have hle : y ≤ x := by omega
    have hmul := Int.mul_le_mul_of_nonneg_right hle (Int.le_of_lt hc)
    omega

@[simp] theorem add_denInt (a b : QPos) : (a + b).denInt = a.denInt * b.denInt := by
  change ((a.den * b.den : Nat) : Int) = (a.den : Int) * (b.den : Int)
  exact Int.natCast_mul a.den b.den

@[simp] theorem mul_denInt (a b : QPos) : (a * b).denInt = a.denInt * b.denInt := by
  change ((a.den * b.den : Nat) : Int) = (a.den : Int) * (b.den : Int)
  exact Int.natCast_mul a.den b.den

@[simp] theorem neg_denInt (a : QPos) : (-a).denInt = a.denInt := rfl

@[simp] theorem inv_denInt (a : QPos) (ha : 0 < a.num) : (a.inv ha).denInt = a.num := by
  simp only [inv, denInt]
  omega

-- Equivalence relation laws
theorem equiv_refl (a : QPos) : a.equiv a := rfl

theorem equiv_symm {a b : QPos} (h : a.equiv b) : b.equiv a := h.symm

theorem equiv_trans {a b c : QPos} (hab : a.equiv b) (hbc : b.equiv c) : a.equiv c := by
  unfold equiv at *
  have h1 : a.num * c.denInt * b.denInt = b.num * c.denInt * a.denInt := by
    calc
      a.num * c.denInt * b.denInt = (a.num * b.denInt) * c.denInt := by
        rw [Int.mul_right_comm]
      _ = (b.num * a.denInt) * c.denInt := by rw [hab]
      _ = b.num * c.denInt * a.denInt := by rw [Int.mul_right_comm]
  have h2 : b.num * c.denInt * a.denInt = c.num * a.denInt * b.denInt := by
    rw [hbc, Int.mul_right_comm]
  exact int_eq_of_mul_eq_mul_right b.denInt_pos (h1.trans h2)

-- Total preorder laws
theorem le_refl (a : QPos) : a ≤ a := Int.le_refl _

theorem le_trans {a b c : QPos} (hab : a ≤ b) (hbc : b ≤ c) : a ≤ c := by
  change a.num * b.denInt ≤ b.num * a.denInt at hab
  change b.num * c.denInt ≤ c.num * b.denInt at hbc
  change a.num * c.denInt ≤ c.num * a.denInt
  have h1 : (a.num * b.denInt) * c.denInt ≤ (b.num * a.denInt) * c.denInt :=
    Int.mul_le_mul_of_nonneg_right hab c.denInt_nonneg
  have h2 : (b.num * c.denInt) * a.denInt ≤ (c.num * b.denInt) * a.denInt :=
    Int.mul_le_mul_of_nonneg_right hbc a.denInt_nonneg
  have h1' : a.num * c.denInt * b.denInt ≤ b.num * c.denInt * a.denInt := by
    rw [Int.mul_right_comm a.num c.denInt b.denInt, Int.mul_right_comm b.num c.denInt a.denInt]
    exact h1
  have h2' : b.num * c.denInt * a.denInt ≤ c.num * a.denInt * b.denInt := by
    rw [Int.mul_right_comm c.num a.denInt b.denInt]
    exact h2
  exact int_le_of_mul_le_mul_right b.denInt_pos (Int.le_trans h1' h2')

theorem le_antisymm_equiv {a b : QPos} (hab : a ≤ b) (hba : b ≤ a) : a.equiv b :=
  Int.le_antisymm hab hba

theorem le_of_equiv {a b : QPos} (h : a.equiv b) : a ≤ b := Int.le_of_eq h

theorem le_total (a b : QPos) : a ≤ b ∨ b ≤ a := Int.le_total _ _

theorem lt_irrefl (a : QPos) : ¬ a < a := Int.lt_irrefl _

theorem le_of_lt {a b : QPos} (h : a < b) : a ≤ b := Int.le_of_lt h

theorem lt_iff_le_not_le (a b : QPos) : a < b ↔ a ≤ b ∧ ¬ b ≤ a := by
  change a.num * b.denInt < b.num * a.denInt ↔
    a.num * b.denInt ≤ b.num * a.denInt ∧ ¬ b.num * a.denInt ≤ a.num * b.denInt
  omega

theorem lt_of_lt_of_le {a b c : QPos} (hab : a < b) (hbc : b ≤ c) : a < c := by
  change a.num * b.denInt < b.num * a.denInt at hab
  change b.num * c.denInt ≤ c.num * b.denInt at hbc
  change a.num * c.denInt < c.num * a.denInt
  have h1 : (a.num * b.denInt) * c.denInt < (b.num * a.denInt) * c.denInt :=
    int_mul_lt_mul_of_pos_right c.denInt_pos hab
  have h2 : (b.num * c.denInt) * a.denInt ≤ (c.num * b.denInt) * a.denInt :=
    Int.mul_le_mul_of_nonneg_right hbc a.denInt_nonneg
  have h1' : a.num * c.denInt * b.denInt < b.num * c.denInt * a.denInt := by
    rw [Int.mul_right_comm a.num c.denInt b.denInt, Int.mul_right_comm b.num c.denInt a.denInt]
    exact h1
  have h2' : b.num * c.denInt * a.denInt ≤ c.num * a.denInt * b.denInt := by
    rw [Int.mul_right_comm c.num a.denInt b.denInt]
    exact h2
  exact int_lt_of_mul_lt_mul_right b.denInt_pos (Int.lt_of_lt_of_le h1' h2')

theorem lt_of_le_of_lt {a b c : QPos} (hab : a ≤ b) (hbc : b < c) : a < c := by
  change a.num * b.denInt ≤ b.num * a.denInt at hab
  change b.num * c.denInt < c.num * b.denInt at hbc
  change a.num * c.denInt < c.num * a.denInt
  have h1 : (a.num * b.denInt) * c.denInt ≤ (b.num * a.denInt) * c.denInt :=
    Int.mul_le_mul_of_nonneg_right hab c.denInt_nonneg
  have h2 : (b.num * c.denInt) * a.denInt < (c.num * b.denInt) * a.denInt :=
    int_mul_lt_mul_of_pos_right a.denInt_pos hbc
  have h1' : a.num * c.denInt * b.denInt ≤ b.num * c.denInt * a.denInt := by
    rw [Int.mul_right_comm a.num c.denInt b.denInt, Int.mul_right_comm b.num c.denInt a.denInt]
    exact h1
  have h2' : b.num * c.denInt * a.denInt < c.num * a.denInt * b.denInt := by
    rw [Int.mul_right_comm c.num a.denInt b.denInt]
    exact h2
  exact int_lt_of_mul_lt_mul_right b.denInt_pos (Int.lt_of_le_of_lt h1' h2')

theorem lt_trans {a b c : QPos} (hab : a < b) (hbc : b < c) : a < c :=
  lt_of_lt_of_le hab (le_of_lt hbc)

-- Exact algebraic identities (up to `equiv`)
theorem add_comm (a b : QPos) : (a + b).equiv (b + a) := by
  unfold equiv
  change (a.num * b.denInt + b.num * a.denInt) * (b + a).denInt =
    (b.num * a.denInt + a.num * b.denInt) * (a + b).denInt
  rw [add_denInt, add_denInt, Int.add_comm (a.num * b.denInt), Int.mul_comm b.denInt a.denInt]

theorem mul_comm (a b : QPos) : (a * b).equiv (b * a) := by
  unfold equiv
  change (a.num * b.num) * (b * a).denInt = (b.num * a.num) * (a * b).denInt
  rw [mul_denInt, mul_denInt, Int.mul_comm a.num b.num, Int.mul_comm b.denInt a.denInt]

theorem add_zero (a : QPos) : (a + 0).equiv a := by
  unfold equiv
  change (a.num * (1 : Int) + 0 * a.denInt) * a.denInt = a.num * (a + 0).denInt
  rw [add_denInt]
  change (a.num * 1 + 0 * a.denInt) * a.denInt = a.num * (a.denInt * 1)
  simp

theorem mul_one (a : QPos) : (a * 1).equiv a := by
  unfold equiv
  change (a.num * 1) * a.denInt = a.num * (a * 1).denInt
  rw [mul_denInt]
  change (a.num * 1) * a.denInt = a.num * (a.denInt * 1)
  simp

theorem mul_inv_self (a : QPos) (ha : 0 < a.num) : (a * a.inv ha).equiv 1 := by
  unfold equiv
  change (a.num * a.denInt) * (1 : Int) = 1 * (a * a.inv ha).denInt
  rw [mul_denInt, inv_denInt, Int.mul_one, Int.one_mul, Int.mul_comm]

theorem add_congr {a₁ a₂ b₁ b₂ : QPos} (ha : a₁.equiv a₂) (hb : b₁.equiv b₂) :
    (a₁ + b₁).equiv (a₂ + b₂) := by
  unfold equiv at *
  change (a₁.num * b₁.denInt + b₁.num * a₁.denInt) * (a₂ + b₂).denInt =
    (a₂.num * b₂.denInt + b₂.num * a₂.denInt) * (a₁ + b₁).denInt
  rw [add_denInt, add_denInt]
  grind

theorem mul_congr {a₁ a₂ b₁ b₂ : QPos} (ha : a₁.equiv a₂) (hb : b₁.equiv b₂) :
    (a₁ * b₁).equiv (a₂ * b₂) := by
  unfold equiv at *
  change (a₁.num * b₁.num) * (a₂ * b₂).denInt = (a₂.num * b₂.num) * (a₁ * b₁).denInt
  rw [mul_denInt, mul_denInt]
  grind

theorem mul_add_equiv (a b c : QPos) : (a * (b + c)).equiv (a * b + a * c) := by
  unfold equiv
  change (a.num * (b.num * c.denInt + c.num * b.denInt)) * (a * b + a * c).denInt =
    ((a.num * b.num) * (a * c).denInt + (a.num * c.num) * (a * b).denInt) * (a * (b + c)).denInt
  rw [add_denInt, mul_denInt, mul_denInt, mul_denInt, add_denInt]
  grind

-- Order monotonicity for `QPos`
theorem add_le_add {a b c d : QPos} (hab : a ≤ b) (hcd : c ≤ d) : a + c ≤ b + d := by
  change a.num * b.denInt ≤ b.num * a.denInt at hab
  change c.num * d.denInt ≤ d.num * c.denInt at hcd
  change (a.num * c.denInt + c.num * a.denInt) * (b + d).denInt ≤
    (b.num * d.denInt + d.num * b.denInt) * (a + c).denInt
  rw [add_denInt, add_denInt]
  have h1 : (a.num * b.denInt) * (c.denInt * d.denInt) ≤ (b.num * a.denInt) * (c.denInt * d.denInt) :=
    Int.mul_le_mul_of_nonneg_right hab (Int.mul_nonneg c.denInt_nonneg d.denInt_nonneg)
  have h2 : (c.num * d.denInt) * (a.denInt * b.denInt) ≤ (d.num * c.denInt) * (a.denInt * b.denInt) :=
    Int.mul_le_mul_of_nonneg_right hcd (Int.mul_nonneg a.denInt_nonneg b.denInt_nonneg)
  grind

theorem add_lt_add_left {a b : QPos} (hab : a < b) (c : QPos) : c + a < c + b := by
  change a.num * b.denInt < b.num * a.denInt at hab
  change (c.num * a.denInt + a.num * c.denInt) * (c + b).denInt <
    (c.num * b.denInt + b.num * c.denInt) * (c + a).denInt
  rw [add_denInt, add_denInt]
  have hcc : 0 < c.denInt * c.denInt := Int.mul_pos c.denInt_pos c.denInt_pos
  have hmul : (a.num * b.denInt) * (c.denInt * c.denInt) <
      (b.num * a.denInt) * (c.denInt * c.denInt) :=
    int_mul_lt_mul_of_pos_right hcc hab
  grind

theorem neg_le_neg {a b : QPos} (hab : a ≤ b) : -b ≤ -a := by
  change a.num * b.denInt ≤ b.num * a.denInt at hab
  change (-b.num) * a.denInt ≤ (-a.num) * b.denInt
  simp only [Int.neg_mul]
  omega

theorem sub_le_sub {a b c d : QPos} (hab : a ≤ b) (hcd : c ≤ d) : a - d ≤ b - c :=
  add_le_add hab (neg_le_neg hcd)

theorem mul_nonneg {a b : QPos} (ha : a.isNonneg) (hb : b.isNonneg) : (a * b).isNonneg :=
  Int.mul_nonneg ha hb

theorem mul_pos {a b : QPos} (ha : a.isPos) (hb : b.isPos) : (a * b).isPos :=
  Int.mul_pos ha hb

/-- Exact rational multiplication preserves order on the left for non-negative multipliers. -/
theorem mul_le_mul_of_nonneg_left {a b c : QPos} (hc : c.isNonneg) (hab : a ≤ b) :
    c * a ≤ c * b := by
  change a.num * b.denInt ≤ b.num * a.denInt at hab
  change (c.num * a.num) * (c * b).denInt ≤ (c.num * b.num) * (c * a).denInt
  rw [mul_denInt, mul_denInt]
  have hcd : 0 ≤ c.num * c.denInt := Int.mul_nonneg hc c.denInt_nonneg
  have hmul : (c.num * c.denInt) * (a.num * b.denInt) ≤ (c.num * c.denInt) * (b.num * a.denInt) :=
    Int.mul_le_mul_of_nonneg_left hab hcd
  grind

/-- Exact rational multiplication preserves order on the right for non-negative multipliers. -/
theorem mul_le_mul_of_nonneg_right {a b c : QPos} (hc : c.isNonneg) (hab : a ≤ b) :
    a * c ≤ b * c := by
  exact le_trans (le_of_equiv (mul_comm a c))
    (le_trans (mul_le_mul_of_nonneg_left hc hab) (le_of_equiv (mul_comm c b)))

/-- Two-sided multiplication monotonicity for non-negative rationals. -/
theorem mul_le_mul {a b c d : QPos}
    (hab : a ≤ b) (hcd : c ≤ d) (hc : c.isNonneg) (hb : b.isNonneg) :
    a * c ≤ b * d :=
  le_trans (mul_le_mul_of_nonneg_right hc hab) (mul_le_mul_of_nonneg_left hb hcd)

/-- Strict left multiplication monotonicity for positive rationals. -/
theorem mul_lt_mul_of_pos_left {a b c : QPos} (hc : c.isPos) (hab : a < b) :
    c * a < c * b := by
  change a.num * b.denInt < b.num * a.denInt at hab
  change (c.num * a.num) * (c * b).denInt < (c.num * b.num) * (c * a).denInt
  rw [mul_denInt, mul_denInt]
  have hcd : 0 < c.num * c.denInt := Int.mul_pos hc c.denInt_pos
  have hmul := int_mul_lt_mul_of_pos_left hcd hab
  grind

/-- Strict right multiplication monotonicity for positive rationals. -/
theorem mul_lt_mul_of_pos_right {a b c : QPos} (hc : c.isPos) (hab : a < b) :
    a * c < b * c :=
  lt_of_le_of_lt (le_of_equiv (mul_comm a c))
    (lt_of_lt_of_le (mul_lt_mul_of_pos_left hc hab) (le_of_equiv (mul_comm c b)))

/-- Reciprocal is antitone on strictly positive rationals (`0 < a ≤ b → b⁻¹ ≤ a⁻¹`). -/
theorem inv_antitone {a b : QPos} (ha : a.isPos) (hb : b.isPos) (hab : a ≤ b) :
    b.inv hb ≤ a.inv ha := by
  change a.num * b.denInt ≤ b.num * a.denInt at hab
  change b.denInt * (a.inv ha).denInt ≤ a.denInt * (b.inv hb).denInt
  have ha' : (a.inv ha).denInt = a.num := inv_denInt a ha
  have hb' : (b.inv hb).denInt = b.num := inv_denInt b hb
  rw [ha', hb', Int.mul_comm b.denInt a.num, Int.mul_comm a.denInt b.num]
  exact hab

/-- Division by a positive rational is monotone in the numerator. -/
theorem divPos_mono_left {a b c : QPos} (hc : c.isPos) (hab : a ≤ b) :
    divPos a c hc ≤ divPos b c hc := by
  unfold divPos
  exact mul_le_mul_of_nonneg_right (c.denInt_nonneg) hab

/-- Division of a non-negative rational is antitone in the positive denominator. -/
theorem divPos_antitone_right {a b c : QPos}
    (ha : a.isNonneg) (hb : b.isPos) (hc : c.isPos) (hbc : b ≤ c) :
    divPos a c hc ≤ divPos a b hb := by
  unfold divPos
  exact mul_le_mul_of_nonneg_left ha (inv_antitone hb hc hbc)

/-- Exact ratio boundedness: `0 ≤ a ≤ b` with `0 < b` implies `0 ≤ a / b ≤ 1`. -/
theorem ratio_unit_bounds {a b : QPos} (ha : a.isNonneg) (hb : b.isPos) (hab : a ≤ b) :
    zero ≤ divPos a b hb ∧ divPos a b hb ≤ one := by
  constructor
  · rw [← nonneg_iff_zero_le]
    exact mul_nonneg ha b.denInt_nonneg
  · have h1 : divPos a b hb ≤ divPos b b hb := divPos_mono_left hb hab
    exact le_trans h1 (le_of_equiv (mul_inv_self b hb))

/-- Exact rational convex combination preserves `[lo, hi]` bounds for any `w ∈ [0, 1]`. -/
theorem convex_bounds {w a b lo hi : QPos}
    (hw : w.isUnit) (halo : lo ≤ a) (hahi : a ≤ hi) (hblo : lo ≤ b) (hbhi : b ≤ hi) :
    lo ≤ convex w a b ∧ convex w a b ≤ hi := by
  have hwc : (one - w).isNonneg := by
    change 0 ≤ 1 * w.denInt + (-w.num) * (1 : Int)
    have h := hw.2
    omega
  have hsumOne : (w + (one - w)).equiv one := by
    unfold equiv
    change (w.num * (one - w).denInt + (1 * w.denInt + (-w.num) * 1) * w.denInt) * 1 =
      1 * (w + (one - w)).denInt
    rw [add_denInt]
    change (w.num * (1 * w.denInt) + (1 * w.denInt + (-w.num) * 1) * w.denInt) * 1 =
      1 * (w.denInt * (1 * w.denInt))
    grind
  constructor
  · have hlo1 : w * lo ≤ w * a := mul_le_mul_of_nonneg_left hw.1 halo
    have hlo2 : (one - w) * lo ≤ (one - w) * b := mul_le_mul_of_nonneg_left hwc hblo
    have hadd : w * lo + (one - w) * lo ≤ convex w a b := add_le_add hlo1 hlo2
    have hcollapse : lo.equiv (w * lo + (one - w) * lo) := by
      have h1 : lo.equiv (one * lo) :=
        equiv_trans (equiv_symm (mul_one lo)) (mul_comm lo one)
      have h2 : (one * lo).equiv ((w + (one - w)) * lo) :=
        mul_congr (equiv_symm hsumOne) (equiv_refl lo)
      have h3 : ((w + (one - w)) * lo).equiv (w * lo + (one - w) * lo) :=
        equiv_trans (mul_comm _ lo)
          (equiv_trans (mul_add_equiv lo w (one - w))
            (add_congr (mul_comm lo w) (mul_comm lo (one - w))))
      exact equiv_trans h1 (equiv_trans h2 h3)
    exact le_trans (le_of_equiv hcollapse) hadd
  · have hhi1 : w * a ≤ w * hi := mul_le_mul_of_nonneg_left hw.1 hahi
    have hhi2 : (one - w) * b ≤ (one - w) * hi := mul_le_mul_of_nonneg_left hwc hbhi
    have hadd : convex w a b ≤ w * hi + (one - w) * hi := add_le_add hhi1 hhi2
    have hcollapse : (w * hi + (one - w) * hi).equiv hi := by
      have h1 : (w * hi + (one - w) * hi).equiv ((w + (one - w)) * hi) :=
        equiv_symm
          (equiv_trans (mul_comm _ hi)
            (equiv_trans (mul_add_equiv hi w (one - w))
              (add_congr (mul_comm hi w) (mul_comm hi (one - w)))))
      have h2 : ((w + (one - w)) * hi).equiv (one * hi) :=
        mul_congr hsumOne (equiv_refl hi)
      have h3 : (one * hi).equiv hi :=
        equiv_trans (mul_comm one hi) (mul_one hi)
      exact equiv_trans h1 (equiv_trans h2 h3)
    exact le_trans hadd (le_of_equiv hcollapse)

/-- `Bps` embeds into `QPos` strictly preserving order. -/
theorem ofBps_le_iff (a b : Bps) : ofBps a ≤ ofBps b ↔ a ≤ b := by
  change a.val * (bpsScaleNat : Int) ≤ b.val * (bpsScaleNat : Int) ↔ a.val ≤ b.val
  constructor
  · intro h; exact int_le_of_mul_le_mul_right (by decide) h
  · intro h; exact Int.mul_le_mul_of_nonneg_right h (by decide)

theorem ofBps_lt_iff (a b : Bps) : ofBps a < ofBps b ↔ a < b := by
  change a.val * (bpsScaleNat : Int) < b.val * (bpsScaleNat : Int) ↔ a.val < b.val
  constructor
  · intro h; exact int_lt_of_mul_lt_mul_right (by decide) h
  · intro h; exact int_mul_lt_mul_of_pos_right (by decide) h

end QPos


/-! ============================================================================
    Section 3: Verified Interval Arithmetic (`Interval` & `QInterval`)
    Encoding 60% Credible Intervals `[P20, P80]`
    ============================================================================ -/

/-- Monotonicity predicate for integer-valued civilizational state maps. -/
def MonotoneInt (f : Int → Int) : Prop := ∀ ⦃a b : Int⦄, a ≤ b → f a ≤ f b

/-- Antitonicity predicate for integer-valued civilizational state maps. -/
def AntitoneInt (f : Int → Int) : Prop := ∀ ⦃a b : Int⦄, a ≤ b → f b ≤ f a

/-- Joint monotonicity predicate for bivariate integer maps. -/
def MonotoneInt2 (f : Int → Int → Int) : Prop :=
  ∀ ⦃a₁ a₂ b₁ b₂ : Int⦄, a₁ ≤ a₂ → b₁ ≤ b₂ → f a₁ b₁ ≤ f a₂ b₂

/-- Mixed monotone-antitone predicate: increasing in arg 1, decreasing in arg 2. -/
def MonoAntiInt2 (f : Int → Int → Int) : Prop :=
  ∀ ⦃a₁ a₂ b₁ b₂ : Int⦄, a₁ ≤ a₂ → b₁ ≤ b₂ → f a₁ b₂ ≤ f a₂ b₁

/-- Closed bounded integer interval `[lo, hi]` with proof `lo ≤ hi`.
    Primary verified representation of 60% credible intervals `[P20, P80]`
    in basis points or scaled integer state units. -/
structure Interval where
  lo : Int
  hi : Int
  valid : lo ≤ hi
  deriving DecidableEq, Repr

namespace Interval

theorem ext {I J : Interval} (hlo : I.lo = J.lo) (hhi : I.hi = J.hi) : I = J := by
  cases I
  cases J
  simp only at hlo hhi
  subst hlo
  subst hhi
  rfl

/-- Membership predicate `x ∈ [I.lo, I.hi]`. -/
def contains (I : Interval) (x : Int) : Prop := I.lo ≤ x ∧ x ≤ I.hi

/-- Interval inclusion `I ⊆ J` (`J.lo ≤ I.lo` and `I.hi ≤ J.hi`). -/
def subset (I J : Interval) : Prop := J.lo ≤ I.lo ∧ I.hi ≤ J.hi

instance (I : Interval) : DecidablePred I.contains :=
  fun x => inferInstanceAs (Decidable (I.lo ≤ x ∧ x ≤ I.hi))

instance : DecidableRel subset :=
  fun I J => inferInstanceAs (Decidable (J.lo ≤ I.lo ∧ I.hi ≤ J.hi))

/-- Interval width `hi - lo` (uncertainty spread `P80 - P20`). -/
def width (I : Interval) : Int := I.hi - I.lo

/-- Integer midpoint `⌊(lo + hi) / 2⌋`. -/
def midpoint (I : Interval) : Int := (I.lo + I.hi) / 2

/-- Predicate: entire interval is non-negative (`0 ≤ lo`). -/
def isNonneg (I : Interval) : Prop := 0 ≤ I.lo

/-- Predicate: entire interval lies inside `[0, 10000]` basis points. -/
def isUnitBps (I : Interval) : Prop := 0 ≤ I.lo ∧ I.hi ≤ bpsScale

/-- Degenerate singleton interval `[x, x]`. -/
def point (x : Int) : Interval := ⟨x, x, Int.le_refl x⟩

/-- Interval enclosure (hull) of two intervals `[min lo, max hi]`. -/
def hull (I J : Interval) : Interval :=
  ⟨min I.lo J.lo, max I.hi J.hi, by
    have hI := I.valid
    have hJ := J.valid
    omega⟩

/-- Intersection of two overlapping intervals. -/
def intersect (I J : Interval) (h : max I.lo J.lo ≤ min I.hi J.hi) : Interval :=
  ⟨max I.lo J.lo, min I.hi J.hi, h⟩

/-- Interval addition `[a₁ + b₁, a₂ + b₂]`. -/
def add (I J : Interval) : Interval :=
  ⟨I.lo + J.lo, I.hi + J.hi, Int.add_le_add I.valid J.valid⟩

/-- Interval negation `[-hi, -lo]`. -/
def neg (I : Interval) : Interval :=
  ⟨-I.hi, -I.lo, by have := I.valid; omega⟩

/-- Interval subtraction `[I.lo - J.hi, I.hi - J.lo]`. -/
def sub (I J : Interval) : Interval :=
  ⟨I.lo - J.hi, I.hi - J.lo, by have := I.valid; have := J.valid; omega⟩

/-- Non-negative scalar multiplication `[c * lo, c * hi]`. -/
def scaleNonneg (c : Int) (hc : 0 ≤ c) (I : Interval) : Interval :=
  ⟨c * I.lo, c * I.hi, Int.mul_le_mul_of_nonneg_left I.valid hc⟩

/-- Non-negative basis-point scaling `[⌊w * lo / 10000⌋, ⌊w * hi / 10000⌋]`. -/
def scaleBps (w : Bps) (hw : w.isNonneg) (I : Interval) : Interval :=
  ⟨(w.val * I.lo) / bpsScale, (w.val * I.hi) / bpsScale,
    int_ediv_le_ediv_of_pos (by decide : (0 : Int) < bpsScale)
      (Int.mul_le_mul_of_nonneg_left I.valid hw)⟩

/-- Interval multiplication for non-negative intervals. -/
def mulNonneg (I J : Interval) (hI : I.isNonneg) (hJ : J.isNonneg) : Interval :=
  ⟨I.lo * J.lo, I.hi * J.hi,
    int_mul_le_mul_of_nonneg I.valid J.valid hJ (Int.le_trans hI I.valid)⟩

/-- Convex combination of two intervals with unit basis-point weight `w`. -/
def convex (w : Bps) (hw : w.isUnit) (I J : Interval) : Interval :=
  ⟨(w.val * I.lo + (bpsScale - w.val) * J.lo) / bpsScale,
   (w.val * I.hi + (bpsScale - w.val) * J.hi) / bpsScale, by
    have hwc : 0 ≤ bpsScale - w.val := by unfold Bps.isUnit bpsScale at *; omega
    exact int_ediv_le_ediv_of_pos (by decide : (0 : Int) < bpsScale)
      (Int.add_le_add
        (Int.mul_le_mul_of_nonneg_left I.valid hw.1)
        (Int.mul_le_mul_of_nonneg_left J.valid hwc))⟩

/-- Image of an interval under a monotone function: `[f(lo), f(hi)]`. -/
def mapMonotone (f : Int → Int) (hf : MonotoneInt f) (I : Interval) : Interval :=
  ⟨f I.lo, f I.hi, hf I.valid⟩

/-- Image of an interval under an antitone function: `[f(hi), f(lo)]`. -/
def mapAntitone (f : Int → Int) (hf : AntitoneInt f) (I : Interval) : Interval :=
  ⟨f I.hi, f I.lo, hf I.valid⟩

/-- Image of two intervals under a jointly monotone function. -/
def mapMonotone2 (f : Int → Int → Int) (hf : MonotoneInt2 f) (I J : Interval) : Interval :=
  ⟨f I.lo J.lo, f I.hi J.hi, hf I.valid J.valid⟩

/-- Image of two intervals under a monotone-antitone function (`f(I.lo, J.hi)` to `f(I.hi, J.lo)`). -/
def mapMonoAnti (f : Int → Int → Int) (hf : MonoAntiInt2 f) (I J : Interval) : Interval :=
  ⟨f I.lo J.hi, f I.hi J.lo, hf I.valid J.valid⟩

instance : Add Interval := ⟨add⟩
instance : Sub Interval := ⟨sub⟩
instance : Neg Interval := ⟨neg⟩

-- Basic structural & membership theorems
theorem width_nonneg (I : Interval) : 0 ≤ I.width := by
  unfold width; have := I.valid; omega

theorem lo_mem (I : Interval) : I.contains I.lo := ⟨Int.le_refl I.lo, I.valid⟩
theorem hi_mem (I : Interval) : I.contains I.hi := ⟨I.valid, Int.le_refl I.hi⟩
theorem contains_point (x : Int) : (point x).contains x := ⟨Int.le_refl x, Int.le_refl x⟩

theorem midpoint_mem (I : Interval) : I.contains I.midpoint := by
  unfold contains midpoint
  have := I.valid
  omega

theorem subset_refl (I : Interval) : I.subset I := ⟨Int.le_refl I.lo, Int.le_refl I.hi⟩

theorem subset_trans {I J K : Interval} (hIJ : I.subset J) (hJK : J.subset K) : I.subset K :=
  ⟨Int.le_trans hJK.1 hIJ.1, Int.le_trans hIJ.2 hJK.2⟩

theorem subset_antisymm {I J : Interval} (hIJ : I.subset J) (hJI : J.subset I) : I = J :=
  ext (Int.le_antisymm hJI.1 hIJ.1) (Int.le_antisymm hIJ.2 hJI.2)

theorem contains_of_subset {I J : Interval} {x : Int} (hsub : I.subset J) (hx : I.contains x) :
    J.contains x :=
  ⟨Int.le_trans hsub.1 hx.1, Int.le_trans hx.2 hsub.2⟩

theorem width_le_of_subset {I J : Interval} (hsub : I.subset J) : I.width ≤ J.width := by
  unfold width subset at *; omega

theorem hull_left_subset (I J : Interval) : I.subset (hull I J) := by
  simp only [subset, hull]; omega

theorem hull_right_subset (I J : Interval) : J.subset (hull I J) := by
  simp only [subset, hull]; omega

theorem hull_contains_left {I J : Interval} {x : Int} (hx : I.contains x) :
    (hull I J).contains x :=
  contains_of_subset (hull_left_subset I J) hx

theorem hull_contains_right {I J : Interval} {x : Int} (hx : J.contains x) :
    (hull I J).contains x :=
  contains_of_subset (hull_right_subset I J) hx

theorem intersect_contains {I J : Interval} (h : max I.lo J.lo ≤ min I.hi J.hi) {x : Int}
    (hI : I.contains x) (hJ : J.contains x) : (intersect I J h).contains x := by
  simp only [contains, intersect] at *; omega

-- Soundness of interval arithmetic operations
theorem add_contains {I J : Interval} {x y : Int} (hx : I.contains x) (hy : J.contains y) :
    (I.add J).contains (x + y) :=
  ⟨Int.add_le_add hx.1 hy.1, Int.add_le_add hx.2 hy.2⟩

theorem neg_contains {I : Interval} {x : Int} (hx : I.contains x) :
    I.neg.contains (-x) := by
  simp only [contains, neg] at *; omega

theorem sub_contains {I J : Interval} {x y : Int} (hx : I.contains x) (hy : J.contains y) :
    (I.sub J).contains (x - y) := by
  simp only [contains, sub] at *; omega

theorem scaleNonneg_contains {I : Interval} {c x : Int} (hc : 0 ≤ c) (hx : I.contains x) :
    (I.scaleNonneg c hc).contains (c * x) :=
  ⟨Int.mul_le_mul_of_nonneg_left hx.1 hc, Int.mul_le_mul_of_nonneg_left hx.2 hc⟩

theorem scaleBps_contains {I : Interval} {w : Bps} {x : Int} (hw : w.isNonneg) (hx : I.contains x) :
    (I.scaleBps w hw).contains ((w.val * x) / bpsScale) := by
  have hpos : (0 : Int) < bpsScale := by decide
  exact ⟨int_ediv_le_ediv_of_pos hpos (Int.mul_le_mul_of_nonneg_left hx.1 hw),
         int_ediv_le_ediv_of_pos hpos (Int.mul_le_mul_of_nonneg_left hx.2 hw)⟩

theorem mulNonneg_contains {I J : Interval} {x y : Int}
    (hI : I.isNonneg) (hJ : J.isNonneg) (hx : I.contains x) (hy : J.contains y) :
    (I.mulNonneg J hI hJ).contains (x * y) :=
  ⟨int_mul_le_mul_of_nonneg hx.1 hy.1 hJ (Int.le_trans hI hx.1),
   int_mul_le_mul_of_nonneg hx.2 hy.2 (Int.le_trans hJ hy.1) (Int.le_trans hI I.valid)⟩

theorem convex_contains {w : Bps} {I J : Interval} {x y : Int}
    (hw : w.isUnit) (hx : I.contains x) (hy : J.contains y) :
    (convex w hw I J).contains ((w.val * x + (bpsScale - w.val) * y) / bpsScale) := by
  have hwc : 0 ≤ bpsScale - w.val := by unfold Bps.isUnit bpsScale at *; omega
  have hpos : (0 : Int) < bpsScale := by decide
  constructor
  · exact int_ediv_le_ediv_of_pos hpos
      (Int.add_le_add
        (Int.mul_le_mul_of_nonneg_left hx.1 hw.1)
        (Int.mul_le_mul_of_nonneg_left hy.1 hwc))
  · exact int_ediv_le_ediv_of_pos hpos
      (Int.add_le_add
        (Int.mul_le_mul_of_nonneg_left hx.2 hw.1)
        (Int.mul_le_mul_of_nonneg_left hy.2 hwc))

theorem add_width (I J : Interval) : (I.add J).width = I.width + J.width := by
  simp only [width, add]; omega

theorem scaleNonneg_width (c : Int) (hc : 0 ≤ c) (I : Interval) :
    (I.scaleNonneg c hc).width = c * I.width := by
  unfold width scaleNonneg
  rw [Int.mul_sub]

/-- **Monotone Interval Propagation Theorem**:
    If `f` is monotonically non-decreasing and `x ∈ [P20, P80]`, then
    `f(x) ∈ [f(P20), f(P80)]`. Core formal bridge propagating parameter credible
    intervals to civilizational state credible intervals. -/
theorem monotone_interval_propagation (f : Int → Int) (hf : MonotoneInt f)
    (I : Interval) {x : Int} (hx : I.contains x) :
    (I.mapMonotone f hf).contains (f x) :=
  ⟨hf hx.1, hf hx.2⟩

/-- **Antitone Interval Propagation Theorem**:
    If `f` is monotonically non-increasing and `x ∈ [P20, P80]`, then
    `f(x) ∈ [f(P80), f(P20)]`. -/
theorem antitone_interval_propagation (f : Int → Int) (hf : AntitoneInt f)
    (I : Interval) {x : Int} (hx : I.contains x) :
    (I.mapAntitone f hf).contains (f x) :=
  ⟨hf hx.2, hf hx.1⟩

/-- **Bivariate Monotone Interval Propagation Theorem**:
    Propagates two independent parameter credible intervals through a jointly monotone map. -/
theorem bivariate_monotone_propagation (f : Int → Int → Int) (hf : MonotoneInt2 f)
    (I J : Interval) {x y : Int} (hx : I.contains x) (hy : J.contains y) :
    (mapMonotone2 f hf I J).contains (f x y) :=
  ⟨hf hx.1 hy.1, hf hx.2 hy.2⟩

/-- **Mixed Monotone-Antitone Propagation Theorem**:
    For maps increasing in arg 1 and decreasing in arg 2 (e.g. cost/benefit ratios, net deficits). -/
theorem mono_anti_propagation (f : Int → Int → Int) (hf : MonoAntiInt2 f)
    (I J : Interval) {x y : Int} (hx : I.contains x) (hy : J.contains y) :
    (mapMonoAnti f hf I J).contains (f x y) :=
  ⟨hf hx.1 hy.2, hf hx.2 hy.1⟩

/-- Monotone mapping preserves interval inclusion (`I ⊆ J → f(I) ⊆ f(J)`). -/
theorem mapMonotone_subset (f : Int → Int) (hf : MonotoneInt f) {I J : Interval}
    (hsub : I.subset J) : (I.mapMonotone f hf).subset (J.mapMonotone f hf) :=
  ⟨hf hsub.1, hf hsub.2⟩

end Interval


/-- Monotonicity predicate on exact rationals `QPos`. -/
def MonotoneQ (f : QPos → QPos) : Prop := ∀ ⦃a b : QPos⦄, a ≤ b → f a ≤ f b

/-- Antitonicity predicate on exact rationals `QPos`. -/
def AntitoneQ (f : QPos → QPos) : Prop := ∀ ⦃a b : QPos⦄, a ≤ b → f b ≤ f a

/-- Closed bounded interval `[lo, hi]` over exact positive-denominator rationals `QPos`. -/
structure QInterval where
  lo : QPos
  hi : QPos
  valid : lo ≤ hi
  deriving Repr

namespace QInterval

/-- Membership predicate `x ∈ [I.lo, I.hi]` in `QPos`. -/
def contains (I : QInterval) (x : QPos) : Prop := I.lo ≤ x ∧ x ≤ I.hi

/-- Inclusion `I ⊆ J` for rational intervals. -/
def subset (I J : QInterval) : Prop := J.lo ≤ I.lo ∧ I.hi ≤ J.hi

/-- Embed a basis-point `Interval` into an exact `QInterval` over `10000`. -/
def ofBpsInterval (I : Interval) : QInterval :=
  ⟨QPos.ofBps ⟨I.lo⟩, QPos.ofBps ⟨I.hi⟩, (QPos.ofBps_le_iff ⟨I.lo⟩ ⟨I.hi⟩).mpr I.valid⟩

/-- Exact rational interval addition. -/
def add (I J : QInterval) : QInterval :=
  ⟨I.lo + J.lo, I.hi + J.hi, QPos.add_le_add I.valid J.valid⟩

/-- Exact rational non-negative scalar multiplication. -/
def scaleNonneg (c : QPos) (hc : c.isNonneg) (I : QInterval) : QInterval :=
  ⟨c * I.lo, c * I.hi, QPos.mul_le_mul_of_nonneg_left hc I.valid⟩

/-- Image of a `QInterval` under a monotone rational map. -/
def mapMonotone (f : QPos → QPos) (hf : MonotoneQ f) (I : QInterval) : QInterval :=
  ⟨f I.lo, f I.hi, hf I.valid⟩

/-- Image of a `QInterval` under an antitone rational map. -/
def mapAntitone (f : QPos → QPos) (hf : AntitoneQ f) (I : QInterval) : QInterval :=
  ⟨f I.hi, f I.lo, hf I.valid⟩

theorem add_contains {I J : QInterval} {x y : QPos} (hx : I.contains x) (hy : J.contains y) :
    (I.add J).contains (x + y) :=
  ⟨QPos.add_le_add hx.1 hy.1, QPos.add_le_add hx.2 hy.2⟩

theorem scaleNonneg_contains {I : QInterval} {c x : QPos} (hc : c.isNonneg) (hx : I.contains x) :
    (I.scaleNonneg c hc).contains (c * x) :=
  ⟨QPos.mul_le_mul_of_nonneg_left hc hx.1, QPos.mul_le_mul_of_nonneg_left hc hx.2⟩

theorem monotone_interval_propagation (f : QPos → QPos) (hf : MonotoneQ f)
    (I : QInterval) {x : QPos} (hx : I.contains x) :
    (I.mapMonotone f hf).contains (f x) :=
  ⟨hf hx.1, hf hx.2⟩

theorem antitone_interval_propagation (f : QPos → QPos) (hf : AntitoneQ f)
    (I : QInterval) {x : QPos} (hx : I.contains x) :
    (I.mapAntitone f hf).contains (f x) :=
  ⟨hf hx.2, hf hx.1⟩

theorem ofBpsInterval_contains_iff (I : Interval) (x : Int) :
    (ofBpsInterval I).contains (QPos.ofBps ⟨x⟩) ↔ I.contains x := by
  unfold contains ofBpsInterval Interval.contains
  rw [QPos.ofBps_le_iff, QPos.ofBps_le_iff]
  rfl

end QInterval


/-! ============================================================================
    Section 4: Study Timeline (2027–2077), Five Decadal Epochs & AI Regimes
    ============================================================================ -/

/-- Five decadal epochs spanning the 50-year prediction window 2027–2077. -/
inductive DecadeEpoch where
  | d2027_2036  -- Epoch I:   2027–2036 (t ∈ [0, 9])
  | d2037_2046  -- Epoch II:  2037–2046 (t ∈ [10, 19])
  | d2047_2056  -- Epoch III: 2047–2056 (t ∈ [20, 29])
  | d2057_2066  -- Epoch IV:  2057–2066 (t ∈ [30, 39])
  | d2067_2077  -- Epoch V:   2067–2077 (t ∈ [40, 50], includes terminal year 2077)
  deriving DecidableEq, Repr, BEq

namespace DecadeEpoch

/-- Ordinal index `0..4` of each decadal epoch. -/
def index : DecadeEpoch → Nat
  | d2027_2036 => 0
  | d2037_2046 => 1
  | d2047_2056 => 2
  | d2057_2066 => 3
  | d2067_2077 => 4

/-- First calendar year of the epoch. -/
def startYear : DecadeEpoch → Nat
  | d2027_2036 => 2027
  | d2037_2046 => 2037
  | d2047_2056 => 2047
  | d2057_2066 => 2057
  | d2067_2077 => 2067

/-- Final calendar year (inclusive) of the epoch. -/
def endYear : DecadeEpoch → Nat
  | d2027_2036 => 2036
  | d2037_2046 => 2046
  | d2047_2056 => 2056
  | d2057_2066 => 2066
  | d2067_2077 => 2077

instance : LE DecadeEpoch := ⟨fun a b => a.index ≤ b.index⟩
instance : LT DecadeEpoch := ⟨fun a b => a.index < b.index⟩
instance : DecidableLE DecadeEpoch := fun a b => inferInstanceAs (Decidable (a.index ≤ b.index))
instance : DecidableLT DecadeEpoch := fun a b => inferInstanceAs (Decidable (a.index < b.index))

theorem start_le_end (e : DecadeEpoch) : e.startYear ≤ e.endYear := by
  cases e <;> decide

end DecadeEpoch

/-- Discrete annual index `t ∈ {0, ..., 50}` corresponding to calendar years `2027 + t`
    spanning 2027 through 2077. -/
structure YearOffset where
  t : Nat
  bound : t ≤ 50
  deriving DecidableEq, Repr

namespace YearOffset

theorem ext {a b : YearOffset} (h : a.t = b.t) : a = b := by
  cases a
  cases b
  simp only at h
  subst h
  rfl

/-- Starting calendar year (`2027`). -/
def startCalendarYear : Nat := 2027

/-- Terminal calendar year (`2077`). -/
def endCalendarYear : Nat := 2077

/-- Horizon length in years (`50`). -/
def maxOffset : Nat := 50

/-- Convert a year offset `t` to its calendar year `2027 + t`. -/
def toCalendarYear (y : YearOffset) : Nat := startCalendarYear + y.t

/-- Initial study year: 2027 (`t = 0`). -/
def first : YearOffset := ⟨0, by decide⟩

/-- Terminal study year: 2077 (`t = 50`). -/
def last : YearOffset := ⟨50, by decide⟩

/-- Advance by one year if strictly prior to 2077. -/
def next? (y : YearOffset) : Option YearOffset :=
  if h : y.t < 50 then some ⟨y.t + 1, by omega⟩ else none

/-- Map each year offset to its unique decadal epoch. -/
def epoch (y : YearOffset) : DecadeEpoch :=
  if y.t < 10 then .d2027_2036
  else if y.t < 20 then .d2037_2046
  else if y.t < 30 then .d2047_2056
  else if y.t < 40 then .d2057_2066
  else .d2067_2077

instance : LE YearOffset := ⟨fun a b => a.t ≤ b.t⟩
instance : LT YearOffset := ⟨fun a b => a.t < b.t⟩
instance : DecidableLE YearOffset := fun a b => inferInstanceAs (Decidable (a.t ≤ b.t))
instance : DecidableLT YearOffset := fun a b => inferInstanceAs (Decidable (a.t < b.t))

theorem first_calendarYear : first.toCalendarYear = 2027 := rfl
theorem last_calendarYear : last.toCalendarYear = 2077 := rfl
theorem first_epoch : first.epoch = .d2027_2036 := rfl
theorem last_epoch : last.epoch = .d2067_2077 := rfl

theorem toCalendarYear_bounds (y : YearOffset) :
    2027 ≤ y.toCalendarYear ∧ y.toCalendarYear ≤ 2077 := by
  unfold toCalendarYear startCalendarYear
  have := y.bound
  omega

theorem toCalendarYear_injective {a b : YearOffset}
    (h : a.toCalendarYear = b.toCalendarYear) : a = b := by
  unfold toCalendarYear startCalendarYear at h
  exact ext (by omega)

theorem toCalendarYear_mono {a b : YearOffset} (h : a ≤ b) :
    a.toCalendarYear ≤ b.toCalendarYear := by
  unfold toCalendarYear startCalendarYear
  exact Nat.add_le_add_left h 2027

/-- Every year offset's calendar year lies strictly within its assigned `DecadeEpoch` bounds. -/
theorem epoch_contains_calendarYear (y : YearOffset) :
    y.epoch.startYear ≤ y.toCalendarYear ∧ y.toCalendarYear ≤ y.epoch.endYear := by
  unfold epoch toCalendarYear startCalendarYear
  have hb := y.bound
  split
  · simp [DecadeEpoch.startYear, DecadeEpoch.endYear]; omega
  · split
    · simp [DecadeEpoch.startYear, DecadeEpoch.endYear]; omega
    · split
      · simp [DecadeEpoch.startYear, DecadeEpoch.endYear]; omega
      · split
        · simp [DecadeEpoch.startYear, DecadeEpoch.endYear]; omega
        · simp [DecadeEpoch.startYear, DecadeEpoch.endYear]; omega

/-- Closed-form decadal epoch index formula: `y.epoch.index = min 4 (y.t / 10)`. -/
theorem epoch_index_eq_div (y : YearOffset) :
    y.epoch.index = min 4 (y.t / 10) := by
  unfold epoch
  split
  · simp only [DecadeEpoch.index]; omega
  · split
    · simp only [DecadeEpoch.index]; omega
    · split
      · simp only [DecadeEpoch.index]; omega
      · split
        · simp only [DecadeEpoch.index]; omega
        · simp only [DecadeEpoch.index]; omega

/-- Epoch assignment is monotonically non-decreasing along the 2027–2077 timeline. -/
theorem epoch_mono {a b : YearOffset} (hab : a ≤ b) : a.epoch ≤ b.epoch := by
  change a.epoch.index ≤ b.epoch.index
  change a.t ≤ b.t at hab
  rw [epoch_index_eq_div, epoch_index_eq_div]
  omega

end YearOffset


/-- Three canonical AI evolutionary regimes:
    - `Stagnation` ($\mathcal{R}_S$): S-curve capability plateau + 15–25y institutional diffusion.
    - `Linear` ($\mathcal{R}_L$): Steady linear/polynomial engineering accumulation.
    - `Exponential` ($\mathcal{R}_E$): Recursive self-improvement to physical/thermodynamic limits. -/
inductive Regime where
  | Stagnation
  | Linear
  | Exponential
  deriving DecidableEq, Repr, BEq

namespace Regime

/-- Capability acceleration rank: `Stagnation (0) < Linear (1) < Exponential (2)`. -/
def rank : Regime → Nat
  | Stagnation => 0
  | Linear => 1
  | Exponential => 2

instance : LE Regime := ⟨fun a b => a.rank ≤ b.rank⟩
instance : LT Regime := ⟨fun a b => a.rank < b.rank⟩
instance : DecidableLE Regime := fun a b => inferInstanceAs (Decidable (a.rank ≤ b.rank))
instance : DecidableLT Regime := fun a b => inferInstanceAs (Decidable (a.rank < b.rank))

theorem stagnation_lt_linear : Regime.Stagnation < Regime.Linear := by decide
theorem linear_lt_exponential : Regime.Linear < Regime.Exponential := by decide
theorem stagnation_lt_exponential : Regime.Stagnation < Regime.Exponential := by decide

end Regime

/-- Probability distribution (in basis points summing to 10000) across the three AI regimes. -/
structure RegimeWeights where
  stagnation : Bps
  linear : Bps
  exponential : Bps
  stagnation_nonneg : stagnation.isNonneg
  linear_nonneg : linear.isNonneg
  exponential_nonneg : exponential.isNonneg
  sum_eq_scale : stagnation.val + linear.val + exponential.val = bpsScale
  deriving DecidableEq, Repr

namespace RegimeWeights

/-- Regime-weighted expectation `⌊(w_S * v(S) + w_L * v(L) + w_E * v(E)) / 10000⌋`. -/
def expected (w : RegimeWeights) (v : Regime → Int) : Int :=
  (w.stagnation.val * v .Stagnation +
   w.linear.val * v .Linear +
   w.exponential.val * v .Exponential) / bpsScale

/-- Regime-weighted expectation is monotone in pointwise branch outcomes. -/
theorem expected_mono (w : RegimeWeights) {u v : Regime → Int}
    (hle : ∀ r, u r ≤ v r) : w.expected u ≤ w.expected v := by
  have hpos : (0 : Int) < bpsScale := by decide
  have hS := Int.mul_le_mul_of_nonneg_left (hle .Stagnation) w.stagnation_nonneg
  have hL := Int.mul_le_mul_of_nonneg_left (hle .Linear) w.linear_nonneg
  have hE := Int.mul_le_mul_of_nonneg_left (hle .Exponential) w.exponential_nonneg
  exact int_ediv_le_ediv_of_pos hpos (Int.add_le_add (Int.add_le_add hS hL) hE)

/-- Regime-weighted expectation lies inside `[lo, hi]` whenever every branch outcome does. -/
theorem expected_bounds (w : RegimeWeights) (v : Regime → Int) {lo hi : Int}
    (hS : lo ≤ v .Stagnation ∧ v .Stagnation ≤ hi)
    (hL : lo ≤ v .Linear ∧ v .Linear ≤ hi)
    (hE : lo ≤ v .Exponential ∧ v .Exponential ≤ hi) :
    lo ≤ w.expected v ∧ w.expected v ≤ hi := by
  have hloS := Int.mul_le_mul_of_nonneg_left hS.1 w.stagnation_nonneg
  have hhiS := Int.mul_le_mul_of_nonneg_left hS.2 w.stagnation_nonneg
  have hloL := Int.mul_le_mul_of_nonneg_left hL.1 w.linear_nonneg
  have hhiL := Int.mul_le_mul_of_nonneg_left hL.2 w.linear_nonneg
  have hloE := Int.mul_le_mul_of_nonneg_left hE.1 w.exponential_nonneg
  have hhiE := Int.mul_le_mul_of_nonneg_left hE.2 w.exponential_nonneg
  have hsum := w.sum_eq_scale
  have hloSum : bpsScale * lo ≤
      w.stagnation.val * v .Stagnation + w.linear.val * v .Linear + w.exponential.val * v .Exponential := by
    have heq : (w.stagnation.val + w.linear.val + w.exponential.val) * lo = bpsScale * lo := by
      rw [hsum]
    have hdist : (w.stagnation.val + w.linear.val + w.exponential.val) * lo =
        w.stagnation.val * lo + w.linear.val * lo + w.exponential.val * lo := by
      rw [Int.add_mul, Int.add_mul]
    omega
  have hhiSum :
      w.stagnation.val * v .Stagnation + w.linear.val * v .Linear + w.exponential.val * v .Exponential ≤
      bpsScale * hi := by
    have heq : (w.stagnation.val + w.linear.val + w.exponential.val) * hi = bpsScale * hi := by
      rw [hsum]
    have hdist : (w.stagnation.val + w.linear.val + w.exponential.val) * hi =
        w.stagnation.val * hi + w.linear.val * hi + w.exponential.val * hi := by
      rw [Int.add_mul, Int.add_mul]
    omega
  have hpos : (0 : Int) < bpsScale := by decide
  constructor
  · have h := int_ediv_le_ediv_of_pos hpos hloSum
    rw [int_mul_ediv_cancel_left_pos lo hpos] at h
    exact h
  · have h := int_ediv_le_ediv_of_pos hpos hhiSum
    rw [int_mul_ediv_cancel_left_pos hi hpos] at h
    exact h

/-- Regime-weighted interval mixture combining per-regime `[P20, P80]` intervals. -/
def expectedInterval (w : RegimeWeights) (I : Regime → Interval) : Interval :=
  ⟨w.expected (fun r => (I r).lo),
   w.expected (fun r => (I r).hi),
   w.expected_mono (fun r => (I r).valid)⟩

theorem expectedInterval_contains (w : RegimeWeights) (I : Regime → Interval)
    (v : Regime → Int) (hmem : ∀ r, (I r).contains (v r)) :
    (w.expectedInterval I).contains (w.expected v) :=
  ⟨w.expected_mono (fun r => (hmem r).1), w.expected_mono (fun r => (hmem r).2)⟩

end RegimeWeights


/-! ============================================================================
    Section 5: Discrete Trajectory Operator, Fixed-Point Bounds, Contractions,
               Threshold Crossing & Irreversibility Hysteresis
    ============================================================================ -/

/-- Discrete-time trajectory operator: applies `step` `n` times starting from state `s`. -/
def iterateStep {S : Type u} (step : S → S) : Nat → S → S
  | 0, s => s
  | n + 1, s => step (iterateStep step n s)

@[simp] theorem iterateStep_zero {S : Type u} (step : S → S) (s : S) :
    iterateStep step 0 s = s := rfl

@[simp] theorem iterateStep_succ {S : Type u} (step : S → S) (n : Nat) (s : S) :
    iterateStep step (n + 1) s = step (iterateStep step n s) := rfl

theorem iterateStep_succ' {S : Type u} (step : S → S) (n : Nat) (s : S) :
    iterateStep step (n + 1) s = iterateStep step n (step s) := by
  induction n with
  | zero => rfl
  | succ n ih =>
      rw [iterateStep_succ, ih, iterateStep_succ]

theorem iterateStep_add {S : Type u} (step : S → S) (m n : Nat) (s : S) :
    iterateStep step (m + n) s = iterateStep step m (iterateStep step n s) := by
  induction m with
  | zero => simp
  | succ m ih =>
      rw [Nat.succ_add, iterateStep_succ, iterateStep_succ, ih]

/-- Any fixed point `step s = s` remains stationary for all future times `n`. -/
theorem iterateStep_fixed_point {S : Type u} {step : S → S} {s : S}
    (hfix : step s = s) (n : Nat) :
    iterateStep step n s = s := by
  induction n with
  | zero => rfl
  | succ n ih => rw [iterateStep_succ, ih, hfix]

/-- Forward-invariant predicate preservation across discrete trajectories. -/
theorem iterateStep_invariant {S : Type u} {step : S → S} {P : S → Prop}
    (hpres : ∀ x, P x → P (step x)) {s : S} (hs : P s) (n : Nat) :
    P (iterateStep step n s) := by
  induction n with
  | zero => exact hs
  | succ n ih => exact hpres _ ih

/-- Monotonicity of `iterateStep` in the initial state under any relation `R`. -/
theorem iterateStep_mono_init {S : Type u} {R : S → S → Prop} {step : S → S}
    (hmono : ∀ ⦃x y⦄, R x y → R (step x) (step y))
    {s₁ s₂ : S} (hinit : R s₁ s₂) (n : Nat) :
    R (iterateStep step n s₁) (iterateStep step n s₂) := by
  induction n with
  | zero => exact hinit
  | succ n ih => exact hmono ih

/-- Monotone ascending trajectory: if `R s (step s)` and `step` is `R`-monotone,
    then the trajectory is non-decreasing in time (`m ≤ n → R x_m x_n`). -/
theorem iterateStep_nondecreasing {S : Type u} {R : S → S → Prop}
    (hrefl : ∀ x, R x x) (htrans : ∀ ⦃x y z⦄, R x y → R y z → R x z)
    {step : S → S} (hmono : ∀ ⦃x y⦄, R x y → R (step x) (step y))
    {s : S} (hup : R s (step s)) {m n : Nat} (hmn : m ≤ n) :
    R (iterateStep step m s) (iterateStep step n s) := by
  have haux : ∀ k : Nat, R (iterateStep step m s) (iterateStep step (m + k) s) := by
    intro k
    induction k with
    | zero => simpa using hrefl (iterateStep step m s)
    | succ k ih =>
        have hstep : R (iterateStep step (m + k) s) (iterateStep step (m + k + 1) s) := by
          rw [iterateStep_succ']
          exact iterateStep_mono_init hmono hup (m + k)
        have hmk : m + (k + 1) = m + k + 1 := Nat.add_assoc m k 1
        rw [hmk]
        exact htrans ih hstep
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hmn
  exact haux k

/-- Monotone descending trajectory: if `R (step s) s` and `step` is `R`-monotone,
    then the trajectory is non-increasing in time (`m ≤ n → R x_n x_m`). -/
theorem iterateStep_nonincreasing {S : Type u} {R : S → S → Prop}
    (hrefl : ∀ x, R x x) (htrans : ∀ ⦃x y z⦄, R x y → R y z → R x z)
    {step : S → S} (hmono : ∀ ⦃x y⦄, R x y → R (step x) (step y))
    {s : S} (hdown : R (step s) s) {m n : Nat} (hmn : m ≤ n) :
    R (iterateStep step n s) (iterateStep step m s) := by
  have haux : ∀ k : Nat, R (iterateStep step (m + k) s) (iterateStep step m s) := by
    intro k
    induction k with
    | zero => simpa using hrefl (iterateStep step m s)
    | succ k ih =>
        have hstep : R (iterateStep step (m + k + 1) s) (iterateStep step (m + k) s) := by
          rw [iterateStep_succ']
          exact iterateStep_mono_init hmono hdown (m + k)
        have hmk : m + (k + 1) = m + k + 1 := Nat.add_assoc m k 1
        rw [hmk]
        exact htrans hstep ih
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hmn
  exact haux k

/-- **Iterated Monotone Interval Propagation Theorem**:
    Propagates a `[P20, P80]` initial credible interval through `n` steps of a
    monotone civilizational transition function `step`. -/
theorem iterate_interval_propagation (step : Int → Int) (hmono : MonotoneInt step)
    (I : Interval) {x : Int} (hx : I.contains x) (n : Nat) :
    (iterateStep (Interval.mapMonotone step hmono) n I).contains (iterateStep step n x) := by
  induction n with
  | zero => exact hx
  | succ n ih =>
      rw [iterateStep_succ, iterateStep_succ]
      exact Interval.monotone_interval_propagation step hmono _ ih

-- Fixed-point upper and lower bounds for monotone operators
/-- Every fixed point `s* ≥ lo` is bounded below by the entire ascending orbit of `lo`. -/
theorem fixed_point_lower_bound {S : Type u} {R : S → S → Prop} {step : S → S}
    (hmono : ∀ ⦃x y⦄, R x y → R (step x) (step y))
    {lo sStar : S} (hfix : step sStar = sStar) (hle : R lo sStar) (n : Nat) :
    R (iterateStep step n lo) sStar := by
  have h := iterateStep_mono_init hmono hle n
  rw [iterateStep_fixed_point hfix n] at h
  exact h

/-- Every fixed point `s* ≤ hi` is bounded above by the entire descending orbit of `hi`. -/
theorem fixed_point_upper_bound {S : Type u} {R : S → S → Prop} {step : S → S}
    (hmono : ∀ ⦃x y⦄, R x y → R (step x) (step y))
    {hi sStar : S} (hfix : step sStar = sStar) (hle : R sStar hi) (n : Nat) :
    R sStar (iterateStep step n hi) := by
  have h := iterateStep_mono_init hmono hle n
  rw [iterateStep_fixed_point hfix n] at h
  exact h

/-- **Invariant Box & Fixed-Point Sandwich Theorem**:
    If `step : Int → Int` is monotone and maps `[lo, hi]` into itself (`lo ≤ step lo`,
    `step hi ≤ hi`), then:
    1. Every trajectory starting in `[lo, hi]` remains in `[lo, hi]` forever;
    2. Every fixed point `x* ∈ [lo, hi]` is sandwiched between the `n`-step lower and
       upper iterates `iterateStep step n lo ≤ x* ≤ iterateStep step n hi`. -/
theorem invariant_box_of_monotone {step : Int → Int} (hmono : MonotoneInt step)
    (I : Interval) (hlo : I.lo ≤ step I.lo) (hhi : step I.hi ≤ I.hi) :
    (∀ x, I.contains x → ∀ n, I.contains (iterateStep step n x)) ∧
    (∀ xStar, step xStar = xStar → I.contains xStar →
      ∀ n, iterateStep step n I.lo ≤ xStar ∧ xStar ≤ iterateStep step n I.hi) := by
  constructor
  · intro x hx n
    have hpres : ∀ z, I.contains z → I.contains (step z) := by
      intro z hz
      exact ⟨Int.le_trans hlo (hmono hz.1), Int.le_trans (hmono hz.2) hhi⟩
    exact iterateStep_invariant hpres hx n
  · intro xStar hfix hxStar n
    exact ⟨fixed_point_lower_bound hmono hfix hxStar.1 n,
           fixed_point_upper_bound hmono hfix hxStar.2 n⟩

-- Contractive discrete operators (`k < 10000` Bps Lipschitz contraction)
/-- Discrete Lipschitz contraction with factor `k : Bps` (`0 ≤ k < 10000`):
    `10000 * |step x - step y| ≤ k * |x - y|`. -/
structure IsContractionBps (step : Int → Int) (k : Bps) : Prop where
  k_nonneg : k.isNonneg
  k_lt_one : k.val < bpsScale
  lipschitz : ∀ x y : Int, bpsScaleNat * (step x - step y).natAbs ≤ k.val.toNat * (x - y).natAbs

/-- **Contraction Fixed-Point Uniqueness Theorem**:
    A basis-point contractive operator on `Int` has at most one fixed point. -/
theorem contraction_fixed_point_unique {step : Int → Int} {k : Bps}
    (hc : IsContractionBps step k) {x y : Int}
    (hx : step x = x) (hy : step y = y) : x = y := by
  have hlip := hc.lipschitz x y
  rw [hx, hy] at hlip
  have hklt : k.val.toNat < bpsScaleNat := by
    have h0 := hc.k_nonneg
    have h1 := hc.k_lt_one
    unfold Bps.isNonneg bpsScale bpsScaleNat at *
    omega
  have hzero : (x - y).natAbs = 0 := by
    by_cases hz : (x - y).natAbs = 0
    · exact hz
    · have hpos : 0 < (x - y).natAbs := Nat.pos_of_ne_zero hz
      have hstrict : k.val.toNat * (x - y).natAbs < bpsScaleNat * (x - y).natAbs :=
        Nat.mul_lt_mul_of_pos_right hklt hpos
      omega
  omega

/-- **Geometric Gap Decay Theorem**:
    After `n` iterations of a `k`-contractive operator,
    `10000^n * |x_n - y_n| ≤ k^n * |x_0 - y_0|`. -/
theorem contraction_gap_decay {step : Int → Int} {k : Bps}
    (hc : IsContractionBps step k) (x y : Int) (n : Nat) :
    bpsScaleNat ^ n * (iterateStep step n x - iterateStep step n y).natAbs ≤
      k.val.toNat ^ n * (x - y).natAbs := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Nat.pow_succ, Nat.pow_succ, iterateStep_succ, iterateStep_succ]
      have hstep := hc.lipschitz (iterateStep step n x) (iterateStep step n y)
      calc
        bpsScaleNat ^ n * bpsScaleNat *
            (step (iterateStep step n x) - step (iterateStep step n y)).natAbs
            = bpsScaleNat ^ n *
              (bpsScaleNat * (step (iterateStep step n x) - step (iterateStep step n y)).natAbs) := by
                rw [Nat.mul_assoc]
        _ ≤ bpsScaleNat ^ n *
              (k.val.toNat * (iterateStep step n x - iterateStep step n y).natAbs) :=
                Nat.mul_le_mul_left _ hstep
        _ = k.val.toNat *
              (bpsScaleNat ^ n * (iterateStep step n x - iterateStep step n y).natAbs) := by
                rw [Nat.mul_left_comm]
        _ ≤ k.val.toNat * (k.val.toNat ^ n * (x - y).natAbs) :=
                Nat.mul_le_mul_left _ ih
        _ = k.val.toNat ^ n * k.val.toNat * (x - y).natAbs := by
                rw [Nat.mul_comm k.val.toNat (k.val.toNat ^ n * (x - y).natAbs),
                    Nat.mul_assoc, Nat.mul_comm (x - y).natAbs k.val.toNat, ← Nat.mul_assoc]

/-- **Contraction Distance-to-Fixed-Point Bound**:
    After `n` iterations, `10000^n * |x_n - x*| ≤ k^n * |x_0 - x*|`. -/
theorem contraction_dist_to_fixed_point {step : Int → Int} {k : Bps}
    (hc : IsContractionBps step k) {xStar : Int} (hfix : step xStar = xStar)
    (x : Int) (n : Nat) :
    bpsScaleNat ^ n * (iterateStep step n x - xStar).natAbs ≤
      k.val.toNat ^ n * (x - xStar).natAbs := by
  have h := contraction_gap_decay hc x xStar n
  rw [iterateStep_fixed_point hfix n] at h
  exact h

/-- Strict Lyapunov descent on discrete state space: any distinct states move strictly closer. -/
theorem contraction_strict_descent {step : Int → Int} {k : Bps}
    (hc : IsContractionBps step k) {x y : Int} (hne : x ≠ y) :
    (step x - step y).natAbs < (x - y).natAbs := by
  have hlip := hc.lipschitz x y
  have hklt : k.val.toNat < bpsScaleNat := by
    have h0 := hc.k_nonneg
    have h1 := hc.k_lt_one
    unfold Bps.isNonneg bpsScale bpsScaleNat at *
    omega
  have hpos : 0 < (x - y).natAbs := by omega
  have hstrict : k.val.toNat * (x - y).natAbs < bpsScaleNat * (x - y).natAbs :=
    Nat.mul_lt_mul_of_pos_right hklt hpos
  have hlt : bpsScaleNat * (step x - step y).natAbs < bpsScaleNat * (x - y).natAbs :=
    Nat.lt_of_le_of_lt hlip hstrict
  exact Nat.lt_of_mul_lt_mul_left hlt

/-- **Discrete Contraction Finite-Time Absorption**:
    On an integer state grid, a contractive operator with fixed point `x*` reaches `x*`
    in at most `|x - x*|` steps. -/
theorem contraction_exact_absorption {step : Int → Int} {k : Bps}
    (hc : IsContractionBps step k) {xStar : Int} (hfix : step xStar = xStar) :
    ∀ d : Nat, ∀ x : Int, (x - xStar).natAbs ≤ d → iterateStep step d x = xStar := by
  intro d
  induction d with
  | zero =>
      intro x hx
      simp only [iterateStep_zero]
      omega
  | succ d ih =>
      intro x hx
      rw [iterateStep_succ']
      by_cases heq : x = xStar
      · subst heq
        rw [hfix]
        exact iterateStep_fixed_point hfix d
      · have hdesc := contraction_strict_descent hc heq
        rw [hfix] at hdesc
        exact ih (step x) (by omega)

-- Threshold Crossing & Irreversibility Hysteresis Theorems
/-- **Finite-Time Upper Threshold Crossing Theorem**:
    If whenever `measure s < θ` the system advances by at least `δ`, then within
    `N` steps (whenever `measure s₀ + N * δ ≥ θ`), the trajectory MUST cross `≥ θ`. -/
theorem threshold_crossing_upper {S : Type u} (step : S → S) (measure : S → Int)
    (θ δ : Int)
    (hdrift : ∀ s, measure s < θ → measure s + δ ≤ measure (step s)) :
    ∀ N : Nat, ∀ s₀ : S,
      θ ≤ measure s₀ + (N : Int) * δ →
      ∃ k : Nat, k ≤ N ∧ θ ≤ measure (iterateStep step k s₀) := by
  intro N
  induction N with
  | zero =>
      intro s₀ hbound
      refine ⟨0, Nat.le_refl 0, ?_⟩
      simpa using hbound
  | succ N ih =>
      intro s₀ hbound
      by_cases hnow : θ ≤ measure s₀
      · exact ⟨0, Nat.zero_le _, hnow⟩
      · have hlt : measure s₀ < θ := by omega
        have hstep := hdrift s₀ hlt
        have hnextBound : θ ≤ measure (step s₀) + (N : Int) * δ := by
          have hcast : ((N + 1 : Nat) : Int) * δ = (N : Int) * δ + δ := by
            rw [Int.natCast_add, Int.add_mul]
            simp
          omega
        rcases ih (step s₀) hnextBound with ⟨k, hkN, hkcross⟩
        refine ⟨k + 1, Nat.succ_le_succ hkN, ?_⟩
        rw [iterateStep_succ']
        exact hkcross

/-- **Explicit Hitting-Time Upper Crossing Corollary**:
    Under strictly positive drift `δ > 0`, crossing `θ` is guaranteed within
    `((θ - measure s₀ + δ - 1) / δ).toNat` steps. -/
theorem threshold_crossing_upper_explicit {S : Type u} (step : S → S) (measure : S → Int)
    (θ δ : Int) (hδ : 0 < δ)
    (hdrift : ∀ s, measure s < θ → measure s + δ ≤ measure (step s))
    (s₀ : S) :
    ∃ k : Nat, k ≤ ((θ - measure s₀ + δ - 1) / δ).toNat ∧
      θ ≤ measure (iterateStep step k s₀) := by
  by_cases hnow : θ ≤ measure s₀
  · exact ⟨0, Nat.zero_le _, hnow⟩
  · let q : Int := (θ - measure s₀ + δ - 1) / δ
    have hnum_pos : 0 ≤ θ - measure s₀ + δ - 1 := by omega
    have hq_nonneg : 0 ≤ q := int_ediv_nonneg_of_pos hnum_pos hδ
    have hdiv : δ * q + (θ - measure s₀ + δ - 1) % δ = θ - measure s₀ + δ - 1 :=
      Int.mul_ediv_add_emod (θ - measure s₀ + δ - 1) δ
    have hrem : (θ - measure s₀ + δ - 1) % δ < δ := Int.emod_lt_of_pos _ hδ
    have hmul : θ - measure s₀ ≤ q * δ := by
      have hcomm : δ * q = q * δ := Int.mul_comm δ q
      omega
    have hcast : (q.toNat : Int) = q := by omega
    have hbound : θ ≤ measure s₀ + (q.toNat : Int) * δ := by
      rw [hcast]
      omega
    exact threshold_crossing_upper step measure θ δ hdrift q.toNat s₀ hbound

/-- **Finite-Time Lower Threshold Crossing Theorem**:
    Dual erosion theorem (e.g., labor share collapse or demographic depletion):
    if whenever `θ < measure s` the system drops by at least `δ`, then within
    `N` steps (whenever `measure s₀ - N * δ ≤ θ`), the trajectory MUST drop to `≤ θ`. -/
theorem threshold_crossing_lower {S : Type u} (step : S → S) (measure : S → Int)
    (θ δ : Int)
    (hdrift : ∀ s, θ < measure s → measure (step s) ≤ measure s - δ) :
    ∀ N : Nat, ∀ s₀ : S,
      measure s₀ - (N : Int) * δ ≤ θ →
      ∃ k : Nat, k ≤ N ∧ measure (iterateStep step k s₀) ≤ θ := by
  intro N
  induction N with
  | zero =>
      intro s₀ hbound
      refine ⟨0, Nat.le_refl 0, ?_⟩
      simpa using hbound
  | succ N ih =>
      intro s₀ hbound
      by_cases hnow : measure s₀ ≤ θ
      · exact ⟨0, Nat.zero_le _, hnow⟩
      · have hgt : θ < measure s₀ := by omega
        have hstep := hdrift s₀ hgt
        have hnextBound : measure (step s₀) - (N : Int) * δ ≤ θ := by
          have hcast : ((N + 1 : Nat) : Int) * δ = (N : Int) * δ + δ := by
            rw [Int.natCast_add, Int.add_mul]
            simp
          omega
        rcases ih (step s₀) hnextBound with ⟨k, hkN, hkcross⟩
        refine ⟨k + 1, Nat.succ_le_succ hkN, ?_⟩
        rw [iterateStep_succ']
        exact hkcross

/-- Clean auxiliary lemma: minimal witness for any decidable predicate on `Nat`. -/
private theorem nat_exists_min (Q : Nat → Prop) [DecidablePred Q] :
    ∀ b : Nat, (∃ m, m ≤ b ∧ Q m) →
      ∃ k : Nat, k ≤ b ∧ Q k ∧ ∀ j : Nat, j < k → ¬ Q j := by
  intro b
  induction b with
  | zero =>
      rintro ⟨m, hm0, hQm⟩
      have hm : m = 0 := by omega
      subst hm
      exact ⟨0, Nat.le_refl 0, hQm, fun j hj => by omega⟩
  | succ b ih =>
      rintro ⟨m, hmb, hQm⟩
      by_cases hprev : ∃ r, r ≤ b ∧ Q r
      · rcases ih hprev with ⟨k, hkb, hQk, hmin⟩
        exact ⟨k, Nat.le_succ_of_le hkb, hQk, hmin⟩
      · have hmeq : m = b + 1 := by
          by_cases heq : m = b + 1
          · exact heq
          · exact False.elim (hprev ⟨m, by omega, hQm⟩)
        subst hmeq
        exact ⟨b + 1, Nat.le_refl _, hQm, fun j hj hQj => hprev ⟨j, by omega, hQj⟩⟩

/-- **First-Crossing Minimality Theorem**:
    If a decidable threshold predicate `P` holds at step `n`, there exists an
    earliest crossing time `k ≤ n` before which `P` never held. -/
theorem exists_first_crossing {S : Type u} (step : S → S) (P : S → Prop) [DecidablePred P]
    (s₀ : S) (n : Nat) (hn : P (iterateStep step n s₀)) :
    ∃ k : Nat, k ≤ n ∧ P (iterateStep step k s₀) ∧
      ∀ j : Nat, j < k → ¬ P (iterateStep step j s₀) :=
  nat_exists_min (fun m => P (iterateStep step m s₀)) n ⟨n, Nat.le_refl n, hn⟩

/-- **Irreversible Upper Basin Trap**:
    Once a trajectory enters an absorbing upper threshold region `measure s ≥ θ`,
    it remains trapped there for all subsequent steps `k + m`. -/
theorem irreversible_upper_trap {S : Type u} (step : S → S) (measure : S → Int) (θ : Int)
    (habsorb : ∀ s, θ ≤ measure s → θ ≤ measure (step s))
    {s₀ : S} {k : Nat} (hcross : θ ≤ measure (iterateStep step k s₀)) (m : Nat) :
    θ ≤ measure (iterateStep step (m + k) s₀) := by
  rw [iterateStep_add]
  exact iterateStep_invariant habsorb hcross m

/-- **Irreversible Lower Basin Trap**:
    Once a trajectory falls into an absorbing lower threshold region `measure s ≤ θ`,
    it remains trapped there for all subsequent steps `k + m`. -/
theorem irreversible_lower_trap {S : Type u} (step : S → S) (measure : S → Int) (θ : Int)
    (habsorb : ∀ s, measure s ≤ θ → measure (step s) ≤ θ)
    {s₀ : S} {k : Nat} (hcross : measure (iterateStep step k s₀) ≤ θ) (m : Nat) :
    measure (iterateStep step (m + k) s₀) ≤ θ := by
  rw [iterateStep_add]
  exact iterateStep_invariant habsorb hcross m

/-- Formal dual-threshold **Irreversibility Hysteresis System**:
    Models civilizational phase transitions (e.g. cognitive lock-in, algorithmic Leviathan,
    fiscal collapse) where entering the locked regime triggers at `θ_enter`, while
    exiting requires reversing the order parameter all the way down to `θ_exit < θ_enter`. -/
structure HysteresisSystem (S : Type u) where
  step : S → S
  measure : S → Int
  locked : S → Bool
  θ_exit : Int
  θ_enter : Int
  gap_pos : θ_exit < θ_enter
  /-- Reaching `θ_enter` activates the locked phase on the next state (or immediately). -/
  enter_triggers : ∀ s, θ_enter ≤ measure s → locked (step s) = true
  /-- Once locked, the system remains locked unless `measure (step s) ≤ θ_exit`. -/
  lock_persists : ∀ s, locked s = true → θ_exit < measure (step s) → locked (step s) = true

namespace HysteresisSystem

/-- Hysteresis gap width `θ_enter - θ_exit > 0`. -/
def gap {S : Type u} (H : HysteresisSystem S) : Int := H.θ_enter - H.θ_exit

theorem gap_gt_zero {S : Type u} (H : HysteresisSystem S) : 0 < H.gap := by
  unfold gap
  have := H.gap_pos
  omega

/-- **Irreversibility Hysteresis Lock-In Theorem**:
    If a system triggers lock-in at step `k` (`measure ≥ θ_enter`), and for all subsequent
    steps `j ≥ 1` the order parameter stays above `θ_exit` (even if it falls back well
    below `θ_enter`!), the system remains permanently locked for every step `k + 1 + m`. -/
theorem hysteresis_lockin {S : Type u} (H : HysteresisSystem S) (s₀ : S) (k : Nat)
    (hcross : H.θ_enter ≤ H.measure (iterateStep H.step k s₀))
    (haboveExit : ∀ m : Nat, H.θ_exit < H.measure (iterateStep H.step (m + 2 + k) s₀)) :
    ∀ m : Nat, H.locked (iterateStep H.step (m + 1 + k) s₀) = true := by
  intro m
  induction m with
  | zero =>
      have h1 : 0 + 1 + k = k + 1 := by omega
      rw [h1, iterateStep_succ]
      exact H.enter_triggers _ hcross
  | succ m ih =>
      have hstepIdx : (m + 1) + 1 + k = (m + 1 + k) + 1 := by omega
      have hexitIdx : m + 2 + k = (m + 1 + k) + 1 := by omega
      rw [hstepIdx, iterateStep_succ]
      have hm := haboveExit m
      rw [hexitIdx, iterateStep_succ] at hm
      exact H.lock_persists _ ih hm

/-- **Hysteresis Recovery Barrier Theorem**:
    If a system was locked at state `s` (with `measure s ≥ θ_enter`) and recovers to
    unlocked at `step s`, the single-step negative reversal MUST exceed the hysteresis gap:
    `measure s - measure (step s) ≥ θ_enter - θ_exit > 0`. -/
theorem hysteresis_recovery_barrier {S : Type u} (H : HysteresisSystem S) {s : S}
    (hlocked : H.locked s = true) (hatEnter : H.θ_enter ≤ H.measure s)
    (hrecovered : H.locked (H.step s) = false) :
    H.gap ≤ H.measure s - H.measure (H.step s) := by
  have hleExit : H.measure (H.step s) ≤ H.θ_exit := by
    by_cases hle : H.measure (H.step s) ≤ H.θ_exit
    · exact hle
    · have hlt : H.θ_exit < H.measure (H.step s) := by omega
      have htrue := H.lock_persists s hlocked hlt
      rw [hrecovered] at htrue
      cases htrue
  unfold gap
  omega

end HysteresisSystem


/-! ============================================================================
    Section 6: Tripartite Civilizational Simplex (`Simplex3`: Old Human —
               Silicon AI — New Human)
    ============================================================================ -/

/-- The three civilizational agency poles in Dimension D7. -/
inductive Pole where
  | oldHuman   -- Unenhanced natural carbon-based humanity
  | siliconAI  -- Pure autonomous silicon-based AI agents
  | newHuman   -- Genetically/cognitively/BCI-enhanced post-human symbionts
  deriving DecidableEq, Repr, BEq

/-- Tripartite civilizational share simplex over `10000` basis points (`100%`):
    non-negative shares for Old Human, Silicon AI, and New Human summing to `10000`. -/
structure Simplex3 where
  oldHuman : Int
  siliconAI : Int
  newHuman : Int
  oldHuman_nonneg : 0 ≤ oldHuman
  siliconAI_nonneg : 0 ≤ siliconAI
  newHuman_nonneg : 0 ≤ newHuman
  sum_eq_scale : oldHuman + siliconAI + newHuman = bpsScale
  deriving DecidableEq, Repr

namespace Simplex3

theorem ext {x y : Simplex3}
    (h1 : x.oldHuman = y.oldHuman)
    (h2 : x.siliconAI = y.siliconAI)
    (h3 : x.newHuman = y.newHuman) : x = y := by
  cases x
  cases y
  simp only at h1 h2 h3
  subst h1
  subst h2
  subst h3
  rfl

/-- Share of a given civilizational pole in basis points. -/
def share (x : Simplex3) : Pole → Int
  | .oldHuman => x.oldHuman
  | .siliconAI => x.siliconAI
  | .newHuman => x.newHuman

/-- Combined share of the other two poles complementary to `p`. -/
def othersShare (x : Simplex3) : Pole → Int
  | .oldHuman => x.siliconAI + x.newHuman
  | .siliconAI => x.oldHuman + x.newHuman
  | .newHuman => x.oldHuman + x.siliconAI

/-- Pure Old Human baseline vertex `(10000, 0, 0)`. -/
def pureOldHuman : Simplex3 := ⟨10000, 0, 0, by decide, by decide, by decide, rfl⟩

/-- Pure Silicon AI hegemony vertex `(0, 10000, 0)`. -/
def pureSiliconAI : Simplex3 := ⟨0, 10000, 0, by decide, by decide, by decide, rfl⟩

/-- Pure New Human vertex `(0, 0, 10000)`. -/
def pureNewHuman : Simplex3 := ⟨0, 0, 10000, by decide, by decide, by decide, rfl⟩

/-- Balanced interior coexistence witness `(3334, 3333, 3333)`. -/
def balancedInterior : Simplex3 := ⟨3334, 3333, 3333, by decide, by decide, by decide, rfl⟩

-- Fundamental simplex conservation theorems
theorem share_nonneg (x : Simplex3) (p : Pole) : 0 ≤ x.share p := by
  cases p
  · exact x.oldHuman_nonneg
  · exact x.siliconAI_nonneg
  · exact x.newHuman_nonneg

theorem share_plus_others (x : Simplex3) (p : Pole) :
    x.share p + x.othersShare p = bpsScale := by
  have h := x.sum_eq_scale
  cases p <;> simp only [share, othersShare] <;> omega

theorem share_le_scale (x : Simplex3) (p : Pole) : x.share p ≤ bpsScale := by
  have h1 := x.oldHuman_nonneg
  have h2 := x.siliconAI_nonneg
  have h3 := x.newHuman_nonneg
  have hs := x.sum_eq_scale
  cases p <;> simp only [share] <;> omega

theorem oldHuman_le_scale (x : Simplex3) : x.oldHuman ≤ bpsScale := x.share_le_scale .oldHuman
theorem siliconAI_le_scale (x : Simplex3) : x.siliconAI ≤ bpsScale := x.share_le_scale .siliconAI
theorem newHuman_le_scale (x : Simplex3) : x.newHuman ≤ bpsScale := x.share_le_scale .newHuman

-- Majority Dominance & Strict Exclusion Conservation Theorems
/-- If Old Human share exceeds `5000` (50%), Silicon AI + New Human is strictly `< 5000`. -/
theorem oldHuman_gt_half_implies_others_lt_half (x : Simplex3) (h : bpsHalf < x.oldHuman) :
    x.siliconAI + x.newHuman < bpsHalf := by
  have hs := x.sum_eq_scale
  unfold bpsHalf bpsScale at *
  omega

/-- If Silicon AI share exceeds `5000` (50%), Old Human + New Human is strictly `< 5000`. -/
theorem siliconAI_gt_half_implies_others_lt_half (x : Simplex3) (h : bpsHalf < x.siliconAI) :
    x.oldHuman + x.newHuman < bpsHalf := by
  have hs := x.sum_eq_scale
  unfold bpsHalf bpsScale at *
  omega

/-- If New Human share exceeds `5000` (50%), Old Human + Silicon AI is strictly `< 5000`. -/
theorem newHuman_gt_half_implies_others_lt_half (x : Simplex3) (h : bpsHalf < x.newHuman) :
    x.oldHuman + x.siliconAI < bpsHalf := by
  have hs := x.sum_eq_scale
  unfold bpsHalf bpsScale at *
  omega

/-- Pole-generic majority theorem: any pole exceeding `5000` forces the sum of the
    remaining two poles to be strictly below `5000`. -/
theorem pole_gt_half_implies_others_lt_half (x : Simplex3) (p : Pole) (h : bpsHalf < x.share p) :
    x.othersShare p < bpsHalf := by
  have hs := x.share_plus_others p
  unfold bpsHalf bpsScale at *
  omega

/-- **Uniqueness of Strict Majority Hegemon**:
    At most one pole in the tripartite simplex can simultaneously exceed 50% (`5000 Bps`). -/
theorem strict_majority_unique (x : Simplex3) {p q : Pole}
    (hp : bpsHalf < x.share p) (hq : bpsHalf < x.share q) : p = q := by
  have h1 := x.oldHuman_nonneg
  have h2 := x.siliconAI_nonneg
  have h3 := x.newHuman_nonneg
  have hs := x.sum_eq_scale
  unfold bpsHalf bpsScale at *
  cases p <;> cases q <;> simp only [share] at hp hq <;> first | rfl | omega

-- Zero-Sum Shift & Displacement Conservation
/-- **Zero-Sum Conservation of Tripartite Shifts**:
    Across any transition `x → y`, net share changes across all three poles sum to `0`. -/
theorem delta_sum_zero (x y : Simplex3) :
    (y.oldHuman - x.oldHuman) + (y.siliconAI - x.siliconAI) + (y.newHuman - x.newHuman) = 0 := by
  have hx := x.sum_eq_scale
  have hy := y.sum_eq_scale
  omega

/-- Any strict gain by Silicon AI strictly reduces the combined share of Old + New Humans,
    hence strictly displaces at least one human pole. -/
theorem siliconAI_gain_displaces_humans {x y : Simplex3} (hgain : x.siliconAI < y.siliconAI) :
    y.oldHuman + y.newHuman < x.oldHuman + x.newHuman ∧
      (y.oldHuman < x.oldHuman ∨ y.newHuman < x.newHuman) := by
  have hx := x.sum_eq_scale
  have hy := y.sum_eq_scale
  omega

/-- Any combined expansion of Silicon AI + New Human strictly erodes Old Human share. -/
theorem nonOld_gain_erodes_oldHuman {x y : Simplex3}
    (hgain : x.siliconAI + x.newHuman < y.siliconAI + y.newHuman) :
    y.oldHuman < x.oldHuman := by
  have hx := x.sum_eq_scale
  have hy := y.sum_eq_scale
  omega

-- Concentration Index: Herfindahl-Hirschman Index (HHI) on `Simplex3`
/-- Unscaled HHI sum of squared shares `a² + b² + c²` (ranges in `[33_333_334, 100_000_000]`). -/
def hhiNum (x : Simplex3) : Int :=
  x.oldHuman * x.oldHuman + x.siliconAI * x.siliconAI + x.newHuman * x.newHuman

/-- Standard Herfindahl-Hirschman Index scaled to `[0, 10000]`: `⌊(a² + b² + c²) / 10000⌋`. -/
def hhi (x : Simplex3) : Int := x.hhiNum / bpsScale

/-- Exact Cauchy-Schwarz lower bound on `3 * hhiNum`: `3(a² + b² + c²) ≥ (a + b + c)² = 10⁸`. -/
theorem hhiNum_lower_bound (x : Simplex3) : 100000000 ≤ 3 * x.hhiNum := by
  have h1 := int_sq_nonneg (x.oldHuman - x.siliconAI)
  have h2 := int_sq_nonneg (x.siliconAI - x.newHuman)
  have h3 := int_sq_nonneg (x.newHuman - x.oldHuman)
  have hsum : x.oldHuman + x.siliconAI + x.newHuman = 10000 := x.sum_eq_scale
  have hid :
      3 * (x.oldHuman * x.oldHuman + x.siliconAI * x.siliconAI + x.newHuman * x.newHuman) =
      (x.oldHuman + x.siliconAI + x.newHuman) * (x.oldHuman + x.siliconAI + x.newHuman) +
      (x.oldHuman - x.siliconAI) * (x.oldHuman - x.siliconAI) +
      (x.siliconAI - x.newHuman) * (x.siliconAI - x.newHuman) +
      (x.newHuman - x.oldHuman) * (x.newHuman - x.oldHuman) := by
    grind
  rw [hsum] at hid
  unfold hhiNum
  omega

/-- Exact upper bound on `hhiNum`: `a² + b² + c² ≤ 10⁸` (attained at monopoly vertices). -/
theorem hhiNum_upper_bound (x : Simplex3) : x.hhiNum ≤ 100000000 := by
  have h12 : 0 ≤ x.oldHuman * x.siliconAI := Int.mul_nonneg x.oldHuman_nonneg x.siliconAI_nonneg
  have h23 : 0 ≤ x.siliconAI * x.newHuman := Int.mul_nonneg x.siliconAI_nonneg x.newHuman_nonneg
  have h31 : 0 ≤ x.newHuman * x.oldHuman := Int.mul_nonneg x.newHuman_nonneg x.oldHuman_nonneg
  have hsum : x.oldHuman + x.siliconAI + x.newHuman = 10000 := x.sum_eq_scale
  have hid :
      (x.oldHuman + x.siliconAI + x.newHuman) * (x.oldHuman + x.siliconAI + x.newHuman) =
      (x.oldHuman * x.oldHuman + x.siliconAI * x.siliconAI + x.newHuman * x.newHuman) +
      2 * (x.oldHuman * x.siliconAI + x.siliconAI * x.newHuman + x.newHuman * x.oldHuman) := by
    grind
  rw [hsum] at hid
  unfold hhiNum
  omega

/-- Scaled HHI on `Simplex3` always lies in `[3333, 10000]`. -/
theorem hhi_bounds (x : Simplex3) : 3333 ≤ x.hhi ∧ x.hhi ≤ 10000 := by
  have hlo := x.hhiNum_lower_bound
  have hup := x.hhiNum_upper_bound
  unfold hhi bpsScale
  omega

/-- Strict majority (`share p > 5000`) forces high concentration: `hhiNum > 37_500_000`
    and `hhi ≥ 3750`. -/
theorem majority_implies_high_hhi (x : Simplex3) (p : Pole) (h : bpsHalf < x.share p) :
    37500000 < x.hhiNum ∧ 3750 ≤ x.hhi := by
  have hsum : x.oldHuman + x.siliconAI + x.newHuman = 10000 := x.sum_eq_scale
  have hcore : ∀ a b c : Int, a + b + c = 10000 → 5000 < a →
      37500000 < a * a + b * b + c * c := by
    intro a b c habc ha
    have hbc : b + c = 10000 - a := by omega
    have hbcSq := int_sq_nonneg (b - c)
    have hdaSq := int_sq_nonneg (a - 5000)
    have hid1 : 2 * (b * b + c * c) = (b + c) * (b + c) + (b - c) * (b - c) := by grind
    rw [hbc] at hid1
    have hid2 : 2 * (a * a) + (10000 - a) * (10000 - a) =
        3 * ((a - 5000) * (a - 5000)) + 10000 * (a - 5000) + 75000000 := by grind
    omega
  have hnum : 37500000 < x.hhiNum := by
    unfold hhiNum bpsHalf at *
    cases p <;> simp only [share] at h
    · exact hcore x.oldHuman x.siliconAI x.newHuman hsum h
    · have := hcore x.siliconAI x.oldHuman x.newHuman (by omega) h; omega
    · have := hcore x.newHuman x.oldHuman x.siliconAI (by omega) h; omega
  constructor
  · exact hnum
  · unfold hhi bpsScale; omega

-- Sanctuary Coexistence Conditions (Dimension D7 Equilibrium Bounds)
/-- All three poles maintain at least share `floor` basis points. -/
def isCoexistent (floor : Int) (x : Simplex3) : Prop :=
  floor ≤ x.oldHuman ∧ floor ≤ x.siliconAI ∧ floor ≤ x.newHuman

/-- Feasibility ceiling for symmetric tripartite coexistence: `3 * floor ≤ 10000` (`floor ≤ 3333`). -/
theorem coexistent_floor_bound {floor : Int} {x : Simplex3} (h : x.isCoexistent floor) :
    3 * floor ≤ bpsScale ∧ floor ≤ 3333 := by
  have hs := x.sum_eq_scale
  rcases h with ⟨h1, h2, h3⟩
  unfold bpsScale at *
  omega

/-- Every pole in a `floor`-coexistent simplex is capped above by `10000 - 2 * floor`. -/
theorem coexistent_share_upper_bound {floor : Int} {x : Simplex3}
    (h : x.isCoexistent floor) (p : Pole) :
    x.share p ≤ bpsScale - 2 * floor := by
  have hs := x.sum_eq_scale
  rcases h with ⟨h1, h2, h3⟩
  cases p <;> simp only [share] <;> omega

/-- **Sanctuary Anti-Hegemony Lemma**:
    If every pole preserves at least 25% (`2500 Bps`), NO pole can achieve a strict
    majority (`> 5000 Bps`). -/
theorem coexistent_prevents_strict_majority {floor : Int} {x : Simplex3}
    (hfloor : 2500 ≤ floor) (h : x.isCoexistent floor) (p : Pole) :
    x.share p ≤ bpsHalf := by
  have hcap := coexistent_share_upper_bound h p
  unfold bpsHalf bpsScale at *
  omega

-- Conservative Transfers & Convex Closure of `Simplex3`
/-- Exact conservative share transfer `δ` from Old Human to Silicon AI. -/
def transferOldToAI (x : Simplex3) (δ : Int) (hδ : 0 ≤ δ) (hcap : δ ≤ x.oldHuman) : Simplex3 :=
  ⟨x.oldHuman - δ, x.siliconAI + δ, x.newHuman,
   by omega,
   by have := x.siliconAI_nonneg; omega,
   x.newHuman_nonneg,
   by have := x.sum_eq_scale; omega⟩

/-- Exact conservative share transfer `δ` from Old Human to New Human (cognitive enhancement flow). -/
def transferOldToNew (x : Simplex3) (δ : Int) (hδ : 0 ≤ δ) (hcap : δ ≤ x.oldHuman) : Simplex3 :=
  ⟨x.oldHuman - δ, x.siliconAI, x.newHuman + δ,
   by omega,
   x.siliconAI_nonneg,
   by have := x.newHuman_nonneg; omega,
   by have := x.sum_eq_scale; omega⟩

/-- Exact conservative share transfer `δ` from New Human to Silicon AI. -/
def transferNewToAI (x : Simplex3) (δ : Int) (hδ : 0 ≤ δ) (hcap : δ ≤ x.newHuman) : Simplex3 :=
  ⟨x.oldHuman, x.siliconAI + δ, x.newHuman - δ,
   x.oldHuman_nonneg,
   by have := x.siliconAI_nonneg; omega,
   by omega,
   by have := x.sum_eq_scale; omega⟩

/-- Exact convex mixture of two tripartite states on `Simplex3`, allocating any 1–2 Bps
    integer floor remainder to `newHuman` so `sum_eq_scale = 10000` holds exactly. -/
def convex (w : Bps) (hw : w.isUnit) (x y : Simplex3) : Simplex3 :=
  let o := (w.val * x.oldHuman + (bpsScale - w.val) * y.oldHuman) / bpsScale
  let s := (w.val * x.siliconAI + (bpsScale - w.val) * y.siliconAI) / bpsScale
  ⟨o, s, bpsScale - o - s,
   by
     have hwc : 0 ≤ bpsScale - w.val := by unfold Bps.isUnit bpsScale at *; omega
     exact int_ediv_nonneg_of_pos
       (Int.add_nonneg (Int.mul_nonneg hw.1 x.oldHuman_nonneg) (Int.mul_nonneg hwc y.oldHuman_nonneg))
       (by decide : (0 : Int) < bpsScale),
   by
     have hwc : 0 ≤ bpsScale - w.val := by unfold Bps.isUnit bpsScale at *; omega
     exact int_ediv_nonneg_of_pos
       (Int.add_nonneg (Int.mul_nonneg hw.1 x.siliconAI_nonneg) (Int.mul_nonneg hwc y.siliconAI_nonneg))
       (by decide : (0 : Int) < bpsScale),
   by
     have hwc : 0 ≤ bpsScale - w.val := by unfold Bps.isUnit bpsScale at *; omega
     have hpos : (0 : Int) < bpsScale := by decide
     have hxsum := x.sum_eq_scale
     have hysum := y.sum_eq_scale
     have hxle : x.oldHuman + x.siliconAI ≤ bpsScale := by have := x.newHuman_nonneg; omega
     have hyle : y.oldHuman + y.siliconAI ≤ bpsScale := by have := y.newHuman_nonneg; omega
     have hA : bpsScale * o + (w.val * x.oldHuman + (bpsScale - w.val) * y.oldHuman) % bpsScale =
         w.val * x.oldHuman + (bpsScale - w.val) * y.oldHuman :=
       Int.mul_ediv_add_emod (w.val * x.oldHuman + (bpsScale - w.val) * y.oldHuman) bpsScale
     have hB : bpsScale * s + (w.val * x.siliconAI + (bpsScale - w.val) * y.siliconAI) % bpsScale =
         w.val * x.siliconAI + (bpsScale - w.val) * y.siliconAI :=
       Int.mul_ediv_add_emod (w.val * x.siliconAI + (bpsScale - w.val) * y.siliconAI) bpsScale
     have hAm := Int.emod_nonneg (w.val * x.oldHuman + (bpsScale - w.val) * y.oldHuman) (Int.ne_of_gt hpos)
     have hBm := Int.emod_nonneg (w.val * x.siliconAI + (bpsScale - w.val) * y.siliconAI) (Int.ne_of_gt hpos)
     have hsumNum :
         (w.val * x.oldHuman + (bpsScale - w.val) * y.oldHuman) +
         (w.val * x.siliconAI + (bpsScale - w.val) * y.siliconAI) ≤ bpsScale * bpsScale := by
       have h1 : w.val * (x.oldHuman + x.siliconAI) ≤ w.val * bpsScale :=
         Int.mul_le_mul_of_nonneg_left hxle hw.1
       have h2 : (bpsScale - w.val) * (y.oldHuman + y.siliconAI) ≤ (bpsScale - w.val) * bpsScale :=
         Int.mul_le_mul_of_nonneg_left hyle hwc
       have hid :
           (w.val * x.oldHuman + (bpsScale - w.val) * y.oldHuman) +
           (w.val * x.siliconAI + (bpsScale - w.val) * y.siliconAI) =
           w.val * (x.oldHuman + x.siliconAI) + (bpsScale - w.val) * (y.oldHuman + y.siliconAI) := by
         grind
       have hid2 : w.val * bpsScale + (bpsScale - w.val) * bpsScale = bpsScale * bpsScale := by
         grind
       omega
     change 0 ≤ bpsScale - o - s
     have hmul : bpsScale * (o + s) ≤ bpsScale * bpsScale := by
       have : bpsScale * (o + s) = bpsScale * o + bpsScale * s := Int.mul_add bpsScale o s
       omega
     have hos : o + s ≤ bpsScale := by
       by_cases hle : o + s ≤ bpsScale
       · exact hle
       · have hgt : bpsScale + 1 ≤ o + s := by omega
         have hcontra : bpsScale * (bpsScale + 1) ≤ bpsScale * (o + s) :=
           Int.mul_le_mul_of_nonneg_left hgt (Int.le_of_lt hpos)
         unfold bpsScale at *
         omega
     omega,
   by omega⟩

end Simplex3

/-- Credible interval box `[P20, P80]` simultaneously bounding all three poles of `Simplex3`. -/
structure Simplex3Box where
  oldHuman : Interval
  siliconAI : Interval
  newHuman : Interval
  deriving DecidableEq, Repr

namespace Simplex3Box

/-- Membership of a tripartite state inside a credible interval box. -/
def contains (B : Simplex3Box) (x : Simplex3) : Prop :=
  B.oldHuman.contains x.oldHuman ∧
  B.siliconAI.contains x.siliconAI ∧
  B.newHuman.contains x.newHuman

/-- Feasibility criterion: any inhabited `Simplex3Box` must bracket `10000` with its endpoint sums. -/
theorem feasible_of_mem {B : Simplex3Box} {x : Simplex3} (hx : B.contains x) :
    B.oldHuman.lo + B.siliconAI.lo + B.newHuman.lo ≤ bpsScale ∧
      bpsScale ≤ B.oldHuman.hi + B.siliconAI.hi + B.newHuman.hi := by
  rcases hx with ⟨⟨h1l, h1h⟩, ⟨h2l, h2h⟩, ⟨h3l, h3h⟩⟩
  have hs := x.sum_eq_scale
  omega

/-- If the lower credible bound (`P20`) of a pole exceeds `5000`, every state in the box
    forces the other two poles to sum strictly below `5000`. -/
theorem p20_majority_excludes_others {B : Simplex3Box} {x : Simplex3}
    (hx : B.contains x) (hP20 : bpsHalf < B.siliconAI.lo) :
    x.oldHuman + x.newHuman < bpsHalf :=
  x.siliconAI_gt_half_implies_others_lt_half (Int.lt_of_lt_of_le hP20 hx.2.1.1)

end Simplex3Box

end FutureHistory
