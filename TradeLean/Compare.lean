import TradeLean.Agreements.USMCA
import TradeLean.Agreements.CETA

/-!
# Canada sits in both agreements

A Canadian exporter can ship the same good to the US (USMCA) or the EU (CETA).
These theorems compare the two rule sets, using CETA's "MaxNOM 50% (EXW)" as the
example threshold and assuming the ex-works price equals the transaction value.
-/
namespace TradeLean.Compare

/-- Reading the same costs under CETA. -/
def toCETA (g : USMCA.Good) : CETA.Good := { exw := g.tv, vnm := g.vnm }

/-- Passing USMCA's 60% RVC test always passes a CETA MaxNOM 50% rule. -/
theorem usmcaTV_implies_ceta50 (g : USMCA.Good) (h : g.vnm ≤ g.tv) :
    USMCA.QualifiesTV g → CETA.QualifiesMaxNOM 50 (toCETA g) := by
  simp only [USMCA.QualifiesTV, CETA.QualifiesMaxNOM, AtLeastPct, AtMostPct, toCETA]
  omega

/-- A $100 widget with $45 of non-originating parts and $85 net cost. -/
def widget : USMCA.Good := { tv := 100_00, nc := 85_00, vnm := 45_00 }

/-- Under USMCA it fails both methods (RVC 55% by TV, ~47% by net cost)… -/
theorem widget_fails_usmca : ¬ USMCA.QualifiesRVC widget := by decide

/-- …but under CETA it qualifies (45% ≤ 50%). -/
theorem widget_passes_ceta : CETA.QualifiesMaxNOM 50 (toCETA widget) := by decide

/-- So the implication does not run the other way. -/
theorem ceta50_not_implies_usmca :
    ¬ ∀ g : USMCA.Good, CETA.QualifiesMaxNOM 50 (toCETA g) → USMCA.QualifiesRVC g :=
  fun h => widget_fails_usmca (h widget widget_passes_ceta)

end TradeLean.Compare
