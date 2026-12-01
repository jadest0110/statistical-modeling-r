# Data access

The original course-provided `claims.csv` is not included. Obtain an authorized copy before running the analysis. No permission to redistribute the original data is assumed.

Expected schema: `ClaimAmount`, `Renewal`, `Age`, `Gender`, `Region`, `NumClaims`, `RiskScore`, `PolicyType`, `CoverageLevel`. The original analysis uses 1,000 complete observations, positive claim amounts, and a binary 0/1 renewal outcome. Preserve the original row order for the reported 800/200 split.

Place an authorized copy at `data/claims.csv` or pass its path as the first argument to `analysis.R`.
