import TradeLean.France.All

/-!
# Facts about France's own trade instruments

France's FTAs, WTO agreements and other EU-level deals are in the European Union
map. This map covers what France signed in its own name: bilateral investment
treaties (BITs), treaties of commerce, establishment and navigation, and bilateral
trade and economic cooperation agreements. Most of the older ones have ended.

Checked by Lean against the generated records in `TradeLean/France/`.
-/
namespace TradeLean.France.Instruments

/-- Instruments currently binding France (in force or provisionally applied). -/
def active : List Instrument := all.filter (·.status.isActive)

/-- France's investment instruments currently in force. -/
def bits : List Instrument := active.filter (·.category == .investment)

/-- `p` holds for every active instrument that records `key`. -/
def allRecorded (key : String) (p : Int → Bool) : Bool :=
  active.all fun i => (i.value? key).all p

/-! ## Size of the map -/

theorem instrument_count : all.length = 917 := by decide +kernel
theorem active_count : active.length = 276 := by decide +kernel
theorem bits_in_force : bits.length = 91 := by decide +kernel

/-- 596 of the 917 instruments have been terminated: most of France's own trade
treaties were replaced by EU-level agreements. -/
theorem terminated_count :
    (all.filter (·.status == .terminated)).length = 596 := by decide +kernel

/-! ## The customs union with Monaco -/

/-- The 1963 customs convention with Monaco is still in force. It makes the two
territories one customs union, and either side can end it on 6 months' notice. -/
theorem monaco_customs_union :
    («fr-mc-customs-convention-1963».status, «fr-mc-customs-convention-1963».inForce,
     «fr-mc-customs-convention-1963».value? "customs_union.established",
     «fr-mc-customs-convention-1963».value? "term.withdrawal_notice_months") =
      (.inForce, some "1963-09-01", some 1, some 6) := by decide +kernel

/-! ## Investment protection -/

/-- Of the BITs in force with a recorded answer, 41 give investors direct arbitration
against the state. Only the 1977 treaty with Korea does not. -/
theorem bits_isds_split :
    ((bits.filter (·.value? "isds.available" == some 0)).map (·.id),
     (bits.filter (·.value? "isds.available" == some 1)).length) =
      (["fr-bit-republic-of-korea-1977"], 41) := by decide +kernel

/-- Investors wait 3, 6, 9 or 12 months before arbitration. The 3-month treaties are
the 1974 Yugoslavia treaty (continued by four successor states) and Singapore 1975.
Djibouti (9) and Sri Lanka (12) are the only ones above 6. -/
theorem isds_cooling_off :
    allRecorded "isds.cooling_off_months"
      (fun v => v == 3 || v == 6 || v == 9 || v == 12) = true ∧
    (active.filter (·.value? "isds.cooling_off_months" == some 3)).map (·.id) =
      ["fr-bit-croatia-1974", "fr-bit-kosovo-1974", "fr-bit-montenegro-1974",
       "fr-bit-serbia-1974", "fr-bit-singapore-1975"] ∧
    (active.filter (fun i => i.value? "isds.cooling_off_months" == some 9 ||
        i.value? "isds.cooling_off_months" == some 12)).map (·.id) =
      ["fr-bit-djibouti-2007", "fr-bit-sri-lanka-1980"] := by decide +kernel

/-- French BITs run for an initial 10, 15 or 20 years, and after termination keep
protecting existing investments for 10, 15 or 20 years, the same range as Germany's. -/
theorem bit_terms :
    bits.all (fun i =>
      (i.value? "term.initial_years").all (fun v => v == 10 || v == 15 || v == 20) &&
      (i.value? "term.survival_years").all (fun v => v == 10 || v == 15 || v == 20)) =
      true := by decide +kernel

end TradeLean.France.Instruments
