import TradeLean.Core.Origin
import TradeLean.Core.Country

/-!
# What an agreement record holds

Each record captures an agreement's *general* rules of origin, with the article
they come from. Thresholds that the text sets product by product (in a
product-specific-rules annex) are `none`.
-/
namespace TradeLean

/-- One value test an agreement allows. -/
structure ValueTest where
  kind : ValueMethodKind
  base : PriceBase
  /-- A threshold that applies to every good, or `none` when the annex sets it per product. -/
  generalThreshold : Option Nat := none
  article : String
  deriving Repr

/-- A de minimis / tolerance allowance. -/
structure Tolerance where
  percent : Nat
  base : PriceBase
  article : String
  deriving Repr

/-- Whose inputs count as local. -/
inductive Cumulation where
  /-- Originating materials of either party count. -/
  | bilateral
  /-- Like bilateral, but the other party's materials count only up to a cap (US–Israel, US–Jordan: 15%). -/
  | bilateralCapped (capPercent : Nat)
  /-- Work done on foreign materials anywhere in the area counts too. -/
  | full
  /-- Materials from listed non-parties with their own agreements also count. -/
  | diagonal
  /-- Originating materials of any party to a plurilateral agreement count. -/
  | regional
  deriving Repr, DecidableEq

/-- How sure the research is. `medium` means part of the official text could not be retrieved. -/
inductive Confidence where
  | high | medium
  deriving Repr, DecidableEq

structure Agreement where
  id : String
  shortName : String
  name : String
  parties : List Country
  /-- ISO date it entered into force (or was provisionally applied). -/
  inForce : String
  textUrl : String
  originChapter : String
  valueTests : List ValueTest
  /-- General de minimis, or `none` if the agreement has no general one. -/
  deMinimis : Option Tolerance
  /-- Separate de minimis for textiles and apparel (usually by weight). -/
  textileDeMinimis : Option Tolerance := none
  cumulation : Cumulation
  cumulationArticle : String
  confidence : Confidence := .high
  deriving Repr

/-- Shorthand for writing value tests. -/
def ValueTest.vt (kind : ValueMethodKind) (base : PriceBase) (article : String)
    (generalThreshold : Option Nat := none) : ValueTest :=
  { kind, base, generalThreshold, article }

namespace Agreement

/-- Everyone `c` trades with under this agreement. -/
def partnersOf (a : Agreement) (c : Country) : List Country :=
  if c ∈ a.parties then a.parties.filter (· ≠ c) else []

/-- Value tests with a threshold that applies to every good. -/
def generalTests (a : Agreement) : List ValueTest :=
  a.valueTests.filter (·.generalThreshold.isSome)

end Agreement

/-- All countries `c` has a free trade agreement with, across `as`, in `Country.all` order. -/
def partners (as : List Agreement) (c : Country) : List Country :=
  Country.all.filter fun d => as.any fun a => d ∈ a.partnersOf c

end TradeLean
