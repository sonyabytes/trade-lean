import TradeLean.Canada
import TradeLean.UnitedStates

/-!
# Canada and the United States, side by side

Facts about the two registries, checked by Lean (`decide` evaluates the data).
If a record changes, the affected theorem stops compiling, which flags it for review.
-/
namespace TradeLean.Partners

def canadaPartners : List Country := partners Canada.agreements .canada
def usPartners : List Country := partners UnitedStates.agreements .unitedStates

/-! ## Counts -/

/-- USTR describes "14 FTAs with 20 countries". -/
theorem us_agreement_count : UnitedStates.agreements.length = 14 := rfl
theorem us_partner_count : usPartners.length = 20 := by decide

/-- 16 agreements in force. The EU counts as one party here. -/
theorem canada_agreement_count : Canada.agreements.length = 16 := rfl
theorem canada_partner_count : canadaPartners.length = 26 := by decide

/-! ## Who trades with whom -/

/-- Countries with a free trade agreement with both Canada and the United States. -/
def sharedPartners : List Country :=
  canadaPartners.filter fun c => c ∈ usPartners ∧ c ≠ .canada

theorem shared_partners :
    sharedPartners = [.mexico, .israel, .jordan, .korea, .singapore, .australia,
      .chile, .peru, .colombia, .panama, .costaRica, .honduras] := by decide

/-- Partners Canada has and the United States doesn't (besides each other). -/
theorem canada_only :
    canadaPartners.filter (fun c => c ∉ usPartners ∧ c ≠ .unitedStates) =
      [.europeanUnion, .unitedKingdom, .iceland, .liechtenstein, .norway, .switzerland,
       .ukraine, .japan, .indonesia, .malaysia, .bruneiDarussalam, .vietNam, .newZealand] := by
  decide

/-- Partners the United States has and Canada doesn't. -/
theorem us_only :
    usPartners.filter (fun c => c ∉ canadaPartners ∧ c ≠ .canada) =
      [.dominicanRepublic, .elSalvador, .guatemala, .nicaragua, .bahrain, .morocco, .oman] := by
  decide

/-! ## Rules -/

/-- Every Canadian FTA has a general 10% de minimis. -/
theorem canada_deMinimis_all_10 :
    Canada.agreements.all (fun a => a.deMinimis.map (·.percent) == some 10) = true := by decide

/-- Five US FTAs have no general de minimis at all: the older 35%-rule agreements. -/
theorem us_without_deMinimis :
    (UnitedStates.agreements.filter (·.deMinimis.isNone)).map (·.shortName) =
      ["US–Israel FTA", "US–Jordan FTA", "US–Bahrain FTA", "US–Morocco FTA", "US–Oman FTA"] := by
  decide

/-- No Canadian FTA has a value threshold that applies to every good: all are set per product. -/
theorem canada_no_general_threshold :
    Canada.agreements.all (·.generalTests.isEmpty) = true := by decide

/-- The only US thresholds that apply to every good are the 35% tests of the older FTAs. -/
theorem us_general_thresholds_are_35 :
    UnitedStates.agreements.all
      (fun a => a.generalTests.all (·.generalThreshold == some 35)) = true := by decide

/-- A Peruvian textile exporter gets a bigger allowance into Canada (15% by weight)
than into the United States (10% by weight). -/
theorem peru_textile_allowances :
    (Canada.cpfta.textileDeMinimis.map (·.percent),
     UnitedStates.peru.textileDeMinimis.map (·.percent)) = (some 15, some 10) := rfl

end TradeLean.Partners
