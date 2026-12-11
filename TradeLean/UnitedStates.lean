import TradeLean.Agreements.USMCA

/-!
# United States free trade agreements in force

Source list: USTR (14 FTAs with 20 countries). Every record cites the origin chapter
it was read from, cross-checked against 19 CFR Part 10. Raw research notes are in
`data/research/us-*.json`.

Not modelled: the 2025–2026 framework and "reciprocal trade" deals (UK, EU, Japan,
and others). None of them has its own rules-of-origin chapter with value thresholds.
-/
namespace TradeLean.UnitedStates
open ValueTest (vt)

/-! ## Older agreements: one 35% test for every good -/

/-- The 35% local-content test shared by the Israel, Jordan, Bahrain, Morocco and Oman FTAs. -/
def thirtyFive (article : String) : ValueTest :=
  vt .localContentPlusProcessing .appraisedValue article (some 35)

def israel : Agreement where
  id := "ilfta"
  shortName := "US–Israel FTA"
  name := "Agreement on the Establishment of a Free Trade Area between the Government of Israel and the Government of the United States of America"
  parties := [.unitedStates, .israel]
  inForce := "1985-08-19"
  textUrl := "https://ustr.gov/sites/default/files/files/agreements/FTA/israel/Israel%20FTA.pdf"
  originChapter := "Annex 3 (Rules of Origin)"
  valueTests := [thirtyFive "Annex 3, para. 1(c)"]
  deMinimis := none
  cumulation := .bilateralCapped 15
  cumulationArticle := "Annex 3, para. 5"

def jordan : Agreement where
  id := "jofta"
  shortName := "US–Jordan FTA"
  name := "Agreement between the United States of America and the Hashemite Kingdom of Jordan on the Establishment of a Free Trade Area"
  parties := [.unitedStates, .jordan]
  inForce := "2001-12-17"
  textUrl := "https://www.trade.gov/sites/default/files/2023-09/Annex%202.2.pdf"
  originChapter := "Annex 2.2 (Rules of Origin)"
  valueTests := [thirtyFive "Annex 2.2, para. 1(c)"]
  deMinimis := none
  cumulation := .bilateralCapped 15
  cumulationArticle := "Annex 2.2, para. 5"

