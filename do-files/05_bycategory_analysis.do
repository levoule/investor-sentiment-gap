*==============================================================================
* 05_bycategory_analysis.do
*------------------------------------------------------------------------------
* Purpose : Cross-sectional analysis (H2): decile long-short portfolios on 7 firm characteristics plus dividend payer/non-payer, ADF tests, Newey-West regressions, subsamples, ef_a two-panel figure.
* Inputs  : retrieved_final_bystock.dta (output of 01), main_excel_for_stata_MANUALLY.dta (output of 03)
* Outputs : temp_data/temp_*.dta, long_short_portfolios.dta, long_short_final.dta, figures/ret_panel.gph, figures/sigma_panel.gph, figures/combined_ef_a.png, logs/mylog bycategory ananlysis.*
* Run order: 5 of 5 (last)
* Stata working directory = project root (the folder that holds raw_wrds/, logs/,
* figures/ and all .dta files). No absolute paths are used anywhere.
*==============================================================================

capture mkdir "logs"
log using "logs/mylog bycategory ananlysis.smcl", replace text
* (working directory: run from the project root; see README in thesis-handoff.md)

* ---- create a folder for disposable intermediate files ----
capture mkdir "temp_data"

*========================================================
* STEP 1: BUILD LONG-SHORT PORTFOLIOS
*========================================================

use retrieved_final_bystock.dta, clear
des
keep permno month mthret me age sigma earn div be_me ef_a gs

tempfile base
save `base'

local charvars me age sigma earn be_me ef_a gs

foreach v of local charvars {
    use `base', clear
    drop if missing(`v') | missing(mthret)
    bysort month: egen rank_`v' = rank(`v')
    bysort month: egen n_`v' = count(`v')
    gen pct_`v' = rank_`v' / n_`v'
    gen decile_`v' = ceil(pct_`v' * 10)

    *security: preventing decile 11*
    replace decile_`v' = 10 if decile_`v' > 10

    *individual stock -> portfolios*
    collapse (mean) mthret, by(month decile_`v')
    * reshape to one row per month and one column per decile (mthret1 ... mthret10)
    reshape wide mthret, i(month) j(decile_`v')

    * long-short return = decile 10 minus decile 1
    gen ls_`v' = mthret10 - mthret1
    keep month ls_`v'
    save "temp_data/temp_`v'.dta", replace
}

* ---- dividend payer vs non-payer ----
use `base', clear
drop if missing(div) | missing(mthret)
gen div_payer = (div > 0)

* average return of payers vs non-payers, by month
collapse (mean) mthret, by(month div_payer)
reshape wide mthret, i(month) j(div_payer)
gen ls_div = mthret1 - mthret0
keep month ls_div

save "temp_data/temp_div.dta", replace

* ---- merge all long-short series into one ----
use "temp_data/temp_me.dta", clear
foreach v in age sigma earn be_me ef_a gs {
    merge 1:1 month using "temp_data/temp_`v'.dta", nogenerate
}
merge 1:1 month using "temp_data/temp_div.dta", nogenerate

save long_short_portfolios.dta, replace

*========================================================
* STEP 2: MERGE WITH SENTIMENT/FACTOR DATA
*========================================================

use long_short_portfolios.dta, clear

* add sent_o, gap_T, rmrf, smb, hml, umd (keeps the 302 matched months)
merge 1:1 month using "main_excel_for_stata_MANUALLY.dta", nogenerate keep(match)

tsset month

