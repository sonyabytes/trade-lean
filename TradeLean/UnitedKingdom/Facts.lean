import TradeLean.UnitedKingdom.All

/-!
# Facts about the United Kingdom's trade instruments

Since leaving the EU the UK makes its own trade agreements. This map covers its
post-Brexit FTAs (including the agreement with the EU and the rollover agreements),
its bilateral investment treaties (BITs), its own WTO membership, and the Common
Frameworks agreed between the UK government and the devolved governments.

Checked by Lean against the generated records in `TradeLean/UnitedKingdom/`.
-/
namespace TradeLean.UnitedKingdom.Instruments

/-- Instruments currently binding the UK (in force or provisionally applied). -/
def active : List Instrument := all.filter (·.status.isActive)

/-- The UK's investment treaties currently in force. -/
def bits : List Instrument := active.filter (·.category == .investment)

/-- The UK's free trade agreements currently applied. -/
def ftas : List Instrument := active.filter (·.category == .fta)

/-- `p` holds for every active instrument that records `key`. -/
def allRecorded (key : String) (p : Int → Bool) : Bool :=
  active.all fun i => (i.value? key).all p

/-! ## Size of the map -/

theorem instrument_count : all.length = 313 := by decide +kernel
theorem active_count : active.length = 256 := by decide +kernel
theorem bits_in_force : bits.length = 80 := by decide +kernel
theorem ftas_applied : ftas.length = 43 := by decide +kernel

/-! ## The agreement with the EU -/

/-- The EU–UK Trade and Cooperation Agreement has been fully in force since
1 May 2021. Either side can end it on 12 months' notice, and dispute consultations
last 30 days. -/
theorem tca_terms :
    («uk-eu-tca».status, «uk-eu-tca».inForce,
     «uk-eu-tca».value? "term.withdrawal_notice_months",
     «uk-eu-tca».value? "dispute.consultation_days") =
      (.inForce, some "2021-05-01", some 12, some 30) := by decide +kernel

/-- Every UK FTA that records a consultation period sets it at 30, 45 or 60 days. -/
theorem fta_consultation_days :
    ftas.all (fun i => (i.value? "dispute.consultation_days").all
      (fun v => v == 30 || v == 45 || v == 60)) = true := by decide +kernel

/-! ## Investment protection -/

/-- UK BITs make investors wait 3 months before arbitration in 58 treaties. That is
half the 6 months that US, German and French treaties usually require. The other
recorded waits are 4, 6 and 12 months. -/
theorem isds_cooling_off :
    allRecorded "isds.cooling_off_months"
      (fun v => v == 3 || v == 4 || v == 6 || v == 12) = true ∧
    (bits.filter (·.value? "isds.cooling_off_months" == some 3)).length = 58 ∧
    (active.filter (·.value? "isds.cooling_off_months" == some 12)).map (·.id) =
      ["uk-turkiye-bit-1991"] := by decide +kernel

/-- 78 UK BITs in force give investors direct arbitration against the state, and
1 is recorded without it. -/
theorem bits_isds_split :
    ((bits.filter (·.value? "isds.available" == some 0)).length,
     (bits.filter (·.value? "isds.available" == some 1)).length) = (1, 78) := by
  decide +kernel

/-- After termination, UK BITs keep protecting existing investments for 10, 15 or
20 years. -/
theorem bit_survival :
    bits.all (fun i => (i.value? "term.survival_years").all
      (fun v => v == 10 || v == 15 || v == 20)) = true := by decide +kernel

/-! ## WTO -/

/-- The UK's own WTO records carry the standard terms: 20-year patents and 60-day
dispute consultations. -/
theorem wto_terms :
    («uk-wto-trips».value? "ip.patent_term_years",
     «uk-wto-dsu».value? "dispute.consultation_days") = (some 20, some 60) := by
  decide +kernel

end TradeLean.UnitedKingdom.Instruments
