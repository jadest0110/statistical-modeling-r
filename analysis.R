# Insurance claims and policy renewal: statistical modeling in R
# Adapted from the author's original coursework for portfolio presentation.
# Original model specifications and evaluation procedure retained.
# Run from the repository root: Rscript analysis.R data/claims.csv

# ---- Exploratory analysis and response transformation ----
args <- commandArgs(trailingOnly = TRUE)
data_path <- if (length(args) > 0L) args[1L] else file.path("data", "claims.csv")
if (!file.exists(data_path)) stop("Supply an authorized claims CSV; see README.md.")
if (!requireNamespace("statmod", quietly = TRUE)) stop("Install the statmod package first.")
claims <- read.csv(data_path, stringsAsFactors = TRUE)
required <- c("ClaimAmount", "Renewal", "Age", "Gender", "Region", "NumClaims",
              "RiskScore", "PolicyType", "CoverageLevel")
stopifnot(all(required %in% names(claims)), nrow(claims) == 1000L,
          !anyNA(claims[required]), all(claims$ClaimAmount > 0),
          all(claims$Renewal %in% c(0, 1)))
# Save diagnostic figures rather than relying on an interactive graphics device.
dir.create("results", showWarnings = FALSE)
pdf(file.path("results", "diagnostics.pdf"), width = 7, height = 5)

head(claims)
summary(claims$ClaimAmount)

hist(claims$ClaimAmount,
     breaks = 20,
     xlab = "Claim Amount ($)",
     main = "Distribution of Claim Amount",
     prob = TRUE)

lines(density(claims$ClaimAmount),
      col = "red", lwd = 2)

claims$sqrtClaim <- sqrt(claims$ClaimAmount)

hist(claims$sqrtClaim,
     breaks = 20,
     xlab = "Square Root of Claim Amount",
     main = "Distribution of Transformed Claim Amount",
     prob = TRUE)

lines(density(claims$sqrtClaim),
      col = "red", lwd = 2)

# ---- Risk score and transformed claim amount ----
plot(x = claims$RiskScore,
     y = claims$sqrtClaim,
     xlab = "Risk Score",
     ylab = "Square Root of Claim Amount",
     main = "Risk Score vs Transformed Claim Amount",
     pch = 16, col = "grey")

abline(lm(sqrtClaim ~ RiskScore, data = claims),
       col = "red", lwd = 2)

# ---- Baseline multiple linear regression ----
m0 <- lm(sqrtClaim ~ Age + NumClaims + RiskScore +
           Gender + Region + PolicyType + CoverageLevel,
         data = claims)

summary(m0)

# ---- Reduced linear regression ----
m_red <- lm(sqrtClaim ~ Age + RiskScore +
              PolicyType + CoverageLevel,
            data = claims)

summary(m_red)

# ---- Nested-model partial F-test ----
anova(m0, m_red)

# ---- Linear regression diagnostics ----
par(mfrow = c(1, 1))
plot(m_red)

# ---- Outlier, leverage and influence screening ----
n <- nobs(m_red)
p <- length(coef(m_red)) - 1

# Detect outliers
r <- rstandard(m_red)
outliers <- r[abs(r) > 3]
outliers

# Detect high leverage points
hat <- hatvalues(m_red)
lev <- hat[hat > 4 * (p + 1) / n]
lev

# Detect influential points
cooksd <- cooks.distance(m_red)
influential <- cooksd[cooksd > 4 / (n - p - 1)]
influential

# ---- Gamma regression with log link ----
gamma_g <- glm(ClaimAmount ~ Age + RiskScore +
                 PolicyType + CoverageLevel,
               family = Gamma(link = "log"),
               data = claims)

summary(gamma_g)

# ---- Full-sample prediction comparison ----
# Back-transform fitted values to dollars
# Original direct back-transformation; no retransformation bias correction.
pred_mred <- predict(m_red)^2
pred_gamma <- predict(gamma_g, type = "response")

# Define RMSE and MAE
rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

mae <- function(actual, predicted) {
  mean(abs(actual - predicted))
}

# Compare in-sample performance
results_a <- data.frame(
  Model = c("m_red", "gamma_g"),
  RMSE = c(rmse(claims$ClaimAmount, pred_mred),
           rmse(claims$ClaimAmount, pred_gamma)),
  MAE = c(mae(claims$ClaimAmount, pred_mred),
          mae(claims$ClaimAmount, pred_gamma))
)

results_a

# ---- Hold-out comparison of claim models ----
# Preserve the original row-ordered 80/20 split.
# Predictor selection was performed on the full data in the original coursework.
train <- claims[1:800, ]
test <- claims[801:1000, ]

# Refit both models
m_cv <- lm(sqrtClaim ~ Age + RiskScore +
             PolicyType + CoverageLevel,
           data = train)

gamma_cv <- glm(ClaimAmount ~ Age + RiskScore +
                  PolicyType + CoverageLevel,
                family = Gamma(link = "log"),
                data = train)

# Predictions for training data
pred_m_train <- predict(m_cv, newdata = train)^2
pred_g_train <- predict(gamma_cv, newdata = train,
                        type = "response")

# Predictions for test data
pred_m_test <- predict(m_cv, newdata = test)^2
pred_g_test <- predict(gamma_cv, newdata = test,
                       type = "response")

