# Independently reconstruct the analysis with CSVs and QR regression.
base <- read.csv("data/cleaned_county_data.csv",colClasses=c(county_fips="character"))
acs <- read.csv("data/external/acs_income_2016.csv",colClasses=c(county_fips="character"))
bls <- read.csv("data/external/bls_unemployment_2016.csv",colClasses=c(county_fips="character"))
x <- merge(merge(base,acs,by="county_fips"),bls,by="county_fips")
stopifnot(nrow(x)==3133,!anyDuplicated(x$county_fips))
y <- x$res_elec_mwh_pc
Z <- model.matrix(~factor(climate_zone),x)
X <- cbind(Z,x$median_household_income/10000,x$unemployment_rate_pct)
a <- lm.fit(Z,y); b <- lm.fit(X,y)
rss <- c(sum(a$residuals^2),sum(b$residuals^2))
total <- sum((y-mean(y))^2)
out <- "outputs/final_economic_climate_zone"
fit <- read.csv(file.path(out,"model_fit.csv"))
block <- read.csv(file.path(out,"economic_block.csv"))
coef <- read.csv(file.path(out,"economic_slopes.csv"))
coef <- subset(coef,model=="primary")
same <- function(x,y) stopifnot(isTRUE(all.equal(as.numeric(x),as.numeric(y),tolerance=1e-10)))
same(fit$r2,1-rss/total)
same(block$delta_r2,(rss[1]-rss[2])/total)
same(block$partial_r2,(rss[1]-rss[2])/rss[1])
same(block$F,((rss[1]-rss[2])/2)/(rss[2]/b$df.residual))
same(tail(b$coefficients,2),coef$estimate)
Q <- qr.Q(b$qr)
se <- sqrt(diag(solve(crossprod(X)) %*% crossprod(X*b$residuals/(1-rowSums(Q^2))) %*% solve(crossprod(X))))
same(coef$hc3_high,tail(b$coefficients + qt(.975,b$df.residual)*se,2))
same(coef$hc3_low,tail(b$coefficients - qt(.975,b$df.residual)*se,2))
cat("PASS: separate CSV join and QR refits reproduce sample, fit, block test, slopes and HC3 intervals.\n")
# Check follow-up comparisons using CSV joins and independently constructed designs.
S <- model.matrix(~factor(state_abbr), x)[, -1, drop = FALSE]
XS <- cbind(X, S)
state_reduced <- lm.fit(cbind(Z, S), y)
state_full <- lm.fit(XS, y)
zi <- model.matrix(~factor(climate_zone) *
  (I(median_household_income/10000) + unemployment_rate_pct), x)
interacted <- lm.fit(zi, y)
followup <- read.csv(file.path(out, "followup_model_comparison.csv"))
rsq <- function(fit) 1 - sum(fit$residuals^2) / total
same(followup$reduced_r2, c(rsq(a), rsq(state_reduced), rsq(b)))
same(followup$full_r2, c(rsq(b), rsq(state_full), rsq(interacted)))
clustered <- read.csv(file.path(out, "state_cluster_slopes.csv"))
group <- split(seq_along(y), x$state_abbr)
for (model_name in unique(clustered$model)) {
  state <- model_name == "zone_state_plus_economics"
  M <- if (state) XS else X
  fit <- if (state) state_full else b
  V <- solve(crossprod(M))
  meat <- Reduce(`+`, lapply(group, function(i) {
    score <- crossprod(M[i, , drop = FALSE], fit$residuals[i])
    tcrossprod(score)
  }))
  G <- length(group)
  se <- sqrt(diag(V %*% meat %*% V) * G/(G-1) * (nrow(M)-1)/fit$df.residual)[9:10]
  # Economic columns follow the eight zone design columns in both designs.
  coef <- fit$coefficients[9:10]
  rows <- clustered[clustered$model == model_name, ]
  stopifnot(all(rows$states == G))
  same(rows$estimate, coef)
  same(rows$cluster_low, coef - qt(.975, G-1)*se)
  same(rows$cluster_high, coef + qt(.975, G-1)*se)
}
cat("PASS: separate calculations reproduce state and zone follow-up fit and clustered intervals.\n")
