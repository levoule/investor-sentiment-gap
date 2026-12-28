# Variable definitions

## Sentiment gap (key predictor)
- `topno = sentiment_topthird − sentiment_nostock` (primary)
- `topbottom = sentiment_topthird − sentiment_bottomthird` (secondary)
- **Orthogonalization (`gap_topno_T`, `gap_topbottom_T`):** OLS of the raw gap on `indprod consdur consnon consserv recession` (N = 302); the residual is the gap used in the regressions.
  - First-stage R²: 0.342 (topno), 0.101 (topbottom). Residuals have mean ≈ 0 and SD 4.47 / 4.60.
  - Macro controls are nominal levels (no transformation in the code).

## Dependent variables
- `rmrf` — market excess return, Fama–French, **in percent**, value-weighted.
- `ls_<char>` — monthly long-short return, **in decimals**, equal-weighted: mean return of decile 10 minus decile 1 of the characteristic. `ls_div` is payers minus non-payers.

## Firm characteristics (built in `01_build_firm_panel.do`)
| Variable | Formula (as coded) | Winsorized 1/99? | Used in sorts? |
|---|---|---|---|
| `me` | `abs(mthprc) * shrout` | no | yes |
| `be_me` | `(ceq * 1000) / me` | yes | yes |
| `ppe_a` | `ppent / at` | yes | no (descriptive statistics only) |
| `rd_a` | `xrd / at`; set to 0 if `xrd` missing and `at` present | yes | no (descriptive statistics only) |
| `ef_a` | `(sstk + dltis) / at` | yes | yes |
| `gs` | `(revt − revt[_n−1]) / revt[_n−1]`, within `gvkey`, computed **before** the monthly expansion | yes | yes |
| `age` | months between current month and the stock's first CRSP month (from the full-history file) | no | yes |
| `sigma` | row standard deviation of `mthret` over the current and 11 previous calendar months (`egen rowsd`) | yes | yes |
| `earn` | Compustat `ni` (level, not scaled) | no | yes |
| `div` | Compustat `dvc` (level) | no | binary: `div > 0` |

Winsorization: manual, by `_pctile` at the 1st/99th percentile, pooled over the whole panel.

## Other series
`sent_o` (BW orthogonalized index), `umd/smb/hml` (factors, percent), `recession` (NBER dummy, 31 of 302 months = 10.3%).
