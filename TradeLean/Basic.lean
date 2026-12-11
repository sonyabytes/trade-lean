/-!
# Shared vocabulary

Money is whole cents as plain `Nat` (an alias would hide it from `omega`), and percentages are compared by cross-multiplying.
That keeps everything decidable and provable with `omega`/`decide`, no Mathlib needed.
-/
namespace TradeLean


/-- `part` is at least `p` percent of `whole`. -/
abbrev AtLeastPct (p : Nat) (part whole : Nat) : Prop := 100 * part ≥ p * whole

/-- `part` is at most `p` percent of `whole`. -/
abbrev AtMostPct (p : Nat) (part whole : Nat) : Prop := 100 * part ≤ p * whole

end TradeLean
