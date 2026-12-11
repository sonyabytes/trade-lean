import TradeLean.Core.Basic

/-!
# Value tests shared by every agreement

Most free trade agreements decide "is this good originating?" with one of a few
value formulas. Each agreement picks which ones it allows and at what threshold.
This file defines the formulas once, so agreements only have to supply data.
-/
namespace TradeLean

/-- What a percentage is measured against. -/
inductive PriceBase where
  | transactionValue
  | adjustedValue
  | exWorks
  | netCost
  | totalCost
  | appraisedValue
  | weight
  deriving Repr, DecidableEq

/-- How a value test is computed. -/
inductive ValueMethodKind where
  /-- `(V − VNM) / V ≥ t`: everything that isn't foreign counts. -/
  | buildDown
  /-- `VOM / V ≥ t`: only originating materials count. -/
  | buildUp
  /-- `(NC − VNM) / NC ≥ t`, computed on net cost. -/
  | netCost
  /-- `(V − FVNM) / V ≥ t`: only listed foreign materials count against the good. -/
  | focusedValue
  /-- `VNM / V ≤ t`: cap on foreign materials (EU-style "MaxNOM"). -/
  | maxNOM
  /-- `(local materials + direct processing) / V ≥ t` (older US FTAs, e.g. Israel). -/
  | localContentPlusProcessing
  deriving Repr, DecidableEq

/-- Cost facts for one good, in cents, all on the same price base. -/
structure Costs where
  /-- Price of the good on the agreement's base (`V`). -/
  value : Nat
  /-- Value of non-originating materials (`VNM`). -/
  vnm : Nat
  /-- Value of originating materials (`VOM`). -/
  vom : Nat := 0
  /-- Value of the non-originating materials the focused-value rule lists (`FVNM`). -/
  fvnm : Nat := 0
  /-- Direct costs of processing done in the territory. -/
  processing : Nat := 0
  deriving Repr, DecidableEq

/-- Whether `c` meets threshold `t` under method `k`. For `netCost`, put the net cost
in `value`. -/
def ValueMethodKind.passes : ValueMethodKind → Nat → Costs → Prop
  | .buildDown, t, c => AtLeastPct t (c.value - c.vnm) c.value
  | .buildUp, t, c => AtLeastPct t c.vom c.value
  | .netCost, t, c => AtLeastPct t (c.value - c.vnm) c.value
  | .focusedValue, t, c => AtLeastPct t (c.value - c.fvnm) c.value
  | .maxNOM, t, c => AtMostPct t c.vnm c.value
  | .localContentPlusProcessing, t, c => AtLeastPct t (c.vom + c.processing) c.value

instance (k : ValueMethodKind) (t : Nat) (c : Costs) : Decidable (k.passes t c) := by
  cases k <;> unfold ValueMethodKind.passes <;> infer_instance

/-- A de minimis (tolerance) rule: foreign materials that fail the main rule are
ignored if they total at most `percent` of the price. -/
def deMinimisHolds (percent : Nat) (failingVnm value : Nat) : Prop :=
  AtMostPct percent failingVnm value

instance (p f v : Nat) : Decidable (deMinimisHolds p f v) := by
  unfold deMinimisHolds; infer_instance

/-! ## Facts that hold for every agreement -/

/-- A build-down test at `t`% is the same as a MaxNOM cap at `(100 − t)`%.
This is why US-style and EU-style rules can be compared at all. -/
theorem buildDown_iff_maxNOM (t : Nat) (c : Costs) (ht : t ≤ 100) (hc : c.vnm ≤ c.value) :
    ValueMethodKind.buildDown.passes t c ↔ ValueMethodKind.maxNOM.passes (100 - t) c := by
  simp only [ValueMethodKind.passes, AtLeastPct, AtMostPct]
  have h1 : 100 * (c.value - c.vnm) = 100 * c.value - 100 * c.vnm := Nat.mul_sub _ _ _
  have h2 : (100 - t) * c.value = 100 * c.value - t * c.value := Nat.sub_mul _ _ _
  have h3 : t * c.value ≤ 100 * c.value := Nat.mul_le_mul_right _ ht
  have h4 : 100 * c.vnm ≤ 100 * c.value := Nat.mul_le_mul_left _ hc
  omega

/-- Raising the threshold of a "≥ t" test only ever makes it harder to pass. -/
theorem buildDown_antitone {s t : Nat} (hst : s ≤ t) (c : Costs) :
    ValueMethodKind.buildDown.passes t c → ValueMethodKind.buildDown.passes s c := by
  simp only [ValueMethodKind.passes, AtLeastPct]
  exact fun h => Nat.le_trans (Nat.mul_le_mul_right _ hst) h

/-- A larger de minimis allowance accepts everything a smaller one does. -/
theorem deMinimis_mono {p q : Nat} (hpq : p ≤ q) (f v : Nat) :
    deMinimisHolds p f v → deMinimisHolds q f v := by
  unfold deMinimisHolds AtMostPct
  exact fun h => Nat.le_trans h (Nat.mul_le_mul_right _ hpq)

/-- Build-up never credits more than build-down: if originating materials alone
reach `t`%, then "everything except foreign materials" does too. -/
theorem buildUp_implies_buildDown (t : Nat) (c : Costs) (h : c.vom + c.vnm ≤ c.value) :
    ValueMethodKind.buildUp.passes t c → ValueMethodKind.buildDown.passes t c := by
  simp only [ValueMethodKind.passes, AtLeastPct]
  omega

end TradeLean
