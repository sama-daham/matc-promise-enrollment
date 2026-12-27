# Did free community college raise enrollment in Milwaukee?
 
Milwaukee Area Technical College (MATC) began offering free tuition to eligible new high school graduates, starting with the class of 2016. This project uses difference-in-differences in R to estimate how the MATC Promise changed where Milwaukee Public Schools graduates went after high school.
 
## Findings
 
I estimate that Promise raised the share of Milwaukee graduates going straight to a public two-year college by about 8 percentage points. That share averaged about 7% for the classes of 2011-2015 (pre-Promise) and hit 16% for the class of 2016, the first class eligible for Promise. I compared Milwaukee with Racine, Kenosha, Madison, and Green Bay, where enrollment rose about 1 point over the same period and no similar program existed yet for the class of 2016. Milwaukee's jump was the largest of 54 districts (p = 0.02), and enrollment stayed near 14% through the class of 2019.
 
Some students appear to be new to college, while others would likely have gone to a four-year school and were diverted to two-year colleges. These estimates are much less certain (p = 0.31 for any college).
 
![Trends in two-year college enrollment](output/chart1_trends.png)
 
![Milwaukee's change compared with other districts](output/chart2_permutation.png)
 
| Outcome | Estimated effect (percentage points) | Permutation p-value |
|---|---|---|
| Public two-year college | +8.3 | 0.02 |
| Any college | +5.7 | 0.31 |
| Four-year college | -1.3 | 0.50 |
 
## Method
 
- **Outcome:** first-fall college enrollment as a share of on-time high school graduates, by district and graduating class
- **Main estimate:** regression with district and year fixed effects, weighted by number of graduates, classes of 2011-2016
- **Permutation test:** Milwaukee's 2016 change ranked against districts with 200+ graduates a year, leaving out other districts in the Milwaukee, Ozaukee, Washington, and Waukesha county area
 
## Limitations
 
- The comparison districts gained their own programs starting with the class of 2017, so only one year gives a clean comparison.
- Before Promise, two-year enrollment was rising faster in the comparison districts than in Milwaukee. If those trends had continued, the estimate probably understates the effect.
- Other changes in Milwaukee around 2016, such as outreach that came with Promise or changes in which schools students attended, could explain part of the increase.
- The state reports known errors in its 2015-16 graduation data. The number of two-year enrollees itself also rose, from 223 to 503, so those errors can't explain the whole jump.
- The data cover public schools only, and "public two-year college" includes colleges other than MATC.
 
## Data
 
Wisconsin Department of Public Instruction, WISEdash data files by year: https://dpi.wi.gov/wisedash/public/download-files/year (downloaded December 27, 2026). The analysis and conclusions are mine, not DPI's.
 
The data files are not in this repo. To reproduce the results, download these for 2010-11 through 2018-19 and put the CSVs in `data/raw` (skip the `layout` files):
 
- `hs_completion_certified`
- `postsecondary_enrollment_current`
 
## How to run
 
Install the packages once:
 
```r
install.packages(c("dplyr", "readr", "ggplot2"))
```
 
Then run the scripts in order:
 
1. `R/01_clean.R` builds one table by district, year, and student group
2. `R/02_chart.R` makes the trends chart
3. `R/03_did.R` runs the regression and permutation test
 