/-!
# Parties to the agreements in this repo

The European Union is one party: it signs trade agreements for all its member states.
-/
namespace TradeLean

inductive Country where
  | canada | unitedStates | mexico
  | europeanUnion | unitedKingdom
  | iceland | liechtenstein | norway | switzerland
  | israel | jordan | ukraine
  | korea | japan | indonesia | malaysia | singapore | bruneiDarussalam | vietNam
  | australia | newZealand
  | chile | peru | colombia | panama
  | costaRica | honduras | dominicanRepublic | elSalvador | guatemala | nicaragua
  | bahrain | morocco | oman
  deriving Repr, DecidableEq

namespace Country

/-- Every country, in declaration order. Keeps computed lists in a stable order. -/
def all : List Country :=
  [canada, unitedStates, mexico, europeanUnion, unitedKingdom,
   iceland, liechtenstein, norway, switzerland, israel, jordan, ukraine,
   korea, japan, indonesia, malaysia, singapore, bruneiDarussalam, vietNam,
   australia, newZealand, chile, peru, colombia, panama,
   costaRica, honduras, dominicanRepublic, elSalvador, guatemala, nicaragua,
   bahrain, morocco, oman]

theorem mem_all (c : Country) : c ∈ all := by
  cases c <;> decide

end Country
end TradeLean
