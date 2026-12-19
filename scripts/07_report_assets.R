# =============================================================================
# scripts/07_report_assets.R
# BUAN 314 PROJECT: BUY VS. RENT. PARTS 10-11 REPORT ASSETS
#
#   NOTHING IN THE DATA CHANGES HERE. THIS SCRIPT ONLY RE-PACKAGES SAVED
#   RESULTS SO THAT EVERY NUMBER IN THE REPORTS COMES FROM R, NOT FROM TYPING:
#   1. LaTeX TABLES (report/static/tables/*.tex) FROM output/tables/*.csv
#   2. LaTeX NUMBER MACROS (report/static/tables/numbers.tex) USED IN THE REPORT TEXT,
#      AND THE TWO FITTED EQUATIONS (tables/equation_ols.tex, equation_lpm.tex)
#   3. COPIES OF THE FINISHED FIGURES INTO report/static/figures/ (PDF FOR OVERLEAF)
#   4. ONE JSON FILE OF CHART DATA FOR THE INTERACTIVE PAGE
#      (output/tables/html_data.json). docs/index.html CARRIES A COPY OF IT;
#      THE LAST CHECK BELOW STOPS IF THAT COPY IS OUT OF DATE.
#   5. report/static/overleaf_package.zip (THE .tex FILE, tables/ AND figures/)
#
# READS:  data/processed/metro_month_clean.csv, output/tables/*.csv,
#         output/figures/*.pdf, report/static/buy_vs_rent_report.tex
# WRITES: report/static/tables/*.tex, report/static/figures/*.pdf, output/tables/html_data.json,
#         report/static/overleaf_package.zip
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/07_report_assets.R
# =============================================================================

library(tidyverse)
dir.create("report/static/tables", showWarnings = FALSE, recursive = TRUE)
dir.create("report/static/figures", showWarnings = FALSE, recursive = TRUE)

tab <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
ols   <- tab("ols_coefficients.csv")
lpm   <- tab("lpm_coefficients.csv")
fit   <- tab("model_fit.csv")
conf  <- tab("lpm_classification_table.csv")
scen  <- tab("scenario_predictions.csv")
rate  <- tab("eda_by_rate.csv")
dec   <- tab("eda_by_price_to_rent_decile.csv")
yr    <- tab("eda_by_purchase_year.csv")
tier  <- tab("eda_by_size_tier.csv")
cm    <- tab("correlation_matrix.csv")
valid <- tab("validation_results.csv")

d <- read_csv("data/processed/metro_month_clean.csv", show_col_types = FALSE)
m <- d |> filter(target_inputs_complete)
predictors <- c("mortgage30_rate", "price_to_rent", "zhvi", "SizeRank")

# ---- HELPERS -----------------------------------------------------------------
# NEGATIVE NUMBERS GET A TRUE MINUS SIGN (\\ensuremath{-}), NOT A HYPHEN
minus  <- function(txt) sub("^-", "\\\\ensuremath{-}", txt)
comma  <- function(x, digits = 0) minus(formatC(x, format = "f", digits = digits, big.mark = ","))
dollar <- function(x) paste0(ifelse(x < 0, "\\ensuremath{-}", ""), "\\$", formatC(abs(x), format = "f", digits = 0, big.mark = ","))
pct    <- function(x, digits = 1) paste0(formatC(x, format = "f", digits = digits), "\\%")
pval   <- function(p) ifelse(p < 0.001, "$<$0.001", formatC(p, format = "f", digits = 3))
nice_term <- c("(Intercept)" = "Intercept", mortgage30_rate = "Mortgage rate (percentage points)",
               price_to_rent = "Price-to-rent ratio", zhvi = "Home value, ZHVI (dollars)",
               SizeRank = "Metro size rank (1 = largest)")
write_tex <- function(lines, file) { writeLines(lines, file.path("report/static/tables", file)); cat("WROTE report/static/tables/", file, "\n", sep = "") }

