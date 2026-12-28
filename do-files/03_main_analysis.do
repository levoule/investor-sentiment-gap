*==============================================================================
* 03_main_analysis.do
*------------------------------------------------------------------------------
* Purpose : Aggregate analysis (H1): sentiment gaps, orthogonalization, Newey-West predictive regressions, ADF tests, subsamples, rolling window, recession interaction, first-stage table.
* Inputs  : main_excel.xlsx (sheet "Stock Ownership Data"; hand-assembled monthly file, 302 months Nov 1998 - Dec 2023)
* Outputs : main_excel_for_stata_MANUALLY.dta (with gap_topno_T, gap_topbottom_T), rolling_topno.dta, figures/rolling_coef_topno.png, table2_orthogonalization.rtf, logs/mylog main analysis.*
* Run order: 3 of 5 (must run before 04 and 05)
* Stata working directory = project root (the folder that holds raw_wrds/, logs/,
* figures/ and all .dta files). No absolute paths are used anywhere.
*==============================================================================

capture mkdir "logs"
capture mkdir "figures"
log using "logs/mylog main analysis.smcl", replace text
import excel "main_excel.xlsx", sheet("Stock Ownership Data") firstrow clear
* === main_excel.xlsx is assembled by hand: survey series, factors, macro series, monthly firm-level means from step 02 === *
* (working directory: run from the project root; see README in thesis-handoff.md)
save main_excel_for_stata_MANUALLY.dta, replace

gen month = mofd(dateofsurvey)
format month %tm
tsset month

* exploratory checks (descriptive; raw sentiment series)
correlate sentiment_bottomthird sentiment_topthird
correlate sentiment_nostock sentiment_topthird
ttest sentiment_bottomthird == sentiment_topthird
ttest sentiment_nostock == sentiment_topthird

*key variables*
gen topbottom = sentiment_topthird - sentiment_bottomthird
gen topno = sentiment_topthird - sentiment_nostock

* exploratory: raw (non-orthogonalized) gaps
newey rmrf L12.topbottom, lag(12)
newey rmrf L12.topno, lag(12)

* ---- orthogonalize the topno gap (Gap T) MAIN ----
regress topno indprod consdur consnon consserv recession
predict gap_topno_T, resid

* ---- baseline predictive regression using Gap T instead of raw topno ----
newey rmrf L12.gap_topno_T, lag(12)

* ---- incremental power test: does Gap T still predict returns after controlling for BW's index? ----
newey rmrf L12.gap_topno_T L12.sent_o, lag(12)

* ---- orthogonalize the topbottom gap (Gap T) SECONDARY + tests----
regress topbottom indprod consdur consnon consserv recession
predict gap_topbottom_T, resid
newey rmrf L12.gap_topbottom_T, lag(12)
newey rmrf L12.gap_topbottom_T L12.sent_o, lag(12)

save main_excel_for_stata_MANUALLY.dta, replace
* (this saved file is also used by steps 04 and 05)

*========================================================
* ADDITION 1: STATIONARITY CHECKS
*========================================================
display "===== STATIONARITY: Augmented Dickey-Fuller tests ====="
dfuller topno, lags(12)
dfuller topbottom, lags(12)
dfuller gap_topno_T, lags(12)
dfuller gap_topbottom_T, lags(12)
dfuller sent_o, lags(12)
dfuller rmrf, lags(12)


*========================================================
* ADDITION 2: GOODNESS-OF-FIT (R^2 companions for key newey specs)
*========================================================
display "===== R^2 companions ====="
regress rmrf L12.gap_topno_T
display "gap_topno_T alone: R2 = " e(r2) "  Adj R2 = " e(r2_a)

regress rmrf L12.gap_topno_T L12.sent_o
display "gap_topno_T + sent_o: R2 = " e(r2) "  Adj R2 = " e(r2_a)

regress rmrf L12.gap_topbottom_T
display "gap_topbottom_T alone: R2 = " e(r2) "  Adj R2 = " e(r2_a)

regress rmrf L12.gap_topbottom_T L12.sent_o
display "gap_topbottom_T + sent_o: R2 = " e(r2) "  Adj R2 = " e(r2_a)

quietly regress rmrf L12.sent_o
display "sent_o alone: R2 = " e(r2) " Adj R2 = " e(r2_a)

quietly regress rmrf L12.topno
display "topno alone: R2 = " e(r2) " Adj R2 = " e(r2_a)

quietly regress rmrf L12.topbottom
display "topbottom alone: R2 = " e(r2) " Adj R2 = " e(r2_a)

*========================================================
* ADDITION 3: SUBSAMPLE HETEROGENEITY (5-year period splits)
*========================================================
display "===== SUBSAMPLE 1: Nov1998-Dec2003 ====="
newey rmrf L12.gap_topno_T if month >= tm(1998m11) & month <= tm(2003m12), lag(12)

display "===== SUBSAMPLE 2: Jan2004-Dec2008 ====="
newey rmrf L12.gap_topno_T if month >= tm(2004m1) & month <= tm(2008m12), lag(12)

display "===== SUBSAMPLE 3: Jan2009-Dec2013 ====="
newey rmrf L12.gap_topno_T if month >= tm(2009m1) & month <= tm(2013m12), lag(12)

