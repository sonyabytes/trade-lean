import TradeLean.Core.Agreement

/-!
# USMCA / CUSMA (US–Mexico–Canada), Chapter 4: Rules of Origin

Source: https://ustr.gov/sites/default/files/files/agreements/FTA/USMCA/Text/04%20Rules%20of%20Origin.pdf

Scope: the regional value content (RVC) formulas of Article 4.5 and the de minimis
rule of Article 4.12. Article 4.5 defines the formulas; the thresholds come from the
product-specific rules in Annex 4-B, most of which use 60% (transaction value) or
50% (net cost). Those two values are used below. Autos (75%) and textiles are not
modelled yet.
-/
namespace TradeLean.USMCA

/-- Cost data for one good. -/
structure Good where
  /-- Transaction value of the good. -/
  tv  : Nat
  /-- Net cost of the good. -/
  nc  : Nat
  /-- Value of non-originating materials. -/
  vnm : Nat
  deriving Repr

/-- Art. 4.5 transaction value method at the common 60% threshold. -/
abbrev QualifiesTV (g : Good) : Prop := AtLeastPct 60 (g.tv - g.vnm) g.tv

/-- Art. 4.5 net cost method at the common 50% threshold. -/
abbrev QualifiesNC (g : Good) : Prop := AtLeastPct 50 (g.nc - g.vnm) g.nc

/-- Where the rule allows either method, the exporter may pick. -/
abbrev QualifiesRVC (g : Good) : Prop := QualifiesTV g ∨ QualifiesNC g

/-- Art. 4.12: non-originating materials that fail the tariff shift are
at most 10% of the transaction value. -/
abbrev DeMinimis (failingVnm : Nat) (g : Good) : Prop := AtMostPct 10 failingVnm g.tv

/-- "RVC ≥ 60%" is the same as "non-originating content ≤ 40%". -/
theorem qualifiesTV_iff_vnm_le_40 (g : Good) (h : g.vnm ≤ g.tv) :
    QualifiesTV g ↔ AtMostPct 40 g.vnm g.tv := by
  simp only [QualifiesTV, AtLeastPct, AtMostPct]
  omega

/-- Buying cheaper non-originating inputs never loses origin status. -/
theorem qualifiesTV_of_cheaper_inputs (g : Good) (v : Nat)
    (hv : v ≤ g.vnm) (hle : g.vnm ≤ g.tv) (hq : QualifiesTV g) :
    QualifiesTV { g with vnm := v } := by
  simp only [QualifiesTV, AtLeastPct] at *
  omega

/-- Registry record. Shared by Canada's and the United States' agreement lists. -/
def agreement : Agreement where
  id := "usmca"
  shortName := "USMCA"
  name := "Agreement between the United States of America, the United Mexican States, and Canada"
  parties := [.unitedStates, .mexico, .canada]
  inForce := "2020-07-01"
  textUrl := "https://ustr.gov/sites/default/files/files/agreements/FTA/USMCA/Text/04%20Rules%20of%20Origin.pdf"
  originChapter := "Chapter 4 (Rules of Origin); product-specific rules in Annex 4-B"
  valueTests := [
    .vt .buildDown .transactionValue "Art. 4.5.2",
    .vt .netCost .netCost "Art. 4.5.3"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 4.12" }
  cumulation := .full
  cumulationArticle := "Art. 4.11"

end TradeLean.USMCA