foreach v in me age sigma earn div be_me ef_a gs {
    count if missing(ls_`v')
}

save long_short_final.dta, replace

*========================================================
* ADDITION 1: STATIONARITY CHECKS ON ALL LONG-SHORT SERIES
*========================================================
display "===== STATIONARITY: Augmented Dickey-Fuller tests on ls_ portfolios ====="
foreach v in me age sigma earn div be_me ef_a gs {
    display "---- ls_`v' ----"
    dfuller ls_`v', lags(12)
}

*========================================================
* STEP 3: PREDICTIVE REGRESSIONS
*========================================================
*=========== replication of Baker-Wurgler (2006): sent_o alone ===========*
foreach v in me age sigma earn div be_me ef_a gs {
    display "======== CHECKING `v' ========"
    display "testing only sentiment's effect on `v'"
    newey ls_`v' L12.sent_o, lag(12)
    display "testing sentiment's on `v' effect while controlling for FF3F"
    newey ls_`v' L12.sent_o rmrf smb hml umd, lag(12)

    * ---- ADDITION 2: goodness-of-fit companions ----
    quietly regress ls_`v' L12.sent_o
    display "  [sent_o alone] R2 = " e(r2) "  Adj R2 = " e(r2_a)
    quietly regress ls_`v' L12.sent_o rmrf smb hml umd
    display "  [sent_o + FF3F] R2 = " e(r2) "  Adj R2 = " e(r2_a)
}

*=========== MAIN - for topno ===========*
foreach v in me age sigma earn div be_me ef_a gs {
    display "======== CHECKING `v' ========"
    display "testing only sentiment's effect on `v'"
    newey ls_`v' L12.gap_topno_T, lag(12)
    display "testing sentiment's on `v' effect while controlling for FF3F"
    newey ls_`v' L12.gap_topno_T rmrf smb hml umd, lag(12)
    display "testing only sentiment's MARGINAL effect on `v' with sent_o"
    newey ls_`v' L12.gap_topno_T sent_o, lag(12)
    display "testing sentiment's MARGINAL effect on `v' with sent_o while controlling for FF3F"
    newey ls_`v' L12.gap_topno_T sent_o rmrf smb hml umd, lag(12)

    * ---- ADDITION 2: control for original sentiment components ----
    display "testing gap_topno_T controlling for its raw components (sentiment_topthird, sentiment_nostock)"
    newey ls_`v' L12.gap_topno_T L12.sentiment_topthird L12.sentiment_nostock, lag(12)

    * ---- ADDITION 3: goodness-of-fit companions ----
    quietly regress ls_`v' L12.gap_topno_T rmrf smb hml umd
    display "  [gap_topno_T + FF3F] R2 = " e(r2) "  Adj R2 = " e(r2_a)
}

*=========== SECONDARY - for topbottom ===========*
foreach v in me age sigma earn div be_me ef_a gs {
    display "======== CHECKING `v' ========"
    display "testing only sentiment's effect on `v'"
    newey ls_`v' L12.gap_topbottom_T, lag(12)
    display "testing sentiment's on `v' effect while controlling for FF3F"
    newey ls_`v' L12.gap_topbottom_T rmrf smb hml umd, lag(12)
    display "testing only sentiment's MARGINAL effect on `v' with sent_o"
    newey ls_`v' L12.gap_topbottom_T sent_o, lag(12)
    display "testing sentiment's MARGINAL effect on `v' with sent_o while controlling for FF3F"
    newey ls_`v' L12.gap_topbottom_T sent_o rmrf smb hml umd, lag(12)

    * ---- ADDITION 2: control for original sentiment components ----
    display "testing gap_topbottom_T controlling for its raw components (sentiment_topthird, sentiment_bottomthird)"
    newey ls_`v' L12.gap_topbottom_T L12.sentiment_topthird L12.sentiment_bottomthird, lag(12)
}

*========================================================
* ADDITION 4: SUBSAMPLE HETEROGENEITY - example on ls_me
*========================================================
display "===== ls_me: SUBSAMPLE 1: Nov1998-Dec2003 ====="
newey ls_me L12.gap_topno_T if month >= tm(1998m11) & month <= tm(2003m12), lag(12)
display "===== ls_me: SUBSAMPLE 2: Jan2004-Dec2008 ====="
newey ls_me L12.gap_topno_T if month >= tm(2004m1) & month <= tm(2008m12), lag(12)
display "===== ls_me: SUBSAMPLE 3: Jan2009-Dec2013 ====="
newey ls_me L12.gap_topno_T if month >= tm(2009m1) & month <= tm(2013m12), lag(12)
display "===== ls_me: SUBSAMPLE 4: Jan2014-Dec2018 ====="
newey ls_me L12.gap_topno_T if month >= tm(2014m1) & month <= tm(2018m12), lag(12)
display "===== ls_me: SUBSAMPLE 5: Jan2019-Dec2023 ====="
newey ls_me L12.gap_topno_T if month >= tm(2019m1) & month <= tm(2023m12), lag(12)

*========================================================
* ADDITION 5: EF_A U-SHAPE - TWO-PANEL FIGURE (returns + volatility)
*========================================================
capture mkdir "figures"
* ---- Panel A: average returns by ef_a decile ----
use retrieved_final_bystock.dta, clear
keep permno month mthret ef_a
drop if missing(ef_a) | missing(mthret)
bysort month: egen rank_ef_a = rank(ef_a)
bysort month: egen n_ef_a = count(ef_a)
gen pct_ef_a = rank_ef_a / n_ef_a
gen decile_ef_a = ceil(pct_ef_a * 10)
replace decile_ef_a = 10 if decile_ef_a > 10
collapse (mean) mthret, by(month decile_ef_a)
collapse (mean) avg_ret=mthret (sd) sd_ret=mthret (count) n_months=mthret, by(decile_ef_a)
gen se_ret = sd_ret / sqrt(n_months)
gen ci_lo = avg_ret - 1.96*se_ret
gen ci_hi = avg_ret + 1.96*se_ret
summarize ci_hi
scalar a_hi  = r(max)
scalar a_top = a_hi + (a_hi * 0.05)
* explicit line at 0, drawn on top of the bars so it's fully visible
gen refline_a = 0 in 1/2
gen refx_a = .5 in 1
replace refx_a = 10.5 in 2
twoway (bar avg_ret decile_ef_a, color(navy%70) base(-.005)) ///
       (rcap ci_lo ci_hi decile_ef_a, lcolor(dkorange) lwidth(medium)) ///
       (line refline_a refx_a, lcolor(black) lwidth(medium) lpattern(dash)), ///
    title("Panel A: Average Returns", size(medium)) ///
    ytitle("Average monthly return (%)") ///
    xtitle("External finance decile") ///
    xlabel(1(1)10) ///
    yscale(range(-.005 `=a_top')) ///
    ylabel(-.005(.005).02, nogrid) ///
    legend(order(1 "Average return" 2 "95% CI") position(6) rows(1)) ///
    graphregion(color(white)) ///
    plotregion(margin(l=4 r=2 t=4 b=2)) ///
    name(ret_panel, replace)
graph save ret_panel "figures/ret_panel.gph", replace
* ---- Panel B: average volatility (sigma) by ef_a decile ----
use retrieved_final_bystock.dta, clear
keep permno month ef_a sigma earn
drop if missing(ef_a) | missing(sigma)
bysort month: egen rank_ef_a = rank(ef_a)
bysort month: egen n_ef_a = count(ef_a)
gen pct_ef_a = rank_ef_a / n_ef_a
gen decile_ef_a = ceil(pct_ef_a * 10)
replace decile_ef_a = 10 if decile_ef_a > 10
collapse (mean) avg_sigma=sigma avg_earn=earn (sd) sd_sigma=sigma (count) n=sigma, by(decile_ef_a)
gen se_sigma = sd_sigma / sqrt(n)
gen ci_lo = avg_sigma - 1.96*se_sigma
gen ci_hi = avg_sigma + 1.96*se_sigma
summarize ci_lo
scalar b_lo0 = r(min)
summarize ci_hi
scalar b_hi0 = r(max)
scalar b_pad = (b_hi0 - b_lo0) * 0.05
scalar b_lo2 = .13
scalar b_hi2 = b_hi0 + b_pad
twoway (bar avg_sigma decile_ef_a, color(navy%70)) ///
       (rcap ci_lo ci_hi decile_ef_a, lcolor(dkorange) lwidth(medium)), ///
    title("Panel B: Average Volatility", size(medium)) ///
    ytitle("Average monthly return volatility") ///
    xtitle("External finance decile") ///
    xlabel(1(1)10) ///
    yscale(range(`=b_lo2' `=b_hi2')) ///
    ylabel(.13(.01).2, nogrid) ///
    legend(order(1 "Average sigma" 2 "95% CI") position(6) rows(1)) ///
    graphregion(color(white)) ///
    plotregion(margin(l=4 r=2 t=4 b=2)) ///
    name(sigma_panel, replace)
graph save sigma_panel "figures/sigma_panel.gph", replace
* ---- Combine side by side ----
graph combine ret_panel sigma_panel, ///
    cols(2) ///
    xsize(10) ysize(5) ///
    graphregion(color(white)) ///
    imargin(2 2 2 2) ///
    name(combined_ef_a, replace)
graph export "figures/combined_ef_a.png", replace width(2000)


log close
translate "logs/mylog bycategory ananlysis.smcl" "logs/mylog bycategory ananlysis.pdf"