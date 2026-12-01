# Insurance Claims and Policy Renewal: Statistical Modeling in R

This project uses 1,000 insurance policy records to address two questions: how accurately can we estimate claim amounts, and which policy characteristics are associated with renewal? It combines multiple linear regression, generalized linear models (GLMs), statistical inference, and predictive evaluation.

## Key findings

- A square-root-transformed linear model achieved a **7.2% lower test RMSE** than the Gamma GLM in the original 80/20 split.
- Previous claims and higher risk scores were associated with lower renewal odds, controlling for the other retained predictors.

## 1. Claim amount modeling

### Exploratory analysis and model specification

The original claim amounts are right-skewed. A square-root transformation produces a more symmetric response distribution, motivating a transformed multiple linear regression (MLR) model.

![Claim amount distributions before and after square-root transformation](figures/claim_distributions.png)

The baseline model considered age, prior claim count, risk score, gender, region, policy type, and coverage level. Coefficient screening and nested F-tests supported a reduced model retaining age, risk score, policy type, and coverage level. A Gamma GLM with a log link was fitted using the same predictors as an alternative for positive, continuous claims.

### Predictive evaluation

Both models were compared on the original dollar scale using an ordered 800/200 train/test split. The square-root MLR achieved a test RMSE of $2,062.64 and MAE of $1,600.25, versus $2,221.63 and $1,678.59 for the Gamma GLM.

![Comparison of test-set RMSE and MAE](figures/claim_test_errors.png)

The transformed linear model performed better on both metrics in this split. Residual and influence diagnostics broadly supported the linear specification, although tail deviations and mild heteroscedasticity warranted caution.

## 2. Policy renewal modeling

A binomial GLM with a logit link was used to model renewal probability. Likelihood-ratio tests and stepwise information-criterion selection supported a reduced explanatory model containing previous claim count, risk score, policy type, and coverage level. AIC retained all four predictors, whereas BIC excluded coverage level.

![Estimated renewal odds ratios with 95% Wald confidence intervals](figures/renewal_odds_ratios.png)

The odds ratio for an additional prior claim is 0.7785 (95% CI: 0.6948–0.8723), corresponding to approximately 22.2% lower renewal odds, holding other predictors constant. The odds ratio for a one-unit increase in risk score is 0.6805 (95% CI: 0.5697–0.8128). The grouped Pearson goodness-of-fit test found no significant evidence of lack of fit (p = 0.3796); randomized quantile residuals were approximately normal, with minor deviations.

Two hypothetical policyholders with different prior claim counts and risk scores yielded fitted renewal probabilities of 70.55% and 26.63%. These associations may inform retention analysis, subject to external validation.

## Limitations

- Predictor screening preceded the train/test split, potentially making the reported test errors optimistic. Future validation should perform selection on training data alone.
- Squaring fitted values from the transformed MLR does not generally recover the conditional mean on the dollar scale without a retransformation correction.
- The claim comparison uses one ordered split; renewal diagnostics are in-sample. Predictive performance on new policyholders remains untested.
- Estimated associations are not causal effects.

## Running the analysis

Install R and the `statmod` package (`install.packages("statmod")`). With an authorized copy of the original dataset, run from the repository root:

```sh
Rscript analysis.R data/claims.csv
```

- `analysis.R`: modeling, diagnostics, and evaluation.
- `data/README.md`: data access and input schema.
- `figures/`: selected original and report-based visualizations.

The script writes diagnostic plots and summary tables to `results/`. The original dataset is not redistributed; exact replication requires authorized data access. The portfolio script has not been rerun in an R environment during this preparation.

## Project context

Originally completed as independent undergraduate statistical modeling coursework. The original model choices and reported results are retained. The distribution panel was extracted from the original report; the prediction-error and odds-ratio charts were drawn from its reported numerical tables with AI-assisted presentation. No new model fits or experimental results are claimed. Share data-derived figures only where permitted.
