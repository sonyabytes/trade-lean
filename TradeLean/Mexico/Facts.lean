import TradeLean.Mexico.All

/-!
# Facts about Mexico's trade agreements

Checked by Lean against the generated records in `TradeLean/Mexico/`. If the data
changes, the affected theorem stops compiling and flags the change for review.
-/
namespace TradeLean.Mexico.Instruments

/-- Instruments currently binding Mexico (in force or provisionally applied). -/
def active : List Instrument := all.filter (·.status.isActive)

/-- `p` holds for every active instrument that records `key`. -/
def allRecorded (key : String) (p : Int → Bool) : Bool :=
  active.all fun i => (i.value? key).all p

/-! ## Size of the map -/

/-- 186 instruments mapped, including signed, terminated and superseded ones. -/
theorem instrument_count : all.length = 186 := by decide +kernel

theorem active_count : active.length = 113 := by decide +kernel

/-! ## Investment protection -/

/-- Every Mexican agreement that sets an investor–state cooling-off period sets it
at 6 months, the same as Canada. -/
theorem isds_cooling_off_always_six :
    allRecorded "isds.cooling_off_months" (· == 6) = true := by decide +kernel

/-- Investors lose the right to arbitrate 3 or 4 years after they learn of the breach. -/
theorem isds_limitation_three_or_four :
    allRecorded "isds.limitation_years" (fun v => v == 3 || v == 4) = true := by decide +kernel

/-- Mexico's investment treaties (APPRIs) protect existing investments for at
least 10 years after termination. -/
theorem investment_survival_at_least_ten :
    (active.filter (·.category == .investment)).all
      (fun i => (i.value? "term.survival_years").all (· ≥ 10)) = true := by decide +kernel

/-- Instruments in force that explicitly have no investor–state dispute settlement.
The 2015 Brazil agreement (ACFI) uses state-to-state dispute settlement instead. -/
theorem without_isds :
    (active.filter (·.value? "isds.available" == some 0)).map (·.id) =
      ["mx-eu-global", "mx-br-acfi-2015", "mx-nz-tifa-1994",
       "mx-oecd-capital-movements-code"] := by decide +kernel

/-! ## Rules of origin -/

/-- Mexico's de minimis allowances for non-originating materials range from 7% to 10%. -/
theorem de_minimis_seven_to_ten :
    allRecorded "origin.de_minimis_percent" (fun v => 7 ≤ v && v ≤ 10) = true := by
  decide +kernel

/-! ## WTO baselines -/

/-- TRIPS minimum terms, recorded independently from Mexico's run, match Canada's:
patents 20, copyright 50, industrial designs 10, trademark renewals 7 years. -/
theorem trips_terms :
    («mx-wto-trips».value? "ip.patent_term_years",
     «mx-wto-trips».value? "ip.copyright_term_years",
     «mx-wto-trips».value? "ip.industrial_design_term_years",
     «mx-wto-trips».value? "ip.trademark_renewal_years") =
      (some 20, some 50, some 10, some 7) := by decide +kernel

/-- Under the T-MEC (USMCA), Mexico consults for 75 days before a panel can be
requested (Art. 31.6.1(b)); under the WTO, 60 days (DSU Art. 4.7). -/
theorem tmec_consults_longer_than_wto :
    («mx-usmca».value? "dispute.consultation_days",
     «mx-wto-dsu».value? "dispute.consultation_days") = (some 75, some 60) := by decide +kernel

end TradeLean.Mexico.Instruments
