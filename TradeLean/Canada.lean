import TradeLean.Agreements.USMCA
import TradeLean.Agreements.CETA

/-!
# Canada's free trade agreements in force

Source list: Global Affairs Canada. Every record cites the origin chapter it was
read from; the raw research notes are in `data/research/canada-*.json`.

Signed but not in force (not modelled): Canada–Ecuador, Canada–UAE.
-/
namespace TradeLean.Canada
open ValueTest (vt)

def cptpp : Agreement where
  id := "cptpp"
  shortName := "CPTPP"
  name := "Comprehensive and Progressive Agreement for Trans-Pacific Partnership"
  parties := [.australia, .bruneiDarussalam, .canada, .chile, .japan, .malaysia, .mexico,
    .newZealand, .peru, .singapore, .unitedKingdom, .vietNam]
  inForce := "2018-12-30"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/tpp-ptp/text-texte/03.aspx?lang=eng"
  originChapter := "Chapter 3 (Rules of Origin and Origin Procedures)"
  valueTests := [
    vt .focusedValue .transactionValue "Art. 3.5.1(a)",
    vt .buildDown .transactionValue "Art. 3.5.1(b)",
    vt .buildUp .transactionValue "Art. 3.5.1(c)",
    vt .netCost .netCost "Art. 3.5.1(d)"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 3.11" }
  textileDeMinimis := some { percent := 10, base := .weight, article := "Art. 4.2" }
  cumulation := .full
  cumulationArticle := "Art. 3.10"

def cuktca : Agreement where
  id := "cuktca"
  shortName := "CUKTCA"
  name := "Canada–United Kingdom Trade Continuity Agreement"
  parties := [.canada, .unitedKingdom]
  inForce := "2021-04-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/ceta-aecg/text-texte/P1.aspx?lang=eng"
  originChapter := "CETA Protocol on rules of origin, incorporated by reference"
  valueTests := [vt .maxNOM .exWorks "CETA Annex 5, Introductory Notes para. 8 (incorporated)"]
  deMinimis := some { percent := 10, base := .exWorks, article := "CETA Protocol Art. 6 (incorporated)" }
  cumulation := .full
  cumulationArticle := "CETA Protocol Art. 3 (incorporated); EU cumulation ended 2024-04-01"
  confidence := .medium

def ckfta : Agreement where
  id := "ckfta"
  shortName := "CKFTA"
  name := "Free Trade Agreement between Canada and the Republic of Korea"
  parties := [.canada, .korea]
  inForce := "2015-01-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/korea-coree/fta-ale/03.aspx?lang=eng"
  originChapter := "Chapter Three (Rules of Origin)"
  valueTests := [
    vt .maxNOM .exWorks "Art. 3.4.1",
    vt .maxNOM .netCost "Art. 3.4.2",
    vt .buildUp .exWorks "Art. 3.4.3"]
  deMinimis := some { percent := 10, base := .exWorks, article := "Art. 3.8" }
  cumulation := .bilateral
  cumulationArticle := "Art. 3.7"

def cefta : Agreement where
  id := "cefta"
  shortName := "Canada–EFTA"
  name := "Free Trade Agreement between Canada and the States of the European Free Trade Association"
  parties := [.canada, .iceland, .liechtenstein, .norway, .switzerland]
  inForce := "2009-07-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/european-association-europeenne/fta-ale/annex-c-annexe.aspx?lang=eng"
  originChapter := "Annex C (Rules of Origin and Administrative Co-operation)"
  valueTests := [vt .maxNOM .exWorks "Appendix I; Art. 1 definitions"]
  deMinimis := some { percent := 10, base := .exWorks, article := "Annex C Art. 5" }
  cumulation := .full
  cumulationArticle := "Annex C Arts. 2, 21"

def cifta : Agreement where
  id := "cifta"
  shortName := "CIFTA"
  name := "Canada–Israel Free Trade Agreement (as amended by the 2018 Protocol)"
  parties := [.canada, .israel]
  inForce := "2019-09-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/israel/fta-ale/text-texte/03.aspx?lang=eng"
  originChapter := "Chapter Three (Rules of Origin); product-specific rules in Annex 3.4"
  valueTests := [vt .maxNOM .transactionValue "Annex 3.4"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 3.5" }
  cumulation := .full
  cumulationArticle := "Art. 3.2"
  confidence := .medium

def cufta : Agreement where
  id := "cufta"
  shortName := "CUFTA"
  name := "Canada–Ukraine Free Trade Agreement (2023 modernized)"
  parties := [.canada, .ukraine]
  inForce := "2024-07-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/ukraine/text-texte/2023/03.aspx?lang=eng"
  originChapter := "Chapter 3 (Rules of Origin and Origin Procedures); product-specific rules in Annex 3-A"
  valueTests := [vt .maxNOM .exWorks "Annex 3-A; Art. 3.1 definitions"]
  deMinimis := some { percent := 10, base := .exWorks, article := "Art. 3.6" }
  cumulation := .diagonal
  cumulationArticle := "Art. 3.3, Annex 3-C (EFTA, EU, Israel, UK)"

def cjfta : Agreement where
  id := "cjfta"
  shortName := "CJFTA"
  name := "Free Trade Agreement between Canada and the Hashemite Kingdom of Jordan"
  parties := [.canada, .jordan]
  inForce := "2012-10-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/jordan-jordanie/fta-ale/04.aspx?lang=eng"
  originChapter := "Chapter 4 (Rules of Origin)"
  valueTests := [
    vt .maxNOM .transactionValue "Art. 4-2.1",
    vt .maxNOM .netCost "Art. 4-2.2"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 4-4" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4-3"

def ccfta : Agreement where
  id := "ccfta"
  shortName := "CCFTA"
  name := "Canada–Chile Free Trade Agreement"
  parties := [.canada, .chile]
  inForce := "1997-07-05"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/chile-chili/fta-ale/02d.aspx?lang=eng"
  originChapter := "Chapter D (Rules of Origin), modernized rules in force 2021-10-15"
  valueTests := [
    vt .buildDown .transactionValue "Art. D-02(2)",
    vt .netCost .netCost "Art. D-02(3)"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. D-05" }
  cumulation := .bilateral
  cumulationArticle := "Art. D-04"

def cpfta : Agreement where
  id := "cpfta"
  shortName := "CPFTA"
  name := "Canada–Peru Free Trade Agreement"
  parties := [.canada, .peru]
  inForce := "2009-08-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/peru-perou/fta-ale/03.aspx?lang=eng"
  originChapter := "Chapter Three (Rules of Origin); product-specific rules in Annex 301"
  valueTests := [
    vt .maxNOM .transactionValue "Art. 303(1)",
    vt .maxNOM .netCost "Art. 303(2)"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 307" }
  textileDeMinimis := some { percent := 15, base := .weight, article := "Art. 307" }
  cumulation := .bilateral
  cumulationArticle := "Art. 306"

def ccofta : Agreement where
  id := "ccofta"
  shortName := "CCOFTA"
  name := "Canada–Colombia Free Trade Agreement"
  parties := [.canada, .colombia]
  inForce := "2011-08-15"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/colombia-colombie/fta-ale/03.aspx?lang=eng"
  originChapter := "Chapter Three (Rules of Origin); product-specific rules in Annex 301"
  valueTests := [
    vt .maxNOM .transactionValue "Art. 303(1)",
    vt .maxNOM .netCost "Art. 303(2)"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 307" }
  textileDeMinimis := some { percent := 15, base := .weight, article := "Art. 307" }
  cumulation := .bilateral
  cumulationArticle := "Art. 306"

def cpafta : Agreement where
  id := "cpafta"
  shortName := "CPAFTA"
  name := "Canada–Panama Free Trade Agreement"
  parties := [.canada, .panama]
  inForce := "2013-04-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/panama/fta-ale/03.aspx?lang=eng"
  originChapter := "Chapter Three (Rules of Origin); product-specific rules in Annex 3.02"
  -- The printed formula reads like build-down, but the text defines the result as the
  -- non-originating share, so it is recorded as a MaxNOM test.
  valueTests := [
    vt .maxNOM .transactionValue "Art. 3.04(1)",
    vt .maxNOM .netCost "Art. 3.04(2)"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 3.06" }
  cumulation := .bilateral
  cumulationArticle := "Art. 3.05"

def chfta : Agreement where
  id := "chfta"
  shortName := "CHFTA"
  name := "Canada–Honduras Free Trade Agreement"
  parties := [.canada, .honduras]
  inForce := "2014-10-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/honduras/fta-ale/04.aspx?lang=eng"
  originChapter := "Chapter Four (Rules of Origin)"
  valueTests := [
    vt .buildDown .transactionValue "Art. 4.3(2)",
    vt .netCost .netCost "Art. 4.3(3)"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. 4.5" }
  cumulation := .bilateral
  cumulationArticle := "Art. 4.4"

def ccrfta : Agreement where
  id := "ccrfta"
  shortName := "CCRFTA"
  name := "Canada–Costa Rica Free Trade Agreement"
  parties := [.canada, .costaRica]
  inForce := "2002-11-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/costa_rica/fta-ale/04.aspx?lang=eng"
  originChapter := "Chapter IV (Rules of Origin)"
  valueTests := [
    vt .buildDown .transactionValue "Art. IV.2(2)",
    vt .netCost .netCost "Art. IV.2(3)"]
  deMinimis := some { percent := 10, base := .transactionValue, article := "Art. IV.4" }
  cumulation := .bilateral
  cumulationArticle := "Art. IV.3"

def cicepa : Agreement where
  id := "cicepa"
  shortName := "CICEPA"
  name := "Canada–Indonesia Comprehensive Economic Partnership Agreement"
  parties := [.canada, .indonesia]
  inForce := "2026-12-01"
  textUrl := "https://www.international.gc.ca/trade-commerce/trade-agreements-accords-commerciaux/agr-acc/indonesia-indonesie/cepa-apeg/text-texte.aspx?lang=eng"
  originChapter := "Chapter 3 (Rules of Origin and Origin Procedures); product-specific rules in Annex 3-B"
  valueTests := [
    vt .maxNOM .exWorks "Annex 3-B Section A",
    vt .focusedValue .exWorks "Annex 3-B Section A",
    vt .maxNOM .netCost "Art. 3.6"]
  deMinimis := some { percent := 10, base := .exWorks, article := "Art. 3.7" }
  textileDeMinimis := some { percent := 10, base := .weight, article := "Art. 3.7" }
  cumulation := .bilateral
  cumulationArticle := "Art. 3.4"
  -- Entry-into-force date is from Government of Canada pages; no Gazette notice was found.
  confidence := .medium

/-- Every Canadian FTA in force. -/
def agreements : List Agreement :=
  [USMCA.agreement, CETA.agreement, cptpp, cuktca, ckfta, cefta, cifta, cufta, cjfta,
   ccfta, cpfta, ccofta, cpafta, chfta, ccrfta, cicepa]

end TradeLean.Canada
