*==============================================================================
* 01_build_firm_panel.do
*------------------------------------------------------------------------------
* Purpose : Build the CRSP-Compustat firm-month panel (CCM link, July-June timing) and firm characteristics.
* Inputs  : raw_wrds/crsp_a_stock.csv, raw_wrds/comp_na_daily_all.csv, raw_wrds/crsp_comp_link.csv, raw_wrds/crsp_date_correction.csv (WRDS downloads; licensed, not distributed)
* Outputs : crsp.dta, compustat.dta, link.dta, link_clean.dta, compustat_linked.dta, true_first_month.dta, merged_final.dta, retrieved_final_bystock.dta, logs/mylog preparing data by category.*
* Run order: 1 of 5 (first)
* Stata working directory = project root (the folder that holds raw_wrds/, logs/,
* figures/ and all .dta files). No absolute paths are used anywhere.
*==============================================================================

capture mkdir "logs"
log using "logs/mylog preparing data by category.smcl", replace text

*========================================================
* THESIS DATA BUILD - CRSP / Compustat / CCM link merge
*========================================================
* (working directory: run from the project root; see README in thesis-handoff.md)

* ---- STEP 1: Import raw files ----
import delimited "raw_wrds/crsp_a_stock.csv", clear
save crsp.dta, replace

import delimited "raw_wrds/comp_na_daily_all.csv", clear
save compustat.dta, replace

import delimited "raw_wrds/crsp_comp_link.csv", clear
save link.dta, replace

* (working directory: run from the project root; see README in thesis-handoff.md)

* ---- STEP 2: Prepare CRSP ----
use crsp.dta, clear
keep if securitytype == "EQTY" & securitysubtype == "COM"
gen date = date(mthcaldt, "YMD")
format date %td
gen month = mofd(date)
format month %tm
duplicates drop permno month, force
save crsp.dta, replace

* ---- STEP 2b: Build TRUE first-appearance lookup from full-history file ----
import delimited "raw_wrds/crsp_date_correction.csv", clear
gen date = date(mthcaldt, "YMD")
format date %td
gen month = mofd(date)
format month %tm
sort permno month
by permno: gen true_first_month = month[1]
format true_first_month %tm
keep permno true_first_month
duplicates drop permno true_first_month, force
save true_first_month.dta, replace

* ---- STEP 3: Clean the link table ----
use link.dta, clear
keep if linkprim == "P" | linkprim == "C"
gen link_start = date(linkdt, "YMD")
gen link_end = date(linkenddt, "YMD")
format link_start link_end %td
save link_clean.dta, replace

* ---- STEP 4: Merge Compustat with link table by gvkey ----
use compustat.dta, clear
gen datadate2 = date(datadate, "YMD")
format datadate2 %td

joinby gvkey using link_clean.dta
keep if datadate2 >= link_start & (datadate2 <= link_end | missing(link_end))

* ---- STEP 5: Remove duplicate gvkey-date pairs ----
gen linkprim_rank = 1 if linkprim == "P"
replace linkprim_rank = 2 if linkprim == "C"
sort gvkey datadate2 linkprim_rank
by gvkey datadate2: keep if _n == 1

drop linkprim_rank
rename lpermno permno

* ---- Sales growth (computed BEFORE the monthly expansion) ----
sort gvkey datadate2
by gvkey: gen gs = (revt - revt[_n-1]) / revt[_n-1]


save compustat_linked.dta, replace



* ---- STEP 6: Build July-June match window, expand to monthly ----
use compustat_linked.dta, clear

gen fyear = year(datadate2)
gen match_start = ym(fyear+1, 7)
gen match_end = ym(fyear+2, 6)
format match_start match_end %tm

expand 12
bysort gvkey datadate2: gen month_offset = _n - 1
gen month = match_start + month_offset
format month %tm

* ---- STEP 7: Merge with CRSP by permno and month ----
merge m:1 permno month using crsp.dta
keep if _merge == 3
drop _merge

* ---- STEP 8: Remove duplicate permno-month (keep most recent fiscal year) ----
sort permno month datadate2
by permno month: keep if _n == _N

save merged_final.dta, replace

*========================================================
* VARIABLE CONSTRUCTION
*========================================================

* ---- Market equity ----
gen me = abs(mthprc) * shrout

* ---- Book-to-market ----
gen be_me = (ceq * 1000) / me

* ---- PP&E / Assets ----
gen ppe_a = ppent / at

* ---- R&D / Assets ----
gen rd_a = xrd / at
replace rd_a = 0 if missing(xrd) & !missing(at)

* ---- External finance / Assets ----
gen ef_a = (sstk + dltis) / at




* ---- Age (months since TRUE first CRSP appearance, from the full-history lookup) ----
merge m:1 permno using true_first_month.dta, nogenerate keep(match master)
gen age = month - true_first_month

* ---- Sigma (rolling 12-month volatility of returns, manual method) ----
xtset permno month

forvalues k = 0/11 {
    gen ret_l`k' = L`k'.mthret
}

egen sigma = rowsd(ret_l0 ret_l1 ret_l2 ret_l3 ret_l4 ret_l5 ret_l6 ret_l7 ret_l8 ret_l9 ret_l10 ret_l11)

drop ret_l0 ret_l1 ret_l2 ret_l3 ret_l4 ret_l5 ret_l6 ret_l7 ret_l8 ret_l9 ret_l10 ret_l11

save merged_final.dta, replace

*========================================================
* WINSORIZE (manual, 1st/99th percentile; no user-written package needed)
*========================================================

foreach var in be_me ppe_a rd_a ef_a gs sigma {
    quietly _pctile `var', p(1 99)
    local p1 = r(r1)
    local p99 = r(r2)
    replace `var' = `p1' if `var' < `p1' & !missing(`var')
    replace `var' = `p99' if `var' > `p99' & !missing(`var')
}

rename ni earn
rename dvc div

save merged_final.dta, replace

describe
summarize me be_me ppe_a rd_a ef_a gs age sigma

save retrieved_final_bystock, replace

log close
translate "logs/mylog preparing data by category.smcl" "logs/mylog preparing data by category.pdf"