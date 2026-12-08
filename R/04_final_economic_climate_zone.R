# Run from the repository root. Base R only.
source("R/validate_cleaned_data.R")
source("R/00_merge_external_data.R")

baseline <- readRDS("data/cleaned_data.rds")
county <- baseline
for (spec in external_specs[c("acs", "bls")]) {
  input <- read_canonical_external(file.path("data/external", spec$file), spec$variable)
  county[[spec$variable]] <- input[[spec$variable]][match(county$county_fips, input$county_fips)]
}
county$income_10k <- county$median_household_income / 10000
variables <- c("res_elec_mwh_pc", "climate_zone", "income_10k", "unemployment_rate_pct")
included <- complete.cases(county[variables])
d <- county[included, ]
stopifnot(identical(county[names(baseline)], baseline), nrow(d) == 3133,
          !is.ordered(d$climate_zone), nlevels(d$climate_zone) == 8)
out <- "outputs/final_economic_climate_zone"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
save_table <- function(x, name) write.csv(x, file.path(out, paste0(name, ".csv")), row.names = FALSE)

save_table(data.frame(county[!included, c("county_fips", "county_state_name", "climate_zone")],
  missing_income = is.na(county$income_10k[!included]),
  missing_unemployment = is.na(county$unemployment_rate_pct[!included])), "excluded_counties")
reduced <- lm(res_elec_mwh_pc ~ climate_zone, d)
full <- lm(res_elec_mwh_pc ~ climate_zone + income_10k + unemployment_rate_pct, d)
stopifnot(identical(rownames(model.frame(reduced)), rownames(model.frame(full))))
fits <- list(zone_only = reduced, zone_plus_economics = full)
fit_table <- do.call(rbind, lapply(names(fits), function(name) {
  m <- fits[[name]]
  s <- summary(m)
  data.frame(model = name, n = nobs(m), r2 = s$r.squared, adjusted_r2 = s$adj.r.squared,
             residual_se_mwh_person = s$sigma)
}))
save_table(fit_table, "model_fit")
block <- anova(reduced, full)
partial <- 1 - deviance(full) / deviance(reduced)
delta <- diff(fit_table$r2)
stopifnot(isTRUE(all.equal(delta, (1 - fit_table$r2[1]) * partial)))
save_table(data.frame(delta_r2 = delta, partial_r2 = partial, F = block$F[2],
  numerator_df = block$Df[2], denominator_df = df.residual(full),
  p_ols = block[["Pr(>F)"]][2]), "economic_block")

# HC3 is a secondary check for unequal variance. Neither interval handles
# potential spatial dependence. The primary block test is classical OLS.
economic_terms <- c("income_10k", "unemployment_rate_pct")
economic_table <- function(m, name) {
  s <- coef(summary(m))
  ci <- confint(m)
  X <- model.matrix(m)
  bread <- chol2inv(chol(crossprod(X)))
  score <- X * as.vector(residuals(m) / (1 - hatvalues(m)))
  hc3 <- setNames(sqrt(diag(bread %*% crossprod(score) %*% bread)), colnames(X))
  tcrit <- qt(.975, df.residual(m))
  data.frame(model = name, n = nobs(m), term = economic_terms,
    estimate = s[economic_terms, 1], se_ols = s[economic_terms, 2],
    ols_low = ci[economic_terms, 1], ols_high = ci[economic_terms, 2],
    p_ols = s[economic_terms, 4], hc3_low = s[economic_terms, 1] - tcrit * hc3[economic_terms],
    hc3_high = s[economic_terms, 1] + tcrit * hc3[economic_terms], row.names = NULL)
}
cook <- cooks.distance(full)
influence <- data.frame(d[c("county_fips", "county_state_name", "climate_zone")],
                        cook = cook, leverage = hatvalues(full),
                        studentized = rstudent(full), row.names = NULL)
save_table(head(influence[order(-cook), ], 10), "top_influence")
save_table(rbind(economic_table(full, "primary"),
  economic_table(update(full, data = d[-which.max(cook), ]), "without_top_cook"),
  economic_table(update(full, data = droplevels(d[!d$climate_zone %in% c("1", "8"), ])),
    "without_two_smallest_zones")), "economic_slopes")
