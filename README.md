# Investor sentiment gap and U.S. stock returns

Bachelor thesis, Erasmus University Rotterdam, 2026. **Author:** Liubov Markelova. **Software:** Stata.

**Research question.** Does the gap in consumer sentiment between wealthy stockholders and households that own no stocks predict U.S. stock returns, beyond the Baker–Wurgler (2006) sentiment index? Does the effect differ across types of firms?

## Summary

- **Market level: a small, in-sample effect.** A wider gap is followed by lower market excess returns 12 months later: coefficient −0.103 (Newey–West p = .037, N = 290, R² = 0.9%). With the Baker–Wurgler index added it is −0.131 (p = .008, N = 290, R² = 3.5%).
- **It is fragile.** With OLS standard errors the first result is not significant (p = .105). Only one of five subsamples is significant, and the sign flips in 2004–2008.
- **Firm level: mostly no effect.** None of the 32 coefficients on the main gap (8 portfolios × 4 specifications) is significant at 5%. Four reach 10%, which is about what chance would produce.
- **Not a trading signal.** No out-of-sample test was run.

**What the project shows technically:** merging three WRDS databases into a panel of 2,169,839 firm-months, look-ahead-safe timing of accounting data, decile portfolio sorts, and time-series inference with autocorrelation-robust standard errors.

## Data

| Source | Used for | Access |
|---|---|---|
| CRSP monthly stock file | Returns, prices, shares | **Licensed**, WRDS subscription |
| Compustat North America, annual | Accounting characteristics | **Licensed**, WRDS subscription |
| CRSP/Compustat Merged link table | Matching the two databases | **Licensed**, WRDS subscription |
| University of Michigan Surveys of Consumers | Sentiment by stock ownership | Public |
| Fama–French factors and momentum | Market return, risk controls | Public |
| Baker–Wurgler sentiment index | Benchmark predictor | Public, ends Dec 2023 |
| FRED macro series | Removing the business cycle from the gap | Public |

**No data are included in this repository,** only code, results and figures. [`data/README.md`](data/README.md) explains how to obtain each source and what the code expects.

Two samples are used, and they should not be confused:

- **Firm panel:** 2,169,839 firm-months, July 1992 – December 2025.
- **Regression window:** 302 months, November 1998 – December 2023. Regressions use **290** observations, because the 12-month lag removes 12.

## Pipeline

Run from the repository root, in this order:

| Step | Script | What it does |
|---|---|---|
| 1 | [`01_build_firm_panel.do`](do-files/01_build_firm_panel.do) | Links CRSP and Compustat, builds firm characteristics |
| 2 | [`02_collapse_by_month.do`](do-files/02_collapse_by_month.do) | Exports monthly means of firm characteristics |
| – | *Manual step in Excel* | Assembles `main_excel.xlsx` (see [`data/README.md`](data/README.md)) |
| 3 | [`03_main_analysis.do`](do-files/03_main_analysis.do) | Builds the gap, market-level regressions, diagnostics |
| 4 | [`04_summary_stats_and_figures.do`](do-files/04_summary_stats_and_figures.do) | Summary tables and time-series figure |
| 5 | [`05_bycategory_analysis.do`](do-files/05_bycategory_analysis.do) | Portfolio sorts and firm-level regressions |

```stata
cd "path/to/this/repository"
ssc install estout          // provides esttab and estpost, used in steps 3 and 4
do "do-files/01_build_firm_panel.do"
do "do-files/02_collapse_by_month.do"
* now assemble main_excel.xlsx by hand
do "do-files/03_main_analysis.do"
do "do-files/04_summary_stats_and_figures.do"
do "do-files/05_bycategory_analysis.do"
```

## Methods

![Sentiment, the sentiment gap and market excess returns, 1998–2023](figures/combined_topno.png)

*Sentiment index, sentiment gap and market excess return: raw series (top) and with the business cycle removed (bottom).*

1. **Sentiment gap.** Sentiment of the top third of stockholders by equity wealth minus sentiment of non-owners. A second version uses the bottom third of stockholders instead of non-owners.
2. **Removing the business cycle.** The gap is regressed on industrial production, three consumption series and a recession dummy (N = 302). The residual is the predictor. First-stage R² is 0.342 for the main gap and 0.101 for the second.
3. **Market-level test (H1).** The **one-month** market excess return in month *t* is regressed on the gap in month *t−12*. "12 months" is the lag of the predictor, not a 12-month return.
4. **Firm-level test (H2).** Eight long-short portfolios, equal-weighted. Seven are decile sorts (top minus bottom decile): size, age, volatility, earnings, book-to-market, external finance, sales growth. The eighth is binary: dividend payers minus non-payers.
5. **Inference.** Newey–West standard errors with 12 lags. ADF tests reject a unit root at 5% for every series tested.
6. **Timing.** Accounting data for fiscal year *t* are used from July *t+1* to June *t+2*, to avoid look-ahead bias.

Definitions: [`docs/variables.md`](docs/variables.md). Filters and observation counts: [`docs/data_build.md`](docs/data_build.md).

## Results

### Market level (H1)

Dependent variable: monthly market excess return, in percent. N = 290.

