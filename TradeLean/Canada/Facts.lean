import TradeLean.Canada.All

/-!
# Facts about Canada's trade agreements

Checked by Lean against the generated records in `TradeLean/Canada/`. If the data
changes, the affected theorem stops compiling and flags the change for review.
-/
namespace TradeLean.Canada.Instruments

/-- Instruments currently binding Canada (in force or provisionally applied). -/
def active : List Instrument := all.filter (·.status.isActive)

/-- `p` holds for every active instrument that records `key`. -/
def allRecorded (key : String) (p : Int → Bool) : Bool :=
  active.all fun i => (i.value? key).all p

/-! ## Size of the map -/

/-- 225 instruments mapped, including signed, terminated and superseded ones. -/
theorem instrument_count : all.length = 225 := by decide +kernel

theorem active_count : active.length = 183 := by decide +kernel

/-! ## Investment protection -/

/-- Every Canadian agreement that sets an investor–state cooling-off period sets it
at 6 months: an investor must wait half a year before starting arbitration. -/
theorem isds_cooling_off_always_six :
    allRecorded "isds.cooling_off_months" (· == 6) = true := by decide +kernel

/-- After termination, Canada's investment protections survive at least 10 years. -/
theorem survival_at_least_ten :
    allRecorded "term.survival_years" (· ≥ 10) = true := by decide +kernel

/-- Agreements in force that explicitly have no investor–state dispute settlement
for Canada. -/
theorem without_isds :
    (active.filter (·.value? "isds.available" == some 0)).map (·.id) =
      ["ca-jo-fta", "ca-uk-tca", "cusma", "wwtg-certification-mou-2011"] := by decide +kernel

/-! ## WTO baselines -/

/-- TRIPS minimum terms: patents 20 years (Art. 33), copyright 50 years (Art. 12),
industrial designs 10 years (Art. 26.3), trademark renewals 7 years (Art. 18). -/
theorem trips_terms :
    («wto-trips».value? "ip.patent_term_years",
     «wto-trips».value? "ip.copyright_term_years",
     «wto-trips».value? "ip.industrial_design_term_years",
     «wto-trips».value? "ip.trademark_renewal_years") =
      (some 20, some 50, some 10, some 7) := by decide +kernel

/-- Before a panel can be requested, CUSMA makes Canada consult for 75 days
(Art. 31.6.1(b)); the WTO only for 60 (DSU Art. 4.7). -/
theorem cusma_consults_longer_than_wto :
    (cusma.value? "dispute.consultation_days",
     «wto-dsu».value? "dispute.consultation_days") = (some 75, some 60) := by decide +kernel

/-- Canada's WTO procurement thresholds for federal entities, in SDR:
130,000 for goods and services, 5,000,000 for construction. -/
theorem gpa_central_thresholds :
    («wto-gpa-2012».value? "procurement.threshold.goods_central",
     «wto-gpa-2012».value? "procurement.threshold.services_central",
     «wto-gpa-2012».value? "procurement.threshold.construction_central") =
      (some 130000, some 130000, some 5000000) := by decide +kernel

end TradeLean.Canada.Instruments
