*==============================================================================
* 02_collapse_by_month.do
*------------------------------------------------------------------------------
* Purpose : Collapse the firm-month panel to monthly cross-sectional means (and summed market equity) for Nov 1998 - Dec 2023.
* Inputs  : retrieved_final_bystock.dta (output of 01)
* Outputs : retrieved_forexcel_bymonth.dta, for_mainexcel_from_datasources.csv, logs/mylog collapsing by month.*
* Run order: 2 of 5. After this step the monthly means were pasted into main_excel.xlsx BY HAND (see thesis-handoff.md, section 8).
* Stata working directory = project root (the folder that holds raw_wrds/, logs/,
* figures/ and all .dta files). No absolute paths are used anywhere.
*==============================================================================

capture mkdir "logs"
log using "logs/mylog collapsing by month.smcl", replace text

* (working directory: run from the project root; see README in thesis-handoff.md)

use retrieved_final_bystock, replace

*========================================================
* COLLAPSE MONTHLY
*========================================================

collapse (mean) be_me ppe_a rd_a ef_a gs age sigma mthret div earn (sum) me, by(month)
describe

keep if month >= tm(1998m11) & month <= tm(2023m12)

save retrieved_forexcel_bymonth.dta, replace
export delimited "for_mainexcel_from_datasources.csv", replace

log close
translate "logs/mylog collapsing by month.smcl" "logs/mylog collapsing by month.pdf"