# Full results

N = 290 unless stated. Standard errors in parentheses, p-values in brackets. All results are in-sample. Known issues E1–E12 are listed in the main [README](../README.md#known-issues) and apply here.

`gap_topno_T` is the main gap, `gap_topbottom_T` the second gap, `sent_o` the Baker–Wurgler index, and L12 a 12-month lag.

## H1: market excess return `rmrf` (percent), Newey–West lag 12
| Specification | Coefficient on gap (L12) | SE | t | p | `sent_o` (L12) coef (SE) [p] | R² / Adj. R² |
|---|---|---|---|---|---|---|
| Raw `topno` alone | −0.1263 | 0.0403 | −3.13 | .002 | — | 0.0218 / 0.0184 |
| Raw `topbottom` alone | −0.1242 | 0.0480 | −2.59 | .010 | — | 0.0167 / 0.0133 |
| `gap_topno_T` alone | −0.1027 | 0.0489 | −2.10 | .037 | — | 0.0091 / 0.0057 |
| `gap_topno_T` + `sent_o` | −0.1315 | 0.0494 | −2.66 | .008 | −1.0896 (0.2799) [<.001] | 0.0346 / 0.0279 |
| `gap_topbottom_T` alone | −0.1046 | 0.0458 | −2.28 | .023 | — | 0.0104 / 0.0070 |
| `gap_topbottom_T` + `sent_o` | −0.1324 | 0.0489 | −2.71 | .007 | −1.0988 (0.2776) [<.001] | 0.0363 / 0.0296 |
| `sent_o` alone | not recorded (only R² printed) | | | | | 0.0201 / 0.0167 |

- With plain OLS standard errors the same coefficients are less significant. Gap coefficient, OLS SE [p]: `gap_topno_T` alone 0.0631 [.105]; `gap_topno_T` + `sent_o` 0.0633 [.039] (`sent_o` 0.3958 [.006]); `gap_topbottom_T` alone 0.0600 [.082]; `gap_topbottom_T` + `sent_o` 0.0601 [.028] (`sent_o` 0.3956 [.006]).
- Economic size (derived): 0.1027 × SD of `gap_topno_T` (4.47) ≈ 0.46 percentage points of monthly excess return per one-SD larger gap, 12 months earlier. Mean `rmrf` is 0.63 percent per month.
- Correlations: `gap_topno_T` vs `rmrf` −0.02; `gap_topno_T` vs `sent_o` −0.17; `sent_o` vs `rmrf` −0.17.

## First stage: orthogonalization (N = 302; OLS standard errors)
| | `topno` | `topbottom` |
|---|---|---|
| `indprod` | 0.503 (0.073)\*\*\* | 0.330 (0.075)\*\*\* |
| `consdur` | 0.001 (0.002) | −0.001 (0.002) |
| `consnon` | 0.001 (0.003) | 0.006 (0.004) |
| `consserv` | −0.002 (0.001)\*\*\* | −0.002 (0.001)\*\* |
| `recession` | −4.553 (0.895)\*\*\* | −1.962 (0.921)\*\* |
| constant | −22.836 (6.321)\*\*\* | −22.584 (6.505)\*\*\* |
| R² / Adj. R² | 0.342 / 0.331 | 0.101 / 0.086 |

## H1 robustness inside the aggregate model
**Recession interaction** (N = 290): `gap_T` −0.1335 (0.0508) [.009]; `sent_o` L12 −0.8828 (0.3229) [.007]; `recession` −2.4556 (1.1683) [.036]; interaction `gap_T × recession` 0.4595 (0.3325) [.168]; constant 0.9335 (0.1974); R² 0.0607, Adj. 0.0475. The interaction is not significant.

**Subsamples** (`rmrf` on `gap_topno_T` L12, alone):
| Window | N | Coefficient (SE) | p |
|---|---|---|---|
| 1998m11–2003m12 | 50 | −0.2173 (0.1014) | .037 |
| 2004m1–2008m12 | 60 | +0.1539 (0.1547) | .324 |
| 2009m1–2013m12 | 60 | −0.1461 (0.1028) | .161 |
| 2014m1–2018m12 | 60 | −0.0478 (0.0650) | .465 |
| 2019m1–2023m12 | 60 | −0.1502 (0.1427) | .297 |

Only the first window is significant, and the sign flips in 2004–2008.

## H2: cross-section of long-short portfolios (`ls_`, decimals; N = 290)
Entries are `coef (se) [p]`; \*, \*\*, \*\*\* = 10%, 5%, 1%.

**Baker–Wurgler replication: `sent_o` (L12) as the only sentiment variable**
| Portfolio (D10-D1) | sent_o(t-12) alone: coef (se) [p] | + RMRF SMB HML UMD: coef (se) [p] | R² alone | R² with factors |
|---|---|---|---|---|
| me (size) | 0.0127 (0.0070) [0.071]\* | 0.0138 (0.0076) [0.070]\* | 0.0178 | 0.2796 |
| age | 0.0053 (0.0031) [0.090]\* | 0.0027 (0.0037) [0.472] | 0.0051 | 0.6276 |
| sigma (volatility) | 0.0057 (0.0110) [0.608] | 0.0192 (0.0078) [0.014]\*\* | 0.0006 | 0.6873 |
| earn (net income, level) | 0.0048 (0.0040) [0.229] | 0.0013 (0.0036) [0.723] | 0.0024 | 0.6595 |
| div (payer vs non-payer) | 0.0055 (0.0025) [0.029]\*\* | 0.0028 (0.0022) [0.213] | 0.0068 | 0.6622 |
| be_me (book-to-market) | -0.0079 (0.0030) [0.009]\*\*\* | -0.0069 (0.0035) [0.052]\* | 0.0090 | 0.5696 |
| ef_a (external finance / assets) | -0.0089 (0.0026) [0.001]\*\*\* | -0.0055 (0.0030) [0.066]\* | 0.0186 | 0.5620 |
| gs (sales growth) | -0.0021 (0.0020) [0.295] | -0.0006 (0.0016) [0.725] | 0.0023 | 0.1361 |

**Main gap: `gap_topno_T` (L12)** (in columns 3–4 `sent_o` is contemporaneous, see Known issue E1)
| Portfolio (D10-D1) | (1) gap alone | (2) gap + RMRF SMB HML UMD | (3) gap + sent_o | (4) gap + sent_o + RMRF SMB HML UMD | R² of (2) |
|---|---|---|---|---|---|
| me (size) | 0.0004 (0.0011) [0.730] | -0.0000 (0.0011) [0.966] | 0.0000 (0.0010) [0.962] | -0.0003 (0.0011) [0.795] | 0.2591 |
| age | 0.0008 (0.0007) [0.273] | 0.0003 (0.0004) [0.550] | 0.0004 (0.0006) [0.519] | 0.0002 (0.0004) [0.707] | 0.6269 |
| sigma (volatility) | -0.0034 (0.0024) [0.157] | -0.0004 (0.0014) [0.774] | -0.0030 (0.0024) [0.222] | -0.0008 (0.0015) [0.605] | 0.6810 |
| earn (net income, level) | 0.0014 (0.0008) [0.082]\* | 0.0003 (0.0005) [0.588] | 0.0011 (0.0008) [0.155] | 0.0002 (0.0005) [0.653] | 0.6596 |
| div (payer vs non-payer) | 0.0009 (0.0008) [0.259] | 0.0002 (0.0004) [0.587] | 0.0006 (0.0007) [0.420] | 0.0002 (0.0005) [0.651] | 0.6610 |
| be_me (book-to-market) | 0.0004 (0.0011) [0.689] | 0.0001 (0.0007) [0.863] | 0.0005 (0.0011) [0.651] | 0.0003 (0.0007) [0.708] | 0.5631 |
| ef_a (external finance / assets) | 0.0002 (0.0006) [0.757] | 0.0006 (0.0004) [0.092]\* | 0.0005 (0.0005) [0.310] | 0.0007 (0.0004) [0.065]\* | 0.5588 |
| gs (sales growth) | 0.0007 (0.0004) [0.108] | 0.0006 (0.0004) [0.132] | 0.0008 (0.0005) [0.072]\* | 0.0007 (0.0004) [0.125] | 0.1444 |

**Secondary gap: `gap_topbottom_T` (L12)** (`sent_o` is contemporaneous here too)
| Portfolio (D10-D1) | (1) gap alone | (2) gap + RMRF SMB HML UMD | (3) gap + sent_o | (4) gap + sent_o + RMRF SMB HML UMD | R² of (2) |
|---|---|---|---|---|---|
| me (size) | -0.0003 (0.0008) [0.743] | -0.0008 (0.0009) [0.355] | -0.0003 (0.0008) [0.756] | -0.0008 (0.0009) [0.359] | not computed |
| age | 0.0006 (0.0006) [0.282] | 0.0001 (0.0004) [0.855] | 0.0006 (0.0006) [0.266] | 0.0001 (0.0004) [0.833] | not computed |
| sigma (volatility) | -0.0040 (0.0023) [0.080]\* | -0.0008 (0.0015) [0.590] | -0.0040 (0.0023) [0.085]\* | -0.0008 (0.0014) [0.593] | not computed |
| earn (net income, level) | 0.0013 (0.0008) [0.086]\* | 0.0001 (0.0005) [0.813] | 0.0014 (0.0008) [0.085]\* | 0.0001 (0.0005) [0.804] | not computed |
| div (payer vs non-payer) | 0.0008 (0.0007) [0.289] | 0.0001 (0.0004) [0.760] | 0.0008 (0.0007) [0.294] | 0.0001 (0.0004) [0.754] | not computed |
| be_me (book-to-market) | 0.0005 (0.0011) [0.672] | 0.0004 (0.0007) [0.590] | 0.0005 (0.0011) [0.672] | 0.0003 (0.0006) [0.590] | not computed |
| ef_a (external finance / assets) | 0.0001 (0.0004) [0.856] | 0.0006 (0.0003) [0.054]\* | 0.0001 (0.0004) [0.894] | 0.0006 (0.0003) [0.058]\* | not computed |
| gs (sales growth) | 0.0005 (0.0005) [0.332] | 0.0004 (0.0005) [0.387] | 0.0005 (0.0005) [0.336] | 0.0004 (0.0005) [0.389] | not computed |

Reading across the grid: for `gap_topno_T`, 4 of 32 coefficients are significant at 10% (`earn` alone .082; `ef_a` with factors .092; `gs` with `sent_o` .072; `ef_a` with `sent_o` + factors .065) and none at 5%. For `gap_topbottom_T`, 6 of 32 are at 10% (`sigma` ×2 at .080/.085, `earn` ×2 at .086/.085, `ef_a` ×2 with factors at .054/.058) and none at 5%. The only 5% result for either gap is in a fifth, multicollinear variant: `gap_topbottom_T` controlling for its own raw components, `gs` (−0.0018, p = .029).
The Baker–Wurgler replication with `sent_o` alone is significant at 5% or better for `div` (.029), `be_me` (.009) and `ef_a` (.001); with the four factors, `sigma` is significant (.014) and `be_me` (.052), `ef_a` (.066) and `me` (.070) are at 10%. Gap-model R² is dominated by the four factors (for example 0.56–0.68 for `age`, `sigma`, `earn`, `div`, `be_me`, `ef_a`).
Subsamples on `ls_me` (`gap_topno_T`, L12, N = 50/60/60/60/60): coefficients 0.0042 [.053], 0.0011 [.601], 0.0006 [.403], 0.0018 [.223], −0.0029 [.177].

**Gap with its own raw components** (`gap_T`, `sentiment_topthird`, `sentiment_nostock` or `_bottomthird`, all L12): no gap coefficient is significant for the topno gap; VIFs of 25–28 mean this is not an informative robustness test.

## Stationarity (ADF, 12 lags; 5% critical value −2.878)
| Series | Z(t) | p | Series | Z(t) | p |
|---|---|---|---|---|---|
| `topno` | −3.615 | .0055 | `ls_me` | −3.002 | .0347 |
| `topbottom` | −3.251 | .0172 | `ls_age` | −4.839 | <.0001 |
| `gap_topno_T` | −5.359 | <.0001 | `ls_sigma` | −4.807 | .0001 |
| `gap_topbottom_T` | −3.417 | .0104 | `ls_earn` | −4.835 | <.0001 |
| `sent_o` | −4.082 | .0010 | `ls_div` | −5.307 | <.0001 |
| `rmrf` | −4.548 | .0002 | `ls_be_me` | −3.716 | .0039 |
| | | | `ls_ef_a` | −3.917 | .0019 |
| | | | `ls_gs` | −3.695 | .0042 |

(Number of observations in each ADF test: 289.)
