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
reference <- function(observed, rounded) stopifnot(all(abs(observed-rounded) < 5.1e-9))
reference(fit$r2,c(.198418710,.262230144))
same(fit$rss,rss)
residual_df <- c(a$df.residual,b$df.residual)
same(fit$residual_df,residual_df)
same(fit$model_df,c(a$rank,b$rank)-1)
same(fit$adjusted_r2,1-(rss/residual_df)/(total/(length(y)-1)))
same(fit$residual_se_mwh_person,sqrt(rss/residual_df))
reference(c(block$delta_r2,block$partial_r2,tail(b$coefficients,2)),
  c(.063811434,.079606940,-.253998904,-.135535395))
stopifnot(abs(block$F-135.057773) < 5.1e-7)
same(c(block$numerator_df,block$denominator_df),c(2,3123))
same(block$p_ols,pf(block$F,2,3123,lower.tail=FALSE))
classical_se <- tail(sqrt(diag(chol2inv(qr.R(b$qr)))*rss[2]/b$df.residual),2)
same(coef$se_ols,classical_se)
same(coef$t_ols,coef$estimate/classical_se)
same(coef$p_ols,2*pt(-abs(coef$t_ols),b$df.residual))
same(coef$ols_low,coef$estimate-qt(.975,b$df.residual)*classical_se)
same(coef$ols_high,coef$estimate+qt(.975,b$df.residual)*classical_se)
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
same(followup$delta_r2,followup$full_r2-followup$reduced_r2)
reference(followup$delta_r2[2],.001579150)
pairs <- list(list(a,b),list(state_reduced,state_full),list(b,interacted))
for (i in seq_along(pairs)) {
  small <- pairs[[i]][[1]]; large <- pairs[[i]][[2]]
  ndf <- small$df.residual-large$df.residual
  ss <- sum(large$residuals^2)
  F <- ((sum(small$residuals^2)-ss)/ndf)/(ss/large$df.residual)
  same(c(followup$numerator_df[i],followup$denominator_df[i],followup$F[i]),
       c(ndf,large$df.residual,F))
  same(followup$p_ols[i],pf(F,ndf,large$df.residual,lower.tail=FALSE))
}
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
  stopifnot(all(rows$clusters == G))
  same(rows$estimate, coef)
  same(rows$cluster_low, coef - qt(.975, G-1)*se)
  same(rows$cluster_high, coef + qt(.975, G-1)*se)
}
cat("PASS: separate calculations reproduce state and zone follow-up fit and clustered intervals.\n")


# Rebuild the missingness comparison through a separate join.
all <- merge(merge(base, acs, by = "county_fips", all.x = TRUE), bls,
             by = "county_fips", all.x = TRUE)
in_model <- all$county_fips %in% x$county_fips
excluded <- read.csv(file.path(out, "excluded_counties.csv"),
                     colClasses = c(county_fips = "character"))
stopifnot(setequal(excluded$county_fips, all$county_fips[!in_model]),
          all(excluded$missing_unemployment), !any(excluded$missing_income),
          sum(excluded$county_fips %in% all$county_fips[all$state_abbr == "CT"]) == 8,
          "15005" %in% excluded$county_fips, all(sprintf("09%03d",seq(110,190,10)) %in% bls$county_fips),
          length(group) == 50, "DC" %in% names(group), !"CT" %in% names(group))
coverage <- read.csv(file.path(out, "sample_coverage.csv"))
same(c(coverage$counties,coverage$baseline_counties,coverage$county_share,
       coverage$population,coverage$baseline_population,coverage$population_share),
     c(sum(in_model),nrow(all),mean(in_model),sum(all$population[in_model]),
       sum(all$population),sum(all$population[in_model])/sum(all$population)))
desc <- read.csv(file.path(out, "sample_description.csv"))
stopifnot(nrow(desc) == 8)
for (i in seq_len(nrow(desc))) {
  row <- desc[i, ]
  vals <- all[[row$variable]][if (row$sample == "included") in_model else !in_model]
  finite <- vals[!is.na(vals)]
  same(c(row$county_n,row$available_n),c(length(vals),length(finite)))
  observed <- c(row$mean,row$median,row$q1,row$q3)
  if (length(finite)) {
    same(observed, c(mean(finite), median(finite), quantile(finite,c(.25,.75))))
  } else {
    stopifnot(all(is.na(observed)))
  }
}
marginal <- read.csv(file.path(out, "marginal_slopes.csv"))
for (i in 1:2) {
  m <- lm.fit(cbind(1,X[,8+i]),y)
  same(marginal$estimate[i],m$coefficients[2])
  same(marginal$r2[i],rsq(m))
}
zones <- read.csv(file.path(out, "zone_summary.csv"))
zone_slopes <- read.csv(file.path(out, "zone_specific_slopes.csv"))
for (i in seq_len(nrow(zones))) {
  keep <- x$climate_zone == zones$zone[i]
  same(c(zones$n[i],zones$mean_electricity[i],zones$sd_electricity[i]),
       c(sum(keep),mean(y[keep]),sd(y[keep])))
  m <- lm.fit(cbind(1,X[keep,9:10,drop=FALSE]),y[keep])
  same(c(zone_slopes$income_slope[i],zone_slopes$unemployment_slope[i]),m$coefficients[2:3])
}
quadratic <- read.csv(file.path(out, "unemployment_curvature.csv"))
q <- lm.fit(cbind(X,x$unemployment_rate_pct^2),y)
same(quadratic$delta_r2,rsq(q)-rsq(b))
same(quadratic$F,(rss[2]-sum(q$residuals^2))/(sum(q$residuals^2)/q$df.residual))
same(quadratic$p_ols,pf(quadratic$F,1,q$df.residual,lower.tail=FALSE))
cat("PASS: exclusions, county and population coverage, mean/median/quartile summaries, zone results and the quadratic check.\n")
