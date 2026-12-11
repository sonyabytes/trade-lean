import TradeLean.Canada.Facts
import TradeLean.Mexico.Facts
import TradeLean.UnitedStates.Facts

/-!
# Cross-country checks

Each country was mapped by a separate research run that read the texts on its own.
Where two runs record the same shared agreement, Lean checks that they agree.
-/
namespace TradeLean.CrossCountry

open TradeLean in
/-- The value of `key` in one instrument, as recorded by each country's run. -/
def same (key : String) (a b c : Instrument) : Bool :=
  a.value? key == b.value? key && b.value? key == c.value? key && (a.value? key).isSome

/-- All three runs read the same 75-day USMCA consultation period. -/
theorem usmca_consultation_agrees :
    same "dispute.consultation_days"
      Canada.Instruments.cusma Mexico.Instruments.«mx-usmca» UnitedStates.Instruments.usmca
      = true := by decide +kernel

/-- All three runs read the same TRIPS minimum terms. -/
theorem trips_agrees :
    ["ip.patent_term_years", "ip.copyright_term_years",
     "ip.industrial_design_term_years", "ip.trademark_renewal_years"].all (fun k =>
      same k Canada.Instruments.«wto-trips» Mexico.Instruments.«mx-wto-trips»
        UnitedStates.Instruments.«wto-trips») = true := by decide +kernel

/-- All three runs read the same 60-day WTO consultation period (DSU Art. 4.7). -/
theorem dsu_consultation_agrees :
    same "dispute.consultation_days"
      Canada.Instruments.«wto-dsu» Mexico.Instruments.«mx-wto-dsu»
      UnitedStates.Instruments.«wto-dsu» = true := by decide +kernel

end TradeLean.CrossCountry
