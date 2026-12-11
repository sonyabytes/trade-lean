import TradeLean.Germany.All

/-!
# Facts about Germany's own trade instruments

Germany's FTAs, WTO agreements and other EU-level deals are in the European Union
map. This map covers what Germany signed in its own name, mostly bilateral
investment treaties (BITs). Germany signed the world's first BIT, with Pakistan in 1959.

Checked by Lean against the generated records in `TradeLean/Germany/`.
-/
namespace TradeLean.Germany.Instruments

/-- Instruments currently binding Germany (in force or provisionally applied). -/
def active : List Instrument := all.filter (·.status.isActive)

/-- Germany's investment treaties currently in force. -/
def bits : List Instrument := active.filter (·.category == .investment)

/-- `p` holds for every active instrument that records `key`. -/
def allRecorded (key : String) (p : Int → Bool) : Bool :=
  active.all fun i => (i.value? key).all p

/-! ## Size of the map -/

theorem instrument_count : all.length = 238 := by decide +kernel
theorem active_count : active.length = 140 := by decide +kernel
theorem bits_in_force : bits.length = 121 := by decide +kernel

/-! ## Investment protection -/

/-- The 1959 Pakistan treaty, the first BIT anywhere, is still in force (since 1962)
and gives investors no direct arbitration: disputes go state to state. -/
theorem first_bit :
    («de-bit-pakistan-1959».status, «de-bit-pakistan-1959».inForce,
     «de-bit-pakistan-1959».value? "isds.available") =
      (.inForce, some "1962-04-28", some 0) := by decide +kernel

/-- 33 of Germany's BITs in force have no investor–state arbitration, and 69 have it. -/
theorem bits_isds_split :
    ((bits.filter (·.value? "isds.available" == some 0)).length,
     (bits.filter (·.value? "isds.available" == some 1)).length) = (33, 69) := by
  decide +kernel

/-- Investors wait 6 months before arbitration, except under the Nepal (1986) and
Oman (2007) treaties, where they wait 3. -/
theorem isds_cooling_off :
    allRecorded "isds.cooling_off_months" (fun v => v == 3 || v == 6) = true ∧
    (active.filter (·.value? "isds.cooling_off_months" == some 3)).map (·.id) =
      ["de-bit-nepal-1986", "de-bit-oman-2007"] := by decide +kernel

/-- After termination, German BITs keep protecting existing investments for 10, 15 or
20 years; most use 15 or 20. US BITs all use 10. -/
theorem bit_survival :
    bits.all (fun i => (i.value? "term.survival_years").all
      (fun v => v == 10 || v == 15 || v == 20)) = true := by decide +kernel

end TradeLean.Germany.Instruments