# Compare training and test performance
results_b <- data.frame(
  Model = c("m_cv", "gamma_cv"),
  Train_RMSE = c(
    rmse(train$ClaimAmount, pred_m_train),
    rmse(train$ClaimAmount, pred_g_train)),
  Train_MAE = c(
    mae(train$ClaimAmount, pred_m_train),
    mae(train$ClaimAmount, pred_g_train)),
  Test_RMSE = c(
    rmse(test$ClaimAmount, pred_m_test),
    rmse(test$ClaimAmount, pred_g_test)),
  Test_MAE = c(
    mae(test$ClaimAmount, pred_m_test),
    mae(test$ClaimAmount, pred_g_test))
)

results_b

# ---- Baseline logistic regression ----
g0 <- glm(Renewal ~ Age + NumClaims + RiskScore +
            Gender + Region + PolicyType + CoverageLevel,
          family = binomial(link = "logit"),
          data = claims)

summary(g0)

# ---- Reduced logistic regression ----
drop_g <- glm(Renewal ~ NumClaims + RiskScore +
                PolicyType + CoverageLevel,
              family = binomial(link = "logit"),
              data = claims)

summary(drop_g)

# Compare model goodness-of-fit
anova(drop_g, g0, test = "Chisq")
AIC(g0, drop_g)
BIC(g0, drop_g)

# ---- Grouped Pearson goodness-of-fit test ----
# Obtain predicted renewal probabilities
prob <- predict(drop_g, type = "response")

# Divide observations into 10 groups
group <- cut(rank(prob, ties.method = "first"),
             breaks = 10, labels = FALSE)

# Calculate observed and expected renewals
O <- as.numeric(tapply(claims$Renewal, group, sum))
E <- as.numeric(tapply(prob, group, sum))
N <- as.numeric(table(group))

# Display grouped results
group_results <- data.frame(
  Group = 1:10,
  N = N,
  Observed = O,
  Expected = E
)
group_results

# Pearson chi-square goodness-of-fit test
X2 <- sum((O - E)^2 / E +
            ((N - O) - (N - E))^2 / (N - E))

df <- 10 - 2
p_value <- pchisq(X2, df, lower.tail = FALSE)

X2
df
p_value

# ---- Logistic regression residual diagnostics ----
library(statmod)

# Predicted values
pi_hat <- predict(drop_g, type = "response")
eta_hat <- predict(drop_g, type = "link")

# Pearson and randomized quantile residuals
p <- residuals(drop_g, type = "pearson")

set.seed(303)
q <- qresid(drop_g)

par(mfrow = c(1, 1))

# Pearson Residuals vs Fitted Probabilities
plot(pi_hat, p,
     xlab = "Fitted Probability",
     ylab = "Pearson Residuals",
     main = "Pearson Residuals vs Fitted")
abline(h = 0, col = "red")

# Quantile Residuals vs Linear Predictor
scatter.smooth(eta_hat, q,
               xlab = "Linear Predictor",
               ylab = "Quantile Residuals",
               main = "Quantile Residuals vs Linear Predictor")

# Normal Q-Q Plot
qqnorm(q, main = "Normal Q-Q of Quantile Residuals")
qqline(q, col = "red")

# Density Plot
plot(density(q),
     main = "Density of Quantile Residuals",
     xlab = "Quantile Residuals")
curve(dnorm(x), add = TRUE, col = "red", lwd = 2)

# ---- Odds ratios and Wald confidence intervals ----
# Compute odds ratios
OR <- exp(coef(drop_g))

# Compute 95% confidence intervals
CI <- exp(confint.default(drop_g))

# Combine results
OR_table <- cbind(OR, CI)

# Report all predictors (excluding intercept)
round(OR_table[-1, ], 4)

# ---- Stepwise selection by AIC and BIC ----
n <- nobs(g0)

# Stepwise selection using AIC
sel_g <- step(g0, direction = "both", k = 2)

# Stepwise selection using BIC
sel_g_bic <- step(g0, direction = "both", k = log(n))

# Report selected variables
formula(sel_g)
formula(sel_g_bic)
formula(drop_g)

# Compare AIC and BIC
AIC(g0, drop_g, sel_g, sel_g_bic)
BIC(g0, drop_g, sel_g, sel_g_bic)

# ---- Illustrative policyholder predictions ----
# Create two new observations
new_customers <- data.frame(
  Age = c(52, 52),
  NumClaims = c(1, 5),
  RiskScore = c(0.9, 3.2),
  Gender = c("M", "M"),
  Region = c("West", "West"),
  PolicyType = c("Home", "Home"),
  CoverageLevel = c("BasicPlus", "BasicPlus")
)

rownames(new_customers) <- c("Low-risk", "High-risk")

# Show the full data frame
new_customers

# Predict renewal probabilities
predicted <- predict(drop_g,
                     newdata = new_customers,
                     type = "response")

predicted

# Save key numerical outputs and close the graphics device.
write.csv(results_a, file.path("results", "full_sample_metrics.csv"), row.names = FALSE)
write.csv(results_b, file.path("results", "holdout_metrics.csv"), row.names = FALSE)
write.csv(group_results, file.path("results", "renewal_grouped_fit.csv"), row.names = FALSE)
write.csv(OR_table, file.path("results", "renewal_odds_ratios.csv"))
write.csv(data.frame(Profile = names(predicted), Probability = unname(predicted)),
          file.path("results", "illustrative_predictions.csv"), row.names = FALSE)
invisible(dev.off())
