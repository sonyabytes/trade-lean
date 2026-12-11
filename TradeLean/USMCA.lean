import TradeLean.Basic

/-!
# USMCA / CUSMA (US–Mexico–Canada), Chapter 4: Rules of Origin

Source: https://ustr.gov/sites/default/files/files/agreements/FTA/USMCA/Text/04%20Rules%20of%20Origin.pdf

Scope: only the *general* regional value content (RVC) test of Article 4.5 and the
de minimis rule of Article 4.12. Product-specific rules (tariff shift, autos at 75%,
textiles) are not modelled yet.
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

/-- Art. 4.5, transaction value method: `(TV − VNM) / TV × 100 ≥ 60`. -/
abbrev QualifiesTV (g : Good) : Prop := AtLeastPct 60 (g.tv - g.vnm) g.tv

/-- Art. 4.5, net cost method: `(NC − VNM) / NC × 100 ≥ 50`. -/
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

end TradeLean.USMCA
