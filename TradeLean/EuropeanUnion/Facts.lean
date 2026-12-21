import TradeLean.EuropeanUnion.All

/-!
# Facts about the European Union's trade instruments

The EU signs trade agreements for all its member states: FTAs, association and
partnership agreements, customs unions, WTO agreements and sectoral deals. This map
also holds the EU's own founding and accession treaties (category `internal`).
What member states signed in their own name is in their own maps (France, Germany).

Checked by Lean against the generated records in `TradeLean/EuropeanUnion/`.
-/
namespace TradeLean.EuropeanUnion.Instruments

/-- Instruments currently binding the EU (in force or provisionally applied). -/
def active : List Instrument := all.filter (·.status.isActive)

/-- The EU's free trade agreements currently applied. -/
def ftas : List Instrument := active.filter (·.category == .fta)

/-! ## Size of the map -/

theorem instrument_count : all.length = 408 := by decide +kernel
theorem active_count : active.length = 247 := by decide +kernel
theorem ftas_applied : ftas.length = 60 := by decide +kernel

/-- 89 instruments have been superseded: the EU often replaces an older agreement
with a deeper one rather than ending it. -/
theorem superseded_count :
    (all.filter (·.status == .superseded)).length = 89 := by decide +kernel

/-! ## The EU's own treaties -/

/-- The internal treaties still in force are the seven accession treaties, the Lisbon
Treaty, and the consolidated TEU and TFEU. -/
theorem internal_in_force :
    (active.filter (·.category == .internal)).map (·.id) =
      ["eu-accession-1972", "eu-accession-1979", "eu-accession-1985",
       "eu-accession-1994", "eu-accession-2003", "eu-accession-2005",
       "eu-accession-2011", "eu-teu-consolidated", "eu-tfeu-consolidated",
       "eu-treaty-lisbon"] := by decide +kernel

/-! ## Free trade agreements -/

/-- EU FTAs can be ended on 1, 6, 9 or 12 months' notice. 6 months is the most
common, used by 35 of them. -/
theorem fta_withdrawal_notice :
    ftas.all (fun i => (i.value? "term.withdrawal_notice_months").all
      (fun v => v == 1 || v == 6 || v == 9 || v == 12)) = true ∧
    (ftas.filter (·.value? "term.withdrawal_notice_months" == some 6)).length = 35 := by
  decide +kernel

/-- No EU FTA phases out tariffs over more than 22 years, and none allows a
safeguard measure to last more than 5. -/
theorem fta_transition_limits :
    ftas.all (fun i =>
      (i.value? "tariff.phaseout_max_years").all (· ≤ 22) &&
      (i.value? "safeguard.max_duration_years").all (· ≤ 5)) = true := by decide +kernel

/-- The agreement with the UK: 12 months' notice to end it, 30 days of consultations. -/
theorem tca_terms :
    («eu-uk-tca».value? "term.withdrawal_notice_months",
     «eu-uk-tca».value? "dispute.consultation_days") = (some 12, some 30) := by
  decide +kernel

/-! ## Investment -/

/-- Among the EU instruments now applied, CETA is the only one recorded with
investor–state dispute settlement. 21 others record that they have none. -/
theorem isds_only_ceta :
    (active.filter (·.value? "isds.available" == some 1)).map (·.id) =
      ["eu-canada-ceta"] ∧
    (active.filter (·.value? "isds.available" == some 0)).length = 21 := by
  decide +kernel

end TradeLean.EuropeanUnion.Instruments
