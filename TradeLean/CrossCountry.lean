import TradeLean.Canada.Facts
import TradeLean.Mexico.Facts
import TradeLean.UnitedStates.Facts
import TradeLean.Germany.Facts
import TradeLean.France.Facts
import TradeLean.UnitedKingdom.Facts
import TradeLean.EuropeanUnion.Facts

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

open TradeLean in
/-- Every instrument in the list records `key`, and all record the same value. -/
def sameAll (key : String) : List Instrument → Bool
  | [] => true
  | a :: rest => (a.value? key).isSome && rest.all (·.value? key == a.value? key)

/-! ## North America -/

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

/-! ## WTO rules, across all five WTO maps -/

/-- The Canada, Mexico, US, UK and EU runs all read the same TRIPS minimum terms. -/
theorem trips_agrees_five :
    ["ip.patent_term_years", "ip.copyright_term_years",
     "ip.industrial_design_term_years", "ip.trademark_renewal_years"].all (fun k =>
      sameAll k [Canada.Instruments.«wto-trips», Mexico.Instruments.«mx-wto-trips»,
        UnitedStates.Instruments.«wto-trips», UnitedKingdom.Instruments.«uk-wto-trips»,
        EuropeanUnion.Instruments.«wto-trips»]) = true := by decide +kernel

/-- All five runs read the same 60-day WTO consultation period. -/
theorem dsu_consultation_agrees_five :
    sameAll "dispute.consultation_days"
      [Canada.Instruments.«wto-dsu», Mexico.Instruments.«mx-wto-dsu»,
       UnitedStates.Instruments.«wto-dsu», UnitedKingdom.Instruments.«uk-wto-dsu»,
       EuropeanUnion.Instruments.«wto-dsu»] = true := by decide +kernel

/-- France, Germany, the EU and the UK are each recorded as WTO members from the
same day, 1 January 1995. -/
theorem wto_membership_date_agrees :
    [France.Instruments.«fr-wto-membership».inForce,
     Germany.Instruments.«de-wto-membership».inForce,
     EuropeanUnion.Instruments.«wto-marrakesh».inForce,
     UnitedKingdom.Instruments.«uk-wto-marrakesh».inForce].all
      (· == some "1995-01-01") = true := by decide +kernel

/-! ## The EU–UK Trade and Cooperation Agreement, read from both sides -/

/-- The 41 provisions that both the UK run and the EU run extracted from the
Trade and Cooperation Agreement. -/
def tcaSharedKeys : List String :=
    [
     "customs.advance_ruling_validity_years", "dispute.arbitrator_list_min_count",
     "dispute.arbitrators_count", "dispute.compliance_notification_days",
     "dispute.compliance_review_days", "dispute.consultation_days",
     "dispute.consultation_reply_days", "dispute.interim_report_days",
     "dispute.interim_review_request_days", "dispute.panel_report_days",
     "dispute.panel_report_max_days", "dispute.suspension_level_decision_days",
     "fisheries.adjustment_period_months",
     "fisheries.crown_dependencies_termination_notice_years", "ip.copyright_term_years",
     "ip.industrial_design_term_years", "ip.plant_protection_data_protection_years",
     "ip.trademark_non_use_revocation_years", "isds.available", "lpf.consultation_start_days",
     "mobility.short_term_business_visitor_max_days", "origin.drawback_review_earliest_years",
     "origin.exporter_record_keeping_years", "origin.importer_record_keeping_years",
     "origin.retroactive_claim_years", "origin.statement_validity_max_months",
     "origin.statement_validity_months", "origin.tolerance_value_percent",
     "origin.tolerance_weight_percent", "origin.verification_request_window_years",
     "protection.free_transfers", "protection.mfn", "protection.national_treatment",
     "rebalancing.arbitration_ruling_days", "rebalancing.consultation_days",
     "rebalancing.heading_termination_notice_months", "rebalancing.review_earliest_years",
     "sps.emergency_notification_hours", "subsidy.remedial_arbitration_ruling_days",
     "tbt.comment_period_days", "term.withdrawal_notice_months"]