| Specification | Gap coefficient | Newey–West p | OLS p | R² |
|---|---|---|---|---|
| Main gap | −0.103 | .037 | .105 | 0.9% |
| Main gap + Baker–Wurgler index | −0.131 | .008 | .039 | 3.5% |
| Second gap | −0.105 | .023 | .082 | 1.0% |
| Second gap + Baker–Wurgler index | −0.132 | .007 | .028 | 3.6% |

**Size of the effect:** a gap one standard deviation wider goes with a monthly excess return about 0.46 percentage points lower. The average is 0.63 percent per month.

**Stability over time** (main gap alone):

| Window | N | Coefficient | p |
|---|---|---|---|
| Nov 1998 – Dec 2003 | 50 | −0.217 | .037 |
| 2004 – 2008 | 60 | +0.154 | .324 |
| 2009 – 2013 | 60 | −0.146 | .161 |
| 2014 – 2018 | 60 | −0.048 | .465 |
| 2019 – 2023 | 60 | −0.150 | .297 |

![Rolling 60-month coefficient on the sentiment gap](figures/rolling_coef_topno.png)

*Rolling 60-month coefficient on the main gap. The band is a 95% interval based on OLS standard errors, not Newey–West.*

The effect does not differ significantly in recessions (interaction 0.459, p = .168, N = 290).

### Firm level (H2)

p-values of the main-gap coefficient, N = 290 in every cell. "Factors" means market, size, value and momentum.

| Long-short portfolio | Gap alone | + factors | + index | + index and factors |
|---|---|---|---|---|
| Size | .730 | .966 | .962 | .795 |
| Age | .273 | .550 | .519 | .707 |
| Volatility | .157 | .774 | .222 | .605 |
| Earnings | .082 | .588 | .155 | .653 |
| Dividend payers vs non-payers | .259 | .587 | .420 | .651 |
| Book-to-market | .689 | .863 | .651 | .708 |
| External finance | .757 | .092 | .310 | .065 |
| Sales growth | .108 | .132 | .072 | .125 |

**H2 is not supported.** External finance is borderline at best. The last two columns are also affected by a timing inconsistency (E1 below).

By contrast, the Baker–Wurgler index alone is significant for dividends (p = .029), book-to-market (p = .009) and external finance (p = .001), N = 290.

All coefficients and standard errors: [`docs/results.md`](docs/results.md). More figures, with notes on their flaws: [`figures/`](figures/README.md).

## Limitations

- **In-sample only.** There is no out-of-sample or pseudo-out-of-sample test.
- **Small effect.** Adding the gap to the Baker–Wurgler index raises R² by 1.45 percentage points.
- **Depends on the standard errors** and is unstable over time, as shown above.
- **No multiple-testing correction,** although the firm-level grid has 64 gap coefficients.
- **Short sample:** 302 months, few sentiment cycles.
- **The gap is partly macroeconomic,** and the macro controls are nominal levels.
- **Mixed weighting:** portfolios are equal-weighted, the market return is value-weighted.
- **Not tested:** other horizons, other lag lengths, value-weighted portfolios, alternative macro controls.

## Known issues

Found when reviewing the code after the analysis. **None has been fixed:** the scripts are published as they were run, and the results above include these issues.

| # | Issue | Consequence |
|---|---|---|
| E1 | Step 5 uses the Baker–Wurgler index **unlagged** when it is combined with the gap (lines 128, 130, 149, 151), but lagged 12 months elsewhere | The "+ index" firm-level columns control for same-month sentiment, not past sentiment |
| E2 | Output labels say "FF3F", but the regressions use four factors (market, size, value, momentum) | Misleading labels only |
| E3 | Step 5, line 201: the axis says "%" but the values are decimals. The bars also start from a shifted baseline | The external-finance figure is mislabelled and exaggerates differences |
| E4 | Firm-level summary statistics cover 1992–2025, not the regression window | They do not describe the regression sample |
| E5 | Volatility uses whatever months exist in the 12-month window (minimum two returns) | Noisy values for stocks with gaps |
| E6 | Winsorization pools all months. Size, age, earnings and dividends are not winsorized | Cut-offs are not specific to each month |
| E7 | Missing dividends are dropped rather than treated as zero, and negative values count as non-payers. Earnings and dividends are not scaled | The earnings sort is largely a size sort |
| E8 | Sales growth uses the previous row without checking that it is the previous fiscal year or that the base is positive | Some growth rates may span more than one year |
| E9 | The monthly input file is assembled by hand in Excel | The pipeline is not fully reproducible from code |
| E10 | Code is missing from the saved scripts for the VIF check, one rolling plot, one scatter plot and the external-finance U-shape figures | These outputs cannot be reproduced from this repository |
| E11 | Some scripts, and `main_excel.xlsx`, were saved after their final logs | A full re-run is needed to confirm that code and logs match |
| E12 | Step 2 uses `use ..., replace` instead of the usual `clear` | Ran without error |

## Related project

[sentiment-gap-ai-replication](https://github.com/levoule/sentiment-gap-ai-replication): a later Python re-analysis of the market-level test.

## References

- Baker, M. and Wurgler, J. (2006). Investor sentiment and the cross-section of stock returns. *Journal of Finance*, 61(4), 1645–1680.
- Newey, W. K. and West, K. D. (1987). A simple, positive semi-definite, heteroskedasticity and autocorrelation consistent covariance matrix. *Econometrica*, 55(3), 703–708.