def bahrain : Agreement where
  id := "bhfta"
  shortName := "US–Bahrain FTA"
  name := "United States–Bahrain Free Trade Agreement"
  parties := [.unitedStates, .bahrain]
  inForce := "2006-08-01"
  textUrl := "https://ustr.gov/trade-agreements/free-trade-agreements/bahrain-fta/bahrain-fta-documents/bahrain-fta-final-text-cha-7"
  originChapter := "Chapter 4 (Rules of Origin); textiles in Chapter 3"
  valueTests := [thirtyFive "Art. 4.1(b)"]
  deMinimis := none
  textileDeMinimis := some { percent := 7, base := .weight, article := "Art. 3.2.6" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4.4"
  -- Article numbers from 72 FR 58511 and 19 CFR 10.810–10.814; the treaty PDF was not retrieved.
  confidence := .medium

def morocco : Agreement where
  id := "mafta"
  shortName := "US–Morocco FTA"
  name := "United States–Morocco Free Trade Agreement"
  parties := [.unitedStates, .morocco]
  inForce := "2006-01-01"
  textUrl := "https://www.trade.gov/sites/default/files/2023-09/m5.pdf"
  originChapter := "Chapter 5 (Rules of Origin); textiles in Chapter 4"
  valueTests := [thirtyFive "Art. 5.1(b)"]
  deMinimis := none
  textileDeMinimis := some { percent := 7, base := .weight, article := "Art. 4.3.7" }
  cumulation := .bilateral
  cumulationArticle := "Art. 5.4"

def oman : Agreement where
  id := "omfta"
  shortName := "US–Oman FTA"
  name := "United States–Oman Free Trade Agreement"
  parties := [.unitedStates, .oman]
  inForce := "2009-01-01"
  textUrl := "https://www.trade.gov/sites/default/files/2023-09/oman4.pdf"
  originChapter := "Chapter 4 (Rules of Origin); textiles in Chapter 3"
  valueTests := [thirtyFive "Art. 4.1(b), footnote 1"]
  deMinimis := none
  textileDeMinimis := some { percent := 7, base := .weight, article := "Art. 3.2.6" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4.4"

/-! ## Newer agreements: build-down / build-up, thresholds set per product -/

def australia : Agreement where
  id := "ausfta"
  shortName := "AUSFTA"
  name := "United States–Australia Free Trade Agreement"
  parties := [.unitedStates, .australia]
  inForce := "2005-01-01"
  textUrl := "https://ustr.gov/trade-agreements/free-trade-agreements/australian-fta/australia-fta-documents/chapter-05-rules-origi"
  originChapter := "Chapter 5 (Rules of Origin); product-specific rules in Annex 5-A"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 5.4.1(a)",
    vt .buildUp .adjustedValue "Art. 5.4.1(b)",
    vt .netCost .netCost "Art. 5.4.2"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 5.2" }
  textileDeMinimis := some { percent := 7, base := .weight, article := "Art. 4.2.6" }
  cumulation := .bilateral
  cumulationArticle := "Art. 5.3"

def chile : Agreement where
  id := "clfta"
  shortName := "US–Chile FTA"
  name := "United States–Chile Free Trade Agreement"
  parties := [.unitedStates, .chile]
  inForce := "2004-01-01"
  textUrl := "https://ustr.gov/trade-agreements/free-trade-agreements/chile-fta/chile-fta-documents/roo-text"
  originChapter := "Chapter 4 (Rules of Origin and Origin Procedures); product-specific rules in Annex 4.1"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 4.2(a)",
    vt .buildUp .adjustedValue "Art. 4.2(b)"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 4.7" }
  textileDeMinimis := some { percent := 7, base := .weight, article := "Art. 3.20.6" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4.6"

def singapore : Agreement where
  id := "ussfta"
  shortName := "USSFTA"
  name := "United States–Singapore Free Trade Agreement"
  parties := [.unitedStates, .singapore]
  inForce := "2004-01-01"
  textUrl := "https://ustr.gov/sites/default/files/uploads/agreements/fta/singapore/asset_upload_file708_4036.pdf"
  originChapter := "Chapter 3 (Rules of Origin); IT goods in Annex 3B count as originating (Art. 3.2)"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 3.5(a)",
    vt .buildUp .adjustedValue "Art. 3.5(b)"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 3.3.1" }
  textileDeMinimis := some { percent := 7, base := .weight, article := "Art. 3.3.3" }
  cumulation := .bilateral
  cumulationArticle := "Art. 3.4"

def caftaDr : Agreement where
  id := "cafta-dr"
  shortName := "CAFTA-DR"
  name := "Dominican Republic–Central America–United States Free Trade Agreement"
  parties := [.unitedStates, .costaRica, .dominicanRepublic, .elSalvador, .guatemala,
    .honduras, .nicaragua]
  -- First in force with El Salvador; the last party (Costa Rica) joined 2009-01-01.
  inForce := "2006-03-01"
  textUrl := "https://ustr.gov/sites/default/files/uploads/agreements/cafta/asset_upload_file240_3921.pdf"
  originChapter := "Chapter 4 (Rules of Origin and Origin Procedures)"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 4.2.1(a)",
    vt .buildUp .adjustedValue "Art. 4.2.1(b)",
    vt .netCost .netCost "Art. 4.2.3"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 4.6.1" }
  textileDeMinimis := some { percent := 10, base := .weight, article := "Art. 3.25.7" }
  cumulation := .regional
  cumulationArticle := "Art. 4.5"

def colombia : Agreement where
  id := "colombia-tpa"
  shortName := "US–Colombia TPA"
  name := "United States–Colombia Trade Promotion Agreement"
  parties := [.unitedStates, .colombia]
  inForce := "2012-05-15"
  textUrl := "https://ustr.gov/sites/default/files/uploads/agreements/fta/colombia/asset_upload_file788_10154.pdf"
  originChapter := "Chapter 4 (Rules of Origin and Origin Procedures)"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 4.2.1(a)",
    vt .buildUp .adjustedValue "Art. 4.2.1(b)",
    vt .netCost .netCost "Art. 4.2.3"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 4.6" }
  textileDeMinimis := some { percent := 10, base := .weight, article := "19 CFR 10.3018(c)" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4.5"

def korea : Agreement where
  id := "korus"
  shortName := "KORUS"
  name := "United States–Korea Free Trade Agreement"
  parties := [.unitedStates, .korea]
  inForce := "2012-03-15"
  textUrl := "https://ustr.gov/sites/default/files/KORUS%20-CHAPTER%20SIX-%20RULES%20OF%20ORIGIN%20AND%20ORIGIN%20PROCEDURES.pdf"
  originChapter := "Chapter 6 (Rules of Origin and Origin Procedures)"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 6.2.1(a)",
    vt .buildUp .adjustedValue "Art. 6.2.1(b)",
    vt .netCost .netCost "Art. 6.2.3"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 6.6.1" }
  textileDeMinimis := some { percent := 7, base := .weight, article := "Art. 4.2.7" }
  cumulation := .bilateral
  cumulationArticle := "Art. 6.5"

def panama : Agreement where
  id := "panama-tpa"
  shortName := "US–Panama TPA"
  name := "United States–Panama Trade Promotion Agreement"
  parties := [.unitedStates, .panama]
  inForce := "2012-10-31"
  textUrl := "https://ustr.gov/sites/default/files/uploads/agreements/fta/panama/asset_upload_file565_10362.pdf"
  originChapter := "Chapter 4 (Rules of Origin and Origin Procedures)"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 4.2.1(a)",
    vt .buildUp .adjustedValue "Art. 4.2.1(b)",
    vt .netCost .netCost "Art. 4.2.3"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 4.6.1" }
  textileDeMinimis := some { percent := 10, base := .weight, article := "Art. 3.25.7" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4.5"

def peru : Agreement where
  id := "peru-tpa"
  shortName := "US–Peru TPA"
  name := "United States–Peru Trade Promotion Agreement"
  parties := [.unitedStates, .peru]
  inForce := "2009-02-01"
  textUrl := "https://ustr.gov/sites/default/files/uploads/agreements/fta/peru/asset_upload_file242_9508.pdf"
  originChapter := "Chapter 4 (Rules of Origin and Origin Procedures)"
  valueTests := [
    vt .buildDown .adjustedValue "Art. 4.2.1(a)",
    vt .buildUp .adjustedValue "Art. 4.2.1(b)",
    vt .netCost .netCost "Art. 4.2.3"]
  deMinimis := some { percent := 10, base := .adjustedValue, article := "Art. 4.6" }
  textileDeMinimis := some { percent := 10, base := .weight, article := "19 CFR 10.918(c)" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4.5"

/-- Every US FTA in force. -/
def agreements : List Agreement :=
  [USMCA.agreement, israel, jordan, bahrain, morocco, oman, australia, chile, singapore,
   caftaDr, colombia, korea, panama, peru]

end TradeLean.UnitedStates
