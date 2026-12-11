import TradeLean.UnitedStates.All

/-!
# Facts about US trade agreements

Checked by Lean against the generated records in `TradeLean/UnitedStates/`. If the
data changes, the affected theorem stops compiling and flags the change for review.
-/
namespace TradeLean.UnitedStates.Instruments

/-- Instruments currently binding the United States (in force or provisionally applied). -/
def active : List Instrument := all.filter (·.status.isActive)

/-- `p` holds for every active instrument that records `key`. -/
def allRecorded (key : String) (p : Int → Bool) : Bool :=
  active.all fun i => (i.value? key).all p

/-! ## Size of the map -/

/-- 533 instruments mapped, including signed, terminated and superseded ones. -/
theorem instrument_count : all.length = 533 := by decide +kernel

theorem active_count : active.length = 443 := by decide +kernel

/-! ## Investment protection -/

/-- Unlike Canada and Mexico, US cooling-off periods vary: 6 months in most
agreements, 3 months in several 1990s BITs, and one year in the Turkey BIT. -/
theorem isds_cooling_off_values :
    allRecorded "isds.cooling_off_months" (fun v => v == 3 || v == 6 || v == 12) = true := by
  decide +kernel

/-- The BITs that let an investor arbitrate after only 3 months. -/
theorem isds_cooling_off_three_months :
    (active.filter (·.value? "isds.cooling_off_months" == some 3)).map (·.id) =
      ["us-albania-bit", "us-azerbaijan-bit", "us-croatia-bit", "us-georgia-bit",
       "us-honduras-bit", "us-jordan-bit", "us-trinidad-tobago-bit"] := by decide +kernel

/-- The Turkey BIT is the only one with a full year's wait. -/
theorem isds_cooling_off_one_year :
    (active.filter (·.value? "isds.cooling_off_months" == some 12)).map (·.id) =
      ["us-turkey-bit"] := by decide +kernel

/-- US investment treaties protect existing investments for 10 years after termination. -/
theorem investment_survival_ten :
    (active.filter (·.category == .investment)).all
      (fun i => (i.value? "term.survival_years").all (· == 10)) = true := by decide +kernel

/-- The Australia FTA is the only US FTA in force without investor–state arbitration. -/
theorem fta_without_isds :
    ((active.filter (·.category == .fta)).filter
      (·.value? "isds.available" == some 0)).map (·.id) = ["us-au-fta"] := by decide +kernel

/-! ## Rules of origin -/

/-- Every US FTA that records a general de minimis allowance sets it at 10%. -/
theorem de_minimis_ten :
    allRecorded "origin.de_minimis_percent" (· == 10) = true := by decide +kernel

/-! ## WTO baselines -/

theorem trips_terms :
    («wto-trips».value? "ip.patent_term_years",
     «wto-trips».value? "ip.copyright_term_years",
     «wto-trips».value? "ip.industrial_design_term_years",
     «wto-trips».value? "ip.trademark_renewal_years") =
      (some 20, some 50, some 10, some 7) := by decide +kernel

/-- USMCA consultations run 75 days before a panel (Art. 31.6.1(b)); WTO, 60 (DSU Art. 4.7). -/
theorem usmca_consults_longer_than_wto :
    (usmca.value? "dispute.consultation_days",
     «wto-dsu».value? "dispute.consultation_days") = (some 75, some 60) := by decide +kernel

end TradeLean.UnitedStates.Instruments