# ---- 1. COEFFICIENT TABLES (booktabs) ----------------------------------------
coef_table <- function(t, est_fmt, file) {
  rows <- t |> mutate(line = paste0(nice_term[term], " & ", est_fmt(estimate), " & ", est_fmt(std.error), " & ",
                                    minus(formatC(statistic, format = "f", digits = 2)), " & ", pval(p.value), " \\\\"))
  write_tex(c("\\begin{tabular}{lrrrr}", "\\toprule",
              "Term & Estimate & Std.\\ error & $t$ & $p$-value \\\\", "\\midrule",
              rows$line, "\\bottomrule", "\\end{tabular}"), file)
}
ols_fmt <- function(x) ifelse(abs(x) < 1, minus(formatC(x, format = "f", digits = 4)), comma(x, 2))
sci <- function(x) { e <- floor(log10(abs(x))); paste0("$", formatC(x / 10^e, format = "f", digits = 3), "\\times 10^{", e, "}$") }
f4 <- function(x) minus(formatC(x, format = "f", digits = 4))
lpm_fmt <- function(x) ifelse(abs(x) < 0.001, sci(x), f4(x))
coef_table(ols, ols_fmt, "ols_coefficients.tex")
coef_table(lpm, lpm_fmt, "lpm_coefficients.tex")

