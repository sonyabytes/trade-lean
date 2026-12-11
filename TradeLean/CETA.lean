import TradeLean.Basic

/-!
# CETA (EU–Canada), Protocol on Rules of Origin

Source: https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/ceta-aecg/text-texte/P1.aspx?lang=eng

CETA states most value rules as "MaxNOM p% (EXW)": non-originating materials may be
at most p% of the ex-works price. The percentage differs per HS heading, so it is a
parameter here. Article 6 adds a 10% tolerance.
-/
namespace TradeLean.CETA

/-- Cost data for one good. -/
structure Good where
  /-- Ex-works price. -/
  exw : Nat
  /-- Value of non-originating materials. -/
  vnm : Nat
  deriving Repr

/-- Product-specific rule "MaxNOM p% (EXW)". -/
abbrev QualifiesMaxNOM (p : Nat) (g : Good) : Prop := AtMostPct p g.vnm g.exw

/-- Art. 6 tolerance: materials that fail the rule are at most 10% of the ex-works price. -/
abbrev Tolerance (failingVnm : Nat) (g : Good) : Prop := AtMostPct 10 failingVnm g.exw

/-- A stricter threshold implies every looser one. -/
theorem maxNOM_mono {p q : Nat} (hpq : p ≤ q) (g : Good) :
    QualifiesMaxNOM p g → QualifiesMaxNOM q g := by
  exact fun h => Nat.le_trans h (Nat.mul_le_mul_right _ hpq)

end TradeLean.CETA
