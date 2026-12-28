# Data

**No data files are included.** CRSP, Compustat and the CRSP/Compustat Merged link table are licensed through WRDS and must not be redistributed, not even as a sample. Files derived from them are also left out.

"Not recorded" below means that the original setting could not be recovered, so an exact replication is not guaranteed.

## 1. Licensed data (WRDS subscription required)

Download as CSV and save under exactly these names in `raw_wrds/` in the repository root (ignored by git).

| File | WRDS source | Columns needed | Original size |
|---|---|---|---|
| `crsp_a_stock.csv` | CRSP Monthly Stock File (CIZ format) | `permno`, `mthcaldt`, `mthprc`, `mthret`, `shrout`, `securitytype`, `securitysubtype` | 3,304,868 rows |
| `comp_na_daily_all.csv` | Compustat North America, Fundamentals **Annual** (despite the file name) | `gvkey`, `datadate`, `at`, `ceq`, `ppent`, `dvc`, `ni`, `revt`, `xrd`, `dltis`, `sstk` | 448,239 rows |
| `crsp_comp_link.csv` | CRSP/Compustat Merged, link table | `gvkey`, `lpermno`, `linkprim`, `linkdt`, `linkenddt` | 32,814 rows |
| `crsp_date_correction.csv` | CRSP monthly file, **full history**, identifier and date only | `permno`, `mthcaldt` | 5,307,138 rows |

- Dates must be text in year-month-day order. The code reads them with `date(..., "YMD")`.
- Do not open the CRSP files in Excel: it cuts them off at about 1.05 million rows.
- **Not recorded:** date range and Compustat query filters (`indfmt`, `datafmt`, `consol`).

## 2. Public data

| Source | Series | Name in the code | Where |
|---|---|---|---|
| University of Michigan, Surveys of Consumers | Sentiment index by stock ownership: stockholders in three groups by equity wealth, and non-owners | `sentiment_topthird`, `sentiment_middlethird`, `sentiment_bottomthird`, `sentiment_nostock` | https://data.sca.isr.umich.edu |
| Kenneth R. French Data Library | Fama–French factors, from the **five-factor** file, monthly, percent | `rmrf`, `smb`, `hml`, `rf` | https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/data_library.html |
| Kenneth R. French Data Library | Momentum factor (separate file), monthly, percent | `umd` | same page |
| Jeffrey Wurgler, NYU Stern | Baker–Wurgler sentiment index, raw and orthogonalized, 1965–2023 | `sent`, `sent_o` | https://pages.stern.nyu.edu/~jwurgler/ |
| FRED, INDPRO | Industrial production | `indprod` | https://fred.stlouisfed.org/series/INDPRO |
| FRED, PCEDG | Consumption, durables | `consdur` | https://fred.stlouisfed.org/series/PCEDG |
| FRED, PCEND | Consumption, nondurables | `consnon` | https://fred.stlouisfed.org/series/PCEND |
| FRED, PCES | Consumption, services | `consserv` | https://fred.stlouisfed.org/series/PCES |
| FRED, USREC | NBER recession dummy | `recession` | https://fred.stlouisfed.org/series/USREC |

- FRED series are used as nominal levels, without transformation.
- Only the market, size and value factors are used from the five-factor file. Its size factor is built differently from the one in the three-factor file.
- **May 2003 is interpolated.** The four Michigan sentiment series have no value for that month in the source. It was filled with the mean of April and June 2003.
- **Not recorded:** whether the Michigan series are three-month moving averages.
- **Free to download does not mean free to republish.** The Michigan survey site asks for written consent before its data are redistributed ([agreement](https://data.sca.isr.umich.edu/agreement.php)). Check the other providers' terms as well.

## 3. Manual step: `main_excel.xlsx`

After step 2 and before step 3, assemble one Excel file in the repository root:

- **Sheet name:** `Stock Ownership Data`, variable names in the first row.
- **Rows:** one per month, November 1998 to December 2023 (302 rows).
- **Date column:** `dateofsurvey`, stored as an Excel date.
- **Columns the scripts use:** the names in the table above.

The original file also held the monthly firm-level means exported by step 2 and several columns that no script uses. There is no script or written record of this assembly (Known issue E9).

## 4. Files created by the scripts

The scripts write `.dta`, `.csv`, `.rtf`, `.png`, `.gph` and log files to the root and to `logs/`, `figures/` and `temp_data/`. All are ignored by git, except the selected files in `tables/` and `figures/`, because many contain or are derived from licensed data.