display "===== SUBSAMPLE 4: Jan2014-Dec2018 ====="
newey rmrf L12.gap_topno_T if month >= tm(2014m1) & month <= tm(2018m12), lag(12)

display "===== SUBSAMPLE 5: Jan2019-Dec2023 ====="
newey rmrf L12.gap_topno_T if month >= tm(2019m1) & month <= tm(2023m12), lag(12)

*========================================================
* ADDITION 3 - GRAPH: ROLLING 5-YEAR WINDOW REGRESSION FOR PLOT
*========================================================
* pre-generate the lag to avoid Stata choking on '.' in variable names inside rolling
gen gap_topno_T_L12 = L12.gap_topno_T

rolling _b _se, window(60) step(6) saving(rolling_topno, replace): ///
    regress rmrf gap_topno_T_L12

use rolling_topno, clear
describe
* check the exact coefficient variable name below (likely _b_gap_topno_T_L12), then:
* rename if necessary, e.g.:
* rename _b_gap_topno_T_L12 coef
* rename _se_gap_topno_T_L12 se

gen coef_lo = _b_gap_topno_T_L12 - 1.96*_se_gap_topno_T_L12
gen coef_hi = _b_gap_topno_T_L12 + 1.96*_se_gap_topno_T_L12

twoway (rarea coef_lo coef_hi end, color(gs14)) ///
       (function y=0, range(end) lcolor(red) lpattern(dash)) ///
       (pci -0.6 `=tm(2008m9)' 0.6 `=tm(2008m9)' ///
            -0.6 `=tm(2020m3)' 0.6 `=tm(2020m3)' ///
            -0.6 `=tm(2022m2)' 0.6 `=tm(2022m2)', ///
            lcolor(gs8) lpattern(dash) lwidth(vthin)) ///
       (line _b_gap_topno_T_L12 end, lcolor(navy) lwidth(medium)), ///
    title("Rolling 5-Year Coefficient on the Ownership-Sentiment Gap (gap_T)", size(medium)) ///
    ytitle("Coefficient (L12.gap_topno_T)") xtitle("Window end date") ///
    ylabel(, nogrid) ///
    yscale(range(-0.6 0.6)) ///
    xlabel(`=tm(2004m1)' "2004" `=tm(2005m1)' "2005" `=tm(2006m1)' "2006" ///
           `=tm(2007m1)' "2007" `=tm(2008m1)' "2008" `=tm(2009m1)' "2009" ///
           `=tm(2010m1)' "2010" `=tm(2011m1)' "2011" `=tm(2012m1)' "2012" ///
           `=tm(2013m1)' "2013" `=tm(2014m1)' "2014" `=tm(2015m1)' "2015" ///
           `=tm(2016m1)' "2016" `=tm(2017m1)' "2017" `=tm(2018m1)' "2018" ///
           `=tm(2019m1)' "2019" `=tm(2020m1)' "2020" `=tm(2021m1)' "2021" ///
           `=tm(2022m1)' "2022" `=tm(2023m1)' "2023" `=tm(2024m1)' "2024" ///
           `=tm(2025m1)' "2025", angle(45) labsize(small) nogrid) ///
    legend(order(1 "95% CI" 2 "Zero" 4 "Estimated coefficient") position(6) rows(1)) ///
    graphregion(color(white)) ///
    xsize(10) ysize(4)

graph export "figures/rolling_coef_topno.png", replace width(2000)

* reload the main file to continue / re-save if needed
use main_excel_for_stata_MANUALLY.dta, clear

*========================================================
* ADDITION 4: RECESSION INTERACTION TEST
* Tests whether gap_T's predictive power differs during recessions
*========================================================

* ---- Quick check: how many recession months do you actually have? ----
tab recession

* ---- Build the interaction term ----
* Pre-generate the lag first (avoids Stata choking on interacting a lag operator directly)
gen gapT_L12 = L12.gap_topno_T
gen gapT_x_recession = gapT_L12 * recession

* ---- The interaction regression ----
newey rmrf gapT_L12 L12.sent_o recession gapT_x_recession, lag(12)

* ---- Goodness-of-fit companion (since newey doesn't store R-squared) ----
quietly regress rmrf gapT_L12 L12.sent_o recession gapT_x_recession
display "R2 = " e(r2) "  Adj R2 = " e(r2_a)


*========================================================
* TABLE 2: Orthogonalization first-stage regressions
* (regress topno / topbottom on macro controls)
*========================================================

* If not already installed, try:
* ssc install estout, replace

regress topno indprod consdur consnon consserv recession
estimates store m_topno

regress topbottom indprod consdur consnon consserv recession
estimates store m_topbottom

esttab m_topno m_topbottom using "table2_orthogonalization.rtf", ///
    replace ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(N r2 r2_a, labels("N" "R-squared" "Adj. R-squared") fmt(%9.0f %9.3f %9.3f)) ///
    mtitles("topno" "topbottom") ///
    title("Table 2: First-Stage Orthogonalization Regressions")

log close
translate "logs/mylog main analysis.smcl" "logs/mylog main analysis.pdf"