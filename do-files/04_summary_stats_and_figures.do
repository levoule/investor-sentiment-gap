*==============================================================================
* 04_summary_stats_and_figures.do
*------------------------------------------------------------------------------
* Purpose : Summary statistics (aggregate and firm-level), correlation matrix, and the two-panel time-series figure.
* Inputs  : main_excel_for_stata_MANUALLY.dta (output of 03), retrieved_final_bystock.dta (output of 01)
* Outputs : table1_summary_aggregate.rtf, table2_summary_firmlevel.rtf, table3_correlation.rtf, figures/raw_topno.gph, figures/orth_topno.gph, figures/combined_topno.png, logs/mylog summary stats.*
* Run order: 4 of 5 (after 01 and 03)
* Stata working directory = project root (the folder that holds raw_wrds/, logs/,
* figures/ and all .dta files). No absolute paths are used anywhere.
*==============================================================================

capture mkdir "logs"
log using "logs/mylog summary stats.smcl", replace text

*========================================================
* TABLE 1: Summary statistics - aggregate monthly variables
*========================================================

use "main_excel_for_stata_MANUALLY.dta", clear

* (working directory: run from the project root; see README in thesis-handoff.md)

estpost summarize sentiment_topthird sentiment_bottomthird sentiment_nostock topno topbottom gap_topno_T gap_topbottom_T sent_o rmrf smb hml umd

esttab using "table1_summary_aggregate.rtf", cells("mean(fmt(2)) sd(fmt(2)) min(fmt(2)) max(fmt(2)) count(fmt(0))") ///
    label replace title("Table 1: Summary Statistics - Monthly Variables (Nov 1998-Dec 2023)")

*========================================================
* TABLE 2: Summary statistics - firm-level characteristics
*========================================================
use retrieved_final_bystock.dta, clear

estpost summarize me age sigma earn div be_me ppe_a rd_a ef_a gs

esttab using "table2_summary_firmlevel.rtf", cells("mean(fmt(3)) sd(fmt(3)) min(fmt(3)) max(fmt(3)) count(fmt(0))") ///
    label replace title("Table 2: Summary Statistics - Firm-Level Characteristics")

*========================================================
* TABLE 3: Correlation matrix - key predictors
*========================================================
use "main_excel_for_stata_MANUALLY.dta", clear

estpost correlate topno topbottom gap_topno_T gap_topbottom_T sent_o rmrf, matrix

esttab using "table3_correlation.rtf", unstack not noobs compress ///
    label replace title("Table 3: Correlation Matrix - Key Sentiment Predictors")

	
	
	*=================================================*

capture mkdir "figures"

* ---- Standardize the four left-axis series for visual comparability ----
egen sent_z = std(sent)
egen topno_z = std(topno)
egen sent_o_z = std(sent_o)
egen gap_topno_T_z = std(gap_topno_T)

* ---- Panel 1: RAW sentiment and topno gap (standardized) ----
twoway (line sent_z month, yaxis(1) lcolor(navy) lwidth(medium)) ///
       (line topno_z month, yaxis(1) lcolor(dkorange) lwidth(medium)) ///
       (line rmrf month, yaxis(2) lcolor(gs8) lwidth(vthin)), ///
    title("Raw sentiment and gap (topno)", size(medium)) ///
    ytitle("Standardized index (z-score)", axis(1)) ///
    ytitle("Market excess return (%)", axis(2)) ///
    xtitle("") ///
    ylabel(, nogrid) ///
    ylabel(, axis(2) nogrid) ///
    xlabel(`=tm(1999m1)' "1999" `=tm(2000m1)' "2000" `=tm(2001m1)' "2001" ///
           `=tm(2002m1)' "2002" `=tm(2003m1)' "2003" `=tm(2004m1)' "2004" ///
           `=tm(2005m1)' "2005" `=tm(2006m1)' "2006" `=tm(2007m1)' "2007" ///
           `=tm(2008m1)' "2008" `=tm(2009m1)' "2009" `=tm(2010m1)' "2010" ///
           `=tm(2011m1)' "2011" `=tm(2012m1)' "2012" `=tm(2013m1)' "2013" ///
           `=tm(2014m1)' "2014" `=tm(2015m1)' "2015" `=tm(2016m1)' "2016" ///
           `=tm(2017m1)' "2017" `=tm(2018m1)' "2018" `=tm(2019m1)' "2019" ///
           `=tm(2020m1)' "2020" `=tm(2021m1)' "2021" `=tm(2022m1)' "2022" ///
           `=tm(2023m1)' "2023" `=tm(2024m1)' "2024" `=tm(2025m1)' "2025", ///
           angle(45) labsize(small) nogrid) ///
    legend(order(1 "sent (z)" 2 "topno (z)" 3 "rmrf (right axis)") position(6) rows(1)) ///
    graphregion(color(white)) ///
    name(raw_topno, replace)

graph save raw_topno "figures/raw_topno.gph", replace

* ---- Panel 2: ORTHOGONALIZED sentiment and gap_T (standardized) ----
twoway (line sent_o_z month, yaxis(1) lcolor(navy) lwidth(medium)) ///
       (line gap_topno_T_z month, yaxis(1) lcolor(dkorange) lwidth(medium)) ///
       (line rmrf month, yaxis(2) lcolor(gs8) lwidth(vthin)), ///
    title("Orthogonalized sentiment and gap_T (topno)", size(medium)) ///
    ytitle("Standardized index (z-score)", axis(1)) ///
    ytitle("Market excess return (%)", axis(2)) ///
    xtitle("") ///
    ylabel(, nogrid) ///
    ylabel(, axis(2) nogrid) ///
    xlabel(`=tm(1999m1)' "1999" `=tm(2000m1)' "2000" `=tm(2001m1)' "2001" ///
           `=tm(2002m1)' "2002" `=tm(2003m1)' "2003" `=tm(2004m1)' "2004" ///
           `=tm(2005m1)' "2005" `=tm(2006m1)' "2006" `=tm(2007m1)' "2007" ///
           `=tm(2008m1)' "2008" `=tm(2009m1)' "2009" `=tm(2010m1)' "2010" ///
           `=tm(2011m1)' "2011" `=tm(2012m1)' "2012" `=tm(2013m1)' "2013" ///
           `=tm(2014m1)' "2014" `=tm(2015m1)' "2015" `=tm(2016m1)' "2016" ///
           `=tm(2017m1)' "2017" `=tm(2018m1)' "2018" `=tm(2019m1)' "2019" ///
           `=tm(2020m1)' "2020" `=tm(2021m1)' "2021" `=tm(2022m1)' "2022" ///
           `=tm(2023m1)' "2023" `=tm(2024m1)' "2024" `=tm(2025m1)' "2025", ///
           angle(45) labsize(small) nogrid) ///
    legend(order(1 "sent_o (z)" 2 "gap_topno_T (z)" 3 "rmrf (right axis)") position(6) rows(1)) ///
    graphregion(color(white)) ///
    name(orth_topno, replace)

graph save orth_topno "figures/orth_topno.gph", replace

* ---- Combine both panels into one figure, stacked vertically ----
graph combine raw_topno orth_topno, ///
    rows(2) ///
    xsize(16) ysize(8) ///
    graphregion(color(white)) ///
    name(combined_topno, replace)

graph export "figures/combined_topno.png", replace width(2000)
	
log close
translate "logs/mylog summary stats.smcl" "logs/mylog summary stats.pdf"