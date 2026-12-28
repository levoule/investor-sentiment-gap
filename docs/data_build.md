# Data build: filters and observation counts

Counts come from the Stata logs. "(derived)" means calculated from logged counts.

## Firm panel — `01_build_firm_panel.do`
| Step | Action | Observations |
|---|---|---|
| 1 | Import CRSP monthly csv | 3,304,868 rows, 12 vars |
| 1 | Import Compustat csv | 448,239 rows, 19 vars |
| 1 | Import CCM link csv | 32,814 rows, 9 vars |
| 2 | Keep common stock (`securitytype=="EQTY" & securitysubtype=="COM"`) | −721,748 → 2,583,120 (derived) |
| 2 | Drop duplicate `permno`-`month` | −6,907 → 2,576,213 (derived) |
| 2b | Full-history file → first CRSP month per `permno` | 5,307,138 rows → 40,499 permnos (derived: 5,307,138 − 5,266,639) |
| 3 | Keep link types `linkprim` P or C | −518 → 32,296 (derived); 6,049 links have no end date |
| 4 | `joinby gvkey` with link table, keep rows with `datadate` inside the link window | −123,305 |
| 5 | One row per `gvkey`-`datadate`, preferring primary link P over C | −31,977 → 224,228 gvkey-years (derived: 2,466,508 / 11) |
| — | Sales growth `gs` (before expansion); 45,206 missing | |
| 6 | July–June timing: fiscal year ending in calendar year *t* is matched to months Jul *t+1* – Jun *t+2*; each gvkey-year expanded ×12 | +2,466,508 → 2,690,736 (derived) |
| 7 | Merge with CRSP on `permno`+`month` (`m:1`), keep matched only | matched 2,173,769; master-only 516,967; using-only 406,374 |
| 8 | Drop duplicate `permno`-`month`, keep the latest fiscal year | −3,930 → **2,169,839 firm-months** (final panel, 55 variables) |

Panel span after the merge: **1992m7 – 2025m12** (402 months), unbalanced with gaps.
Non-missing counts of constructed variables (full panel): `me` 2,155,077; `be_me` 2,137,750; `ppe_a` 2,109,904; `rd_a` 2,154,103; `ef_a` 1,735,104; `gs` 1,874,429; `age` 2,169,839; `sigma` 2,139,218; `earn` 1,823,373; `div` 2,143,790.
The number of firm-months inside the Nov 1998 – Dec 2023 regression window was not recorded.

## Monthly collapse — `02_collapse_by_month.do`
- `collapse (mean) be_me ppe_a rd_a ef_a gs age sigma mthret div earn (sum) me, by(month)` → 402 months; keep Nov 1998 – Dec 2023 → 302 months (−100).
- Output pasted **by hand** into `main_excel.xlsx` (not scripted).

## Main monthly file — manual Excel step → `03_main_analysis.do`
- `main_excel.xlsx` → imported (302 observations, 35 variables) → saved as `main_excel_for_stata_MANUALLY.dta`.
- The trim to Nov 1998 – Dec 2023 and the merge of survey/factor/macro/firm-mean columns are done in Excel. No script or written record of those steps exists.

## Portfolio file — `05_bycategory_analysis.do`
- For each of `me age sigma earn be_me ef_a gs`: drop firm-months with missing characteristic or missing `mthret`, rank within month, decile = `ceil(rank/count*10)`, equal-weighted mean `mthret` per decile-month, `ls = decile10 − decile1`.
- Firm-months dropped for missing values (full panel): `me` 14,785; `age` 14,785; `sigma` 35,633; `earn` 360,706; `be_me` 32,111; `ef_a` 448,185; `gs` 307,608; `div` 40,561.
- Dividends: `div_payer = (div > 0)`, `ls_div` = mean return of payers − non-payers.
- Months with portfolio data: 402 for every series except `sigma` (401); merged with `main_excel_for_stata_MANUALLY.dta` keeping matches → **302 months**, no missing `ls_` values in that window.