zones <- do.call(rbind, lapply(split(d, d$climate_zone), function(x)
  data.frame(zone = as.character(x$climate_zone[1]), n = nrow(x),
             mean_electricity = mean(x$res_elec_mwh_pc), sd_electricity = sd(x$res_elec_mwh_pc))))
save_table(zones, "zone_summary")
vif <- vapply(economic_terms, function(term)
  1 / (1 - summary(lm(reformulate(c("climate_zone", setdiff(economic_terms, term)), term), d))$r.squared),
  numeric(1))
quartile <- cut(fitted(full), quantile(fitted(full), 0:4/4), include.lowest = TRUE)
save_table(data.frame(fitted_quartile = 1:4, residual_sd = as.numeric(tapply(residuals(full), quartile, sd))),
           "residual_spread")
save_table(data.frame(income_unemployment_r = cor(d$income_10k, d$unemployment_rate_pct),
   income_vif = vif[1], unemployment_vif = vif[2], cook_flags = sum(cook > 4/nrow(d)),
   large_residuals = sum(abs(rstudent(full)) > 3)), "diagnostic_summary")

png(file.path(out, "exploration.png"), width = 1800, height = 650, res = 180)
par(mfrow = c(1, 3), mar = c(4.4, 4.1, 2.5, 1), mgp = c(2.5, .65, 0))
boxplot(res_elec_mwh_pc ~ climate_zone, d, col = "#9FC7DE", main = "Electricity by climate zone",
        xlab = "Climate zone code (categorical)", ylab = "Electricity (MWh/person)")
for (term in economic_terms) {
  x <- d[[term]]; y <- d$res_elec_mwh_pc
  plot(x, y, pch = 16, cex = .5, col = adjustcolor("#2563A6", .30),
       xlab = if (term == "income_10k") "Median household income ($10,000s)" else "Unemployment rate (%)",
       ylab = "Electricity (MWh/person)", main = if (term == "income_10k") "Income" else "Unemployment")
  abline(lm(y ~ x), col = "firebrick", lwd = 2)
  lines(lowess(x, y), col = "darkgreen", lwd = 2)
}
dev.off()
png(file.path(out, "diagnostics.png"), width = 1500, height = 1050, res = 170)
par(mfrow = c(2, 2), mar = c(4.2, 4.4, 2.4, 2))
plot(full, which = c(1, 2, 3, 5), labels.id = d$county_fips, id.n = 3, cex = .47)
dev.off()
# Follow-up comparisons use the same rows as the original question.
# State indicators absorb average differences between states.
state_reduced <- update(reduced, . ~ . + factor(state_abbr))
state_full <- update(full, . ~ . + factor(state_abbr))
zone_interactions <- update(full, . ~ climate_zone * (income_10k + unemployment_rate_pct))
compare_models <- function(small, large, name) {
  stopifnot(identical(rownames(model.frame(small)), rownames(model.frame(large))))
  test <- anova(small, large)
  r2_small <- summary(small)$r.squared
  r2_large <- summary(large)$r.squared
  data.frame(comparison = name, n = nobs(large), reduced_r2 = r2_small,
    full_r2 = r2_large, delta_r2 = r2_large - r2_small,
    F = test$F[2], numerator_df = test$Df[2], denominator_df = df.residual(large),
    p_ols = test[["Pr(>F)"]][2])
}
save_table(rbind(compare_models(reduced, full, "economic_block_after_zone"),
  compare_models(state_reduced, state_full, "economic_block_after_zone_and_state"),
  compare_models(full, zone_interactions, "allow_slopes_to_vary_by_zone")),
  "followup_model_comparison")

