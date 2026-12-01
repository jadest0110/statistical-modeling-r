# Insurance Claims and Policy Renewal: Statistical Modeling in R

An undergraduate statistical modeling project exploring two insurance analytics questions: how policy characteristics relate to claim amounts, and how customer risk and policy attributes relate to renewal probability. The emphasis is on model specification, statistical inference, diagnostic assessment, and empirical comparison rather than model complexity alone.

## Data and objectives

The original course-provided dataset contains 1,000 policy-level observations and nine variables, with no missing values in the supplied file. The outcomes are `ClaimAmount` (positive continuous, in dollars) and `Renewal` (binary). Predictors include age, previous claim count, risk score, gender, region, policy type, and coverage level.

## Methodology

### Claim amount modeling

- Examined the response distribution and applied a square-root transformation to reduce right skewness.
- Fitted baseline and reduced multiple linear regression (MLR) models; used coefficient screening, overall and partial F-tests, and residual and influence diagnostics.
- Fitted a Gamma generalized linear model (GLM) with a log link using the same retained predictors: age, risk score, policy type, and coverage level.
- Compared dollar-scale RMSE and MAE using full-sample fits and a row-ordered 800/200 train/test split.

### Policy renewal modeling

- Fitted baseline and reduced binomial GLMs with a logit link.
- Compared nested models using a likelihood-ratio test and information criteria; performed stepwise AIC and BIC selection.
- Evaluated grouped goodness of fit and Pearson and randomized quantile residuals.
- Estimated odds ratios with 95% Wald confidence intervals and predicted renewal probabilities for two hypothetical policyholders.

## Selected results

### Claim amount prediction

The following values are from the original coursework report (USD).

| Model | Full-sample RMSE | Full-sample MAE | Train RMSE | Train MAE | Test RMSE | Test MAE |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Square-root MLR | 2,084.44 | 1,605.36 | 2,089.64 | 1,607.38 | **2,062.64** | **1,600.25** |
| Gamma GLM (log link) | 2,181.23 | 1,672.37 | 2,171.63 | 1,672.62 | 2,221.63 | 1,678.59 |

The transformed linear model produced lower prediction errors in this particular split. Its test RMSE was approximately 7.2% lower than that of the Gamma GLM.

### Renewal modeling

The preferred explanatory logistic model retained previous claim count, risk score, policy type, and coverage level. The grouped Pearson goodness-of-fit test gave a statistic of 8.5733 (8 degrees of freedom, p = 0.3796), with no statistically significant evidence of lack of fit under this test. AIC retained the same predictors, whereas BIC excluded coverage level.

| Predictor | Odds ratio | 95% Wald CI |
| --- | ---: | --- |
| Previous claim count (one additional claim) | 0.7785 | 0.6948–0.8723 |
| Risk score (one-unit increase) | 0.6805 | 0.5697–0.8128 |
| Home vs. Auto insurance | 1.4773 | 1.0718–2.0362 |

Holding the other predictors constant, an additional prior claim was associated with approximately 22.2% lower renewal odds. Two hypothetical profiles with different risk scores and previous claim counts yielded fitted renewal probabilities of 70.55% and 26.63%, respectively. These are illustrative model predictions, not causal estimates or observed outcomes.

## Limitations

- The original predictor screening preceded the train/test split, so test results may be optimistic; an independent validation should perform all model selection using training data alone.
- Directly squaring fitted values from the transformed MLR does not generally estimate the conditional mean on the original scale without a retransformation correction.
- The claim-model comparison uses one ordered split, and renewal diagnostics are in-sample; external predictive validity remains untested.
- The analysis is associational and does not establish causal effects of policy characteristics on renewal.

## Repository structure

```text
analysis.R       # Original analysis adapted for portable execution
README.md        # Project overview, results and limitations
data/README.md   # Data access and schema
.gitignore       # Excludes raw data and generated outputs
```

## Running the analysis

Requires R and the `statmod` package. Install the package in R if needed:

```r
install.packages("statmod")
```

With an authorized copy of the original dataset available, run from the repository root:

```sh
Rscript analysis.R data/claims.csv
```

The script writes diagnostic plots and summary tables to a local `results/` directory. The dataset is not redistributed here; exact reproduction requires access to the original data. The reported results are from the original coursework; the adapted script has not been rerun in an R environment as part of this portfolio preparation.

## Project context

Originally completed as an independent undergraduate statistical modeling coursework project. The portfolio adaptation preserves the original analysis and model choices, with changes to file paths, comments, output handling, and presentation. No new experimental results are claimed.