f_ols <- fit |> filter(model == "OLS"); f_lpm <- fit |> filter(model == "LPM")
write_tex(c("\\begin{tabular}{lrr}", "\\toprule", " & OLS (dollars) & LPM (0/1) \\\\", "\\midrule",
            paste0("Rows (metro purchase months) & ", comma(f_ols$n), " & ", comma(f_lpm$n), " \\\\"),
            paste0("$R^2$ & ", formatC(f_ols$r_squared, format = "f", digits = 4), " & ",
                   formatC(f_lpm$r_squared, format = "f", digits = 4), " \\\\"),
            paste0("RMSE & ", dollar(f_ols$rmse), " & ", formatC(f_lpm$rmse, format = "f", digits = 4), " \\\\"),
            paste0("Accuracy at 0.5 cutoff & -- & ", pct(100 * f_lpm$accuracy_cutoff_0.5), " \\\\"),
            paste0("Majority-class baseline & -- & ", pct(100 * f_lpm$majority_baseline), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "model_fit.tex")

cn <- function(a, p) conf$n[conf$actual == a & conf$predicted == p]
write_tex(c("\\begin{tabular}{lrrr}", "\\toprule",
            "Actual outcome & Predicted rent (0) & Predicted buy (1) & Total \\\\", "\\midrule",
            paste0("Rent + invest won (0) & ", comma(cn(0, 0)), " & ", comma(cn(0, 1)), " & ", comma(cn(0, 0) + cn(0, 1)), " \\\\"),
            paste0("Buy won (1) & ", comma(cn(1, 0)), " & ", comma(cn(1, 1)), " & ", comma(cn(1, 0) + cn(1, 1)), " \\\\"),
            "\\midrule", paste0("Total & ", comma(cn(0, 0) + cn(1, 0)), " & ", comma(cn(0, 1) + cn(1, 1)), " & ", comma(sum(conf$n)), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "lpm_classification.tex")

scen_range_note <- function(i) {
  out <- c()
  for (v in predictors) {
    lo <- ranges[[paste0(v, "_min")]]; hi <- ranges[[paste0(v, "_max")]]; x <- scen[[v]][i]
    nm <- c(mortgage30_rate = "rate", price_to_rent = "price-to-rent", zhvi = "home value", SizeRank = "size rank")[[v]]
    shown <- if (v == "mortgage30_rate") paste0(formatC(x, format = "f", digits = 2), "\\%") else format(x, big.mark = ",")
    lim <- if (v == "mortgage30_rate") paste0(formatC(c(lo, hi), format = "f", digits = 2), "\\%") else format(c(lo, hi), big.mark = ",")
    if (x > hi) out <- c(out, paste0("No: ", nm, " ", shown, " is above ", lim[2]))
    if (x < lo) out <- c(out, paste0("No: ", nm, " ", shown, " is below ", lim[1]))
  }
  if (length(out) == 0) "Yes" else paste(out, collapse = "; ")
}
ranges <- m |> summarise(across(all_of(predictors), list(min = min, max = max)))
write_tex(c("\\begin{tabular}{p{3.6cm}rrrrrrp{2.8cm}}", "\\toprule",
            "Scenario & Home value & Price-to-rent & Rate & Size rank & OLS: buy advantage & LPM: P(buy wins) & Inside modeling range? \\\\",
            "\\midrule",
            paste0(scen$scenario |> str_replace("^(\\d+) ", "\\1. "), " & ", dollar(scen$zhvi), " & ", scen$price_to_rent, " & ",
                   formatC(scen$mortgage30_rate, format = "f", digits = 2), "\\% & ", scen$SizeRank, " & ",
                   dollar(scen$pred_net_buy_advantage_dollars), " & ", formatC(scen$pred_prob_buy_beats_rent, format = "f", digits = 3),
                   " & ", map_chr(seq_len(nrow(scen)), scen_range_note), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "scenarios.tex")

write_tex(c("\\begin{tabular}{lrrrr}", "\\toprule",
            "Purchase year & Rows & Buy wins (\\%) & Median advantage & 10th--90th percentile \\\\", "\\midrule",
            paste0(yr$purchase_year, " & ", comma(yr$n), " & ", formatC(yr$buy_win_rate_pct, format = "f", digits = 1), " & ",
                   dollar(yr$median_net_buy_advantage), " & ", dollar(yr$p10_net), " to ", dollar(yr$p90_net), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "eda_by_year.tex")

write_tex(c("\\begin{tabular}{lrrrr}", "\\toprule",
            "Metro size tier (Zillow SizeRank) & Rows & Buy wins (\\%) & Median advantage & 10th--90th percentile \\\\", "\\midrule",
            paste0(tier$size_tier, " & ", comma(tier$n), " & ", formatC(tier$buy_win_rate_pct, format = "f", digits = 1), " & ",
                   dollar(tier$median_net_buy_advantage), " & ", dollar(tier$p10_net), " to ", dollar(tier$p90_net), " \\\\"),
            "\\bottomrule", "\\end{tabular}"), "eda_by_tier.tex")

# ---- 2. NUMBER MACROS FOR THE REPORT TEXT ------------------------------------
ranges <- m |> summarise(across(all_of(predictors), list(min = min, max = max)))
share1 <- mean(m$buy_beats_rent)
macro <- function(name, value) paste0("\\newcommand{\\", name, "}{", value, "}")
nums <- c(
  macro("NPanel",      comma(nrow(read_csv("data/processed/metro_month_panel.csv", show_col_types = FALSE, col_select = 1)))),
  macro("NClean",      comma(nrow(d))),
  macro("NMetrosClean", comma(n_distinct(d$RegionID))),
  macro("NModel",      comma(nrow(m))),
  macro("NMetrosModel", comma(n_distinct(m$RegionID))),
  macro("FirstBuy",    format(min(m$date), "%B %Y")),
  macro("LastBuy",     format(max(m$date), "%B %Y")),
  macro("LastMonth",   format(max(d$date), "%B %Y")),
  macro("NWins",       comma(sum(m$buy_beats_rent == 1))),
  macro("WinShare",    pct(100 * share1)),
  macro("MedAdv",      dollar(median(m$net_buy_advantage_dollars))),
  macro("MinAdv",      dollar(min(m$net_buy_advantage_dollars))),
  macro("MaxAdv",      dollar(max(m$net_buy_advantage_dollars))),
  macro("TestsPassed", paste0(sum(valid$result == "PASS"), " of ", nrow(valid))),
  macro("OlsRsq",      formatC(f_ols$r_squared, format = "f", digits = 3)),
  macro("OlsRmse",     dollar(f_ols$rmse)),
  macro("LpmRsq",      formatC(f_lpm$r_squared, format = "f", digits = 3)),
  macro("LpmAcc",      pct(100 * f_lpm$accuracy_cutoff_0.5)),
  macro("LpmBase",     pct(100 * f_lpm$majority_baseline)),
  macro("OlsRate",     dollar(ols$estimate[ols$term == "mortgage30_rate"])),
  macro("OlsPtr",      dollar(ols$estimate[ols$term == "price_to_rent"])),
  macro("OlsZhviTenK", dollar(10000 * ols$estimate[ols$term == "zhvi"])),
  macro("LpmRatePts", minus(formatC(100 * lpm$estimate[lpm$term == "mortgage30_rate"], format = "f", digits = 1))),
  macro("LpmPtrPts", minus(formatC(100 * lpm$estimate[lpm$term == "price_to_rent"], format = "f", digits = 1))),
  macro("LpmZhviPts", minus(formatC(100 * 100000 * lpm$estimate[lpm$term == "zhvi"], format = "f", digits = 1))),
  macro("RateMin",     formatC(ranges$mortgage30_rate_min, format = "f", digits = 2)),
  macro("RateMax",     formatC(ranges$mortgage30_rate_max, format = "f", digits = 2)),
  macro("PtrMin",      formatC(ranges$price_to_rent_min, format = "f", digits = 1)),
  macro("PtrMax",      formatC(ranges$price_to_rent_max, format = "f", digits = 1)),
  macro("ZhviMin",     dollar(ranges$zhvi_min)),
  macro("ZhviMax",     dollar(ranges$zhvi_max)),
  macro("RPtrWin", minus(formatC(cm$buy_beats_rent[cm$variable == "price_to_rent"], format = "f", digits = 2))),
  macro("RZhviWin", minus(formatC(cm$buy_beats_rent[cm$variable == "zhvi"], format = "f", digits = 2))),
  macro("RRateWin", minus(formatC(cm$buy_beats_rent[cm$variable == "mortgage30_rate"], format = "f", digits = 2))),
  macro("RPtrZhvi", minus(formatC(cm$zhvi[cm$variable == "price_to_rent"], format = "f", digits = 2))),
  macro("DecLowWin",   pct(dec$buy_win_rate_pct[1])),
  macro("DecHighWin",  pct(dec$buy_win_rate_pct[10])),
  macro("DecN",        comma(dec$n[1])),
  macro("NLpmBelow",   comma(sum(fitted(lm(buy_beats_rent ~ mortgage30_rate + price_to_rent + zhvi + SizeRank, data = m)) < 0))),
  macro("NLpmAbove",   comma(sum(fitted(lm(buy_beats_rent ~ mortgage30_rate + price_to_rent + zhvi + SizeRank, data = m)) > 1)))
)
write_tex(c("% WRITTEN BY scripts/07_report_assets.R. DO NOT EDIT BY HAND.", nums), "numbers.tex")

# ---- 2b. FITTED EQUATIONS (tables/equation_ols.tex, tables/equation_lpm.tex) ----
# EACH COEFFICIENT ROUNDED TO 4 SIGNIFICANT DIGITS; VERY SMALL ONES IN x 10^k FORM
eq_num <- function(x) {
  a <- abs(x)
  if (a >= 1000) return(gsub(",", "{,}", formatC(round(a), format = "d", big.mark = ",")))
  if (a >= 0.001) return(formatC(signif(a, 4), format = "fg", digits = 4))
  k <- floor(log10(a))
  paste0(formatC(a / 10^k, format = "f", digits = 3), " \\times 10^{", k, "}")
}
eq_terms <- c(mortgage30_rate = "\\text{mortgage rate}", price_to_rent = "\\text{price-to-rent}",
              zhvi = "\\text{home value}", SizeRank = "\\text{size rank}")
equation_tex <- function(t, lhs) {
  b <- setNames(t$estimate, t$term)
  term_txt <- sapply(predictors, function(v) paste0(ifelse(b[[v]] < 0, " - ", " + "), eq_num(b[[v]]), "\\,", eq_terms[[v]]))
  c("\\begin{align*}",
    paste0(lhs, " &= ", ifelse(b[["(Intercept)"]] < 0, "-", ""), eq_num(b[["(Intercept)"]]), term_txt[1], term_txt[2], "\\\\"),
    paste0("&\\quad", term_txt[3], term_txt[4]),
    "\\end{align*}")
}
write_tex(c("% WRITTEN BY scripts/07_report_assets.R. DO NOT EDIT BY HAND.",
            equation_tex(ols, "\\text{Predicted buy advantage (\\$)}")), "equation_ols.tex")
write_tex(c("% WRITTEN BY scripts/07_report_assets.R. DO NOT EDIT BY HAND.",
            equation_tex(lpm, "\\text{Predicted } P(\\text{buy wins})")), "equation_lpm.tex")

# ---- 3. FIGURES FOR OVERLEAF -------------------------------------------------
figs <- list.files("output/figures", pattern = "\\.pdf$", full.names = TRUE)
invisible(file.copy(figs, "report/static/figures", overwrite = TRUE))
cat("COPIED", length(figs), "PDF FIGURES TO report/static/figures/\n")

# ---- 4. CHART DATA FOR docs/index.html ---------------------------------------
lpm_fit <- lm(buy_beats_rent ~ mortgage30_rate + price_to_rent + zhvi + SizeRank, data = m)
ols_fit <- lm(net_buy_advantage_dollars ~ mortgage30_rate + price_to_rent + zhvi + SizeRank, data = m)
stopifnot(isTRUE(all.equal(unname(coef(lpm_fit)), lpm$estimate)), isTRUE(all.equal(unname(coef(ols_fit)), ols$estimate)))
backdrop <- d |> group_by(date) |>
  summarise(metros = n(), zhvi = median(zhvi), zori = median(zori),
            rate = first(mortgage30_rate), spx = first(spx_price), .groups = "drop")
tier_box <- m |>
  mutate(size_tier = cut(SizeRank, c(0, 50, 200, Inf), labels = c("Top 50 metros", "Metros 51-200", "Metros 201+"))) |>
  group_by(size_tier) |>
  summarise(n = n(), p05 = quantile(net_buy_advantage_dollars, 0.05), p25 = quantile(net_buy_advantage_dollars, 0.25),
            med = median(net_buy_advantage_dollars), p75 = quantile(net_buy_advantage_dollars, 0.75),
            p95 = quantile(net_buy_advantage_dollars, 0.95), share_loss = mean(net_buy_advantage_dollars < 0), .groups = "drop")
calib <- m |> mutate(prob = fitted(lpm_fit), bin = pmin(pmax(floor(prob * 10) / 10, -0.1), 1.1)) |>
  group_by(bin) |> summarise(n = n(), mean_prob = mean(prob), actual_share = mean(buy_beats_rent), .groups = "drop")
html <- list(
  source = "Zillow ZHVI and ZORI (metro), Freddie Mac PMMS via FRED (MORTGAGE30US), Shiller S&P 500 (Yale). Built by scripts/07_report_assets.R.",
  n_model = nrow(m), n_metros_model = n_distinct(m$RegionID), win_share = share1,
  median_adv = median(m$net_buy_advantage_dollars),
  first_buy = format(min(m$date), "%Y-%m"), last_buy = format(max(m$date), "%Y-%m"),
  ols = list(coef = setNames(as.list(ols$estimate), ols$term), r2 = f_ols$r_squared, rmse = f_ols$rmse),
  lpm = list(coef = setNames(as.list(lpm$estimate), lpm$term), r2 = f_lpm$r_squared,
             accuracy = f_lpm$accuracy_cutoff_0.5, baseline = f_lpm$majority_baseline,
             conf = conf),
  ranges = list(mortgage30_rate = c(ranges$mortgage30_rate_min, ranges$mortgage30_rate_max),
                price_to_rent = c(ranges$price_to_rent_min, ranges$price_to_rent_max),
                zhvi = c(ranges$zhvi_min, ranges$zhvi_max), SizeRank = c(ranges$SizeRank_min, ranges$SizeRank_max)),
  scenarios = scen, by_rate = rate, by_decile = dec, by_year = yr, by_tier = tier_box,
  corr = cm, calibration = calib,
  # EVERY MODEL ROW FOR THE TWO OLS CHARTS, WHOLE DOLLARS (RESIDUAL = ACTUAL - PREDICTED)
  ols_points = list(pred = round(fitted(ols_fit)), actual = round(m$net_buy_advantage_dollars)),
  backdrop = backdrop |> mutate(date = format(date, "%Y-%m"))
)
json <- jsonlite::toJSON(html, dataframe = "rows", digits = 8, auto_unbox = TRUE)
writeLines(json, "output/tables/html_data.json")
cat("WROTE output/tables/html_data.json (", nchar(json), " characters)\n", sep = "")

# ---- 5. CHECK: THE COPY INSIDE docs/index.html MATCHES -----------------------
if (file.exists("docs/index.html")) {
  page <- paste(readLines("docs/index.html", warn = FALSE), collapse = "\n")
  inside <- str_match(page, "(?s)<script id=\"data\" type=\"application/json\">\\s*(.*?)\\s*</script>")[, 2]
  if (is.na(inside) || !identical(inside, as.character(json)))
    stop("docs/index.html HOLDS AN OLD COPY OF THE CHART DATA. PASTE output/tables/html_data.json ",
         "BETWEEN <script id=\"data\" type=\"application/json\"> AND </script>.")
  cat("CHECK PASSED: docs/index.html CARRIES THE CURRENT CHART DATA.\n")
}

# ---- 6. OVERLEAF ZIP ---------------------------------------------------------
if (file.exists("report/static/buy_vs_rent_report.tex")) {
  old <- setwd("report/static")
  if (file.exists("overleaf_package.zip")) file.remove("overleaf_package.zip")
  zip::zip("overleaf_package.zip", c("buy_vs_rent_report.tex", list.files("tables", full.names = TRUE),
                                     list.files("figures", pattern = "\\.pdf$", full.names = TRUE)))
  setwd(old)
  cat("WROTE report/static/overleaf_package.zip:", nrow(zip::zip_list("report/static/overleaf_package.zip")), "files\n")
}
