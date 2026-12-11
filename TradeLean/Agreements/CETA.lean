import TradeLean.Core.Agreement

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

/-- Registry record. -/
def agreement : Agreement where
  id := "ceta"
  shortName := "CETA"
  name := "Comprehensive Economic and Trade Agreement"
  parties := [.canada, .europeanUnion]
  inForce := "2017-09-21"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/ceta-aecg/text-texte/P1.aspx?lang=eng"
  originChapter := "Protocol on rules of origin and origin procedures; product-specific rules in Annex 5"
  valueTests := [
    .vt .maxNOM .exWorks "Annex 5, Introductory Notes para. 8",
    .vt .maxNOM .netCost "Art. 17"]
  deMinimis := some { percent := 10, base := .exWorks, article := "Art. 6" }
  textileDeMinimis := some { percent := 10, base := .weight, article := "Annex 1" }
  cumulation := .full
  cumulationArticle := "Art. 3"

end TradeLean.CETA
