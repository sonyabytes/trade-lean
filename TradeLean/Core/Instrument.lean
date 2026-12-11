/-!
# Any trade agreement, as data

`Agreement` (in `Core/Agreement.lean`) models rules of origin in depth. This file is
the broad layer: every public trade instrument a country is party to, with the
numeric and yes/no provisions read from its official text.

Records under `TradeLean/<Country>/` are generated from `data/<country>/agreements.json`
by `scripts/gen_lean.py`. Edit the JSON, not the generated Lean.
-/
namespace TradeLean

inductive Category where
  | fta | investment | wto | plurilateral | internal | sectoral | cooperation | other
  deriving Repr, DecidableEq

inductive Status where
  | inForce | provisional | signed | terminated | superseded
  deriving Repr, DecidableEq

/-- `inForce` or `provisional`: the agreement currently binds its parties. -/
def Status.isActive : Status → Bool
  | .inForce | .provisional => true
  | _ => false

inductive ProvisionKind where
  | duration | amount | percent | count | flag
  deriving Repr, DecidableEq

/-- How a provision was checked by the research workflow. -/
inductive Verification where
  /-- A second agent found the passage and agreed. -/
  | confirmed
  /-- A second agent found the passage and fixed the value or article. -/
  | corrected
  /-- The second agent could not find the passage. Treat with care. -/
  | unverifiable
  /-- Not reviewed by a second agent. Treat with care. -/
  | unchecked
  deriving Repr, DecidableEq

/-- One provision with a number or a yes/no answer. The value is `num / den`
(`den = 1` for whole numbers; `num` can be negative, e.g. a temperature).
Flags use `1` for present and `0` for absent. -/
structure Provision where
  key : String
  kind : ProvisionKind
  num : Int
  den : Nat := 1
  unit : String
  article : String
  /-- Verbatim text from the agreement. -/
  quote : String
  verification : Verification
  deriving Repr

/-- A trade instrument and its formalizable provisions. -/
structure Instrument where
  id : String
  name : String
  category : Category
  status : Status
  parties : List String
  inForce : Option String
  textUrl : Option String
  provisions : List Provision := []
  deriving Repr

namespace Instrument

/-- The provision with this key, if the agreement has one. -/
def get? (i : Instrument) (key : String) : Option Provision :=
  i.provisions.find? (·.key == key)

/-- Whole-number value of a provision, if present. -/
def value? (i : Instrument) (key : String) : Option Int :=
  (i.get? key).bind fun p => if p.den == 1 then some p.num else none

/-- Whether a yes/no provision is recorded as present. -/
def has (i : Instrument) (key : String) : Bool :=
  i.value? key == some 1

end Instrument
end TradeLean