/-- The UK run and the EU run agree on every one of those provisions. -/
theorem tca_agrees :
    tcaSharedKeys.all (fun k =>
      sameAll k [UnitedKingdom.Instruments.«uk-eu-tca»,
        EuropeanUnion.Instruments.«eu-uk-tca»]) = true := by decide +kernel

/-! ## CETA, read from both sides -/

/-- The 87 provisions that both the Canada run and the EU run extracted from CETA. -/
def cetaSharedKeys : List String :=
    [
     "bop.restriction_max_days", "capital.eu_safeguard_max_days",
     "customs.preference_suspension_committee_days", "customs.preference_suspension_max_days",
     "dispute.arbitrator_list_min", "dispute.compliance_intention_notice_days",
     "dispute.compliance_review_days", "dispute.consultation_days",
     "dispute.consultation_start_days", "dispute.equivalence_review_days",
     "dispute.final_report_binding", "dispute.final_report_days_after_interim",
     "dispute.mediation_target_days", "dispute.panel_composition_working_days",
     "dispute.panel_report_days", "dispute.panel_size", "dispute.post_suspension_review_days",
     "dispute.rpt_ruling_days", "dispute.urgent_consultation_days",
     "dispute.urgent_consultation_start_days", "dispute.urgent_interim_report_days",
     "duty_drawback.restriction_delay_years", "entry.contractual_supplier_max_months",
     "entry.ict_max_years", "entry.independent_professional_experience_years",
     "entry.short_term_visitor_days", "environment.panel_request_days",
     "financial_services.performance_requirements_fallback_years",
     "goods.nl_unprocessed_fish_export_exception_years",
     "institutions.joint_committee_meetings_per_year", "ip.gi_trademark_challenge_years",
     "ip.pharma_data_exclusivity_years", "ip.pharma_data_no_reliance_years",
     "ip.pharma_sui_generis_max_years", "ip.plant_protection_data_years", "isds.appeal_days",
     "isds.appellate_tribunal", "isds.available", "isds.claim_after_consultation_max_months",
     "isds.consultation_days", "isds.cooling_off_days", "isds.division_appointment_days",
     "isds.division_size", "isds.final_award_months", "isds.limitation_longstop_years",
     "isds.limitation_years", "isds.manifest_merit_objection_days", "isds.punitive_damages",
     "isds.tribunal_members", "isds.tribunal_term_years", "labour.panel_interim_report_days",
     "labour.panel_request_days", "preference_utilisation.data_exchange_years",
     "preference_utilisation.renewal_years", "prior_bits.claim_window_years",
     "procurement.award_notice_days", "procurement.challenge_period_min_days",
     "procurement.commercial_goods_tender_days", "procurement.min_tender_period_days",
     "procurement.participation_request_days", "procurement.record_retention_years",
     "procurement.remedies_negotiation_years", "procurement.single_access_transition_years",
     "procurement.tender_period_days", "procurement.threshold.construction_central",
     "procurement.threshold.construction_subcentral",
     "procurement.threshold.construction_utilities", "procurement.threshold.goods_central",
     "procurement.threshold.goods_subcentral", "procurement.threshold.goods_utilities",
     "procurement.threshold.services_central", "procurement.threshold.services_subcentral",
     "procurement.threshold.services_utilities", "protection.expropriation_compensation",
     "protection.fair_equitable_treatment", "protection.free_transfers", "protection.mfn",
     "protection.national_treatment", "provisional_application.objection_days",
     "safeguard.consultation_before_measure_days", "sps.emergency_notification_hours",
     "subsidies.notification_interval_years", "tariff.phaseout_max_years",
     "tbt.comment_period_days", "term.survival_years", "term.withdrawal_notice_days",
     "trade_remedies.subject_to_dispute_settlement"]

/-- The Canada run and the EU run agree on every one of those provisions. -/
theorem ceta_agrees :
    cetaSharedKeys.all (fun k =>
      sameAll k [Canada.Instruments.ceta,
        EuropeanUnion.Instruments.«eu-canada-ceta»]) = true := by decide +kernel

end TradeLean.CrossCountry