# CR1 allows dependence within states, treating states as independent clusters.
state_cluster_slopes <- function(m, name) {
  X <- model.matrix(m)
  group <- d$state_abbr[match(rownames(X), rownames(d))]
  n <- nrow(X); p <- ncol(X); G <- length(unique(group))
  stopifnot(!anyNA(group), m$rank == p, G > 1)
  scores <- rowsum(X * residuals(m), group)
  bread <- chol2inv(chol(crossprod(X)))
  correction <- (G / (G - 1)) * ((n - 1) / (n - p))
  se <- setNames(sqrt(diag(correction * bread %*% crossprod(scores) %*% bread)), colnames(X))
  b <- coef(m)[economic_terms]; se <- se[economic_terms]; crit <- qt(.975, G - 1)
  data.frame(model = name, term = economic_terms, estimate = b, n = n, states = G,
    cluster_se = se, cluster_low = b - crit * se, cluster_high = b + crit * se,
    cluster_p = 2 * pt(-abs(b / se), G - 1), row.names = NULL)
}
save_table(rbind(state_cluster_slopes(full, "zone_plus_economics"),
  state_cluster_slopes(state_full, "zone_state_plus_economics")), "state_cluster_slopes")

# Each zone's slopes in the interacted fit equal those from a separate zone fit.
# Small zones can have unstable slopes. These estimates are exploratory.
save_table(do.call(rbind, lapply(split(d, d$climate_zone), function(rows) {
  m <- lm(res_elec_mwh_pc ~ income_10k + unemployment_rate_pct, rows)
  data.frame(zone = as.character(rows$climate_zone[1]), n = nrow(rows),
    income_slope = unname(coef(m)["income_10k"]),
    unemployment_slope = unname(coef(m)["unemployment_rate_pct"]))
})), "zone_specific_slopes")

# Optional follow-up to the original degree-day coverage concern.
# The historical climate CSV must be generated from the original NaNDA input.
weather_path <- "data/external/nanda_degree_days_2016.csv"
if (file.exists(weather_path)) {
  weather <- read.csv(weather_path, colClasses = c(county_fips = "character"))
  stopifnot(all(c("county_fips", "hdd65", "cdd65") %in% names(weather)),
    !anyNA(weather$county_fips), !anyDuplicated(weather$county_fips),
    all(grepl("^[0-9]{5}$", weather$county_fips)))
  at <- match(county$county_fips, weather$county_fips)
  complete_weather <- is.finite(weather$hdd65[at]) & is.finite(weather$cdd65[at])
  original_sample <- complete_weather & included
  reason <- ifelse(is.na(at), "no_weather_match",
    ifelse(!complete_weather, "incomplete_weather",
      ifelse(!included, "missing_economic_data", "included")))
  print(table(reason))
  if (sum(original_sample) != 1929 || sum(complete_weather) != 1937)
    stop("Weather coverage differs from the progress report. Verify the input version.")
  coverage <- as.data.frame(table(reason))
  save_table(coverage, "degree_day_sample_accounting")
  for (group in c("state_abbr", "climate_zone")) {
    counts <- aggregate(cbind(total = rep(1, nrow(county)),
      weather_complete = as.integer(complete_weather),
      joint_complete = as.integer(original_sample)), list(group = county[[group]]), sum)
    counts$weather_share <- counts$weather_complete / counts$total
    counts$joint_share <- counts$joint_complete / counts$total
    save_table(counts, paste0("degree_day_coverage_by_", group))
  }
  compare <- function(keep, label) {
    vars <- c("res_elec_mwh_pc", "population", "median_household_income",
              "unemployment_rate_pct")
    do.call(rbind, lapply(c(FALSE, TRUE), function(member) {
      do.call(rbind, lapply(vars, function(v) {
        x <- county[[v]][keep == member]
        data.frame(sample_definition = label, included = member, variable = v,
          group_n = length(x), available_n = sum(!is.na(x)),
          mean = mean(x, na.rm = TRUE), median = median(x, na.rm = TRUE),
          q1 = unname(quantile(x, .25, na.rm = TRUE)),
          q3 = unname(quantile(x, .75, na.rm = TRUE)))
      }))
    }))
  }
  save_table(rbind(compare(complete_weather, "complete_weather"),
    compare(original_sample, "original_joint")), "degree_day_coverage_comparison")
  econ_formula <- res_elec_mwh_pc ~ income_10k + unemployment_rate_pct
  save_table(rbind(economic_table(lm(econ_formula, county[included, ]), "all_economic_cases"),
    economic_table(lm(econ_formula, county[original_sample, ]), "original_joint_sample")),
    "degree_day_economic_sample_sensitivity")
} else {
  message("Degree-day coverage audit skipped: original degree-day CSV not available.")
}

print(fit_table)
print(block)
