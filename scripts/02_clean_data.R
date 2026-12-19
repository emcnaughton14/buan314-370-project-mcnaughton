# =============================================================================
# scripts/02_clean_data.R
# BUAN 314 PROJECT: BUY VS. RENT. CLEANING + THE TWO TARGETS (STEP 3)
#
# STUDENT'S DECISIONS (2026-12-18):
#   1. DROP ROWS MISSING zhvi OR zori (BUY VS. RENT NEEDS BOTH).
#   2. KEEP THE 2022-2026 ROWS (FOR CHARTS); THEY HAVE NO 5-YEAR TARGET.
#      MODELS LATER USE ONLY THE ROWS THAT HAVE A TARGET.
#   3. KEEP HIGH-COST METROS AS THEY ARE (NO CAPPING).
#   4. 5-YEAR BUY VS. RENT + S&P 500 FORMULA WITH THESE ASSUMPTIONS:
#      20% DOWN, 30-YEAR FIXED AT THE MONTH'S mortgage30_rate,
#      PROPERTY TAX 1.1% A YEAR, MAINTENANCE 1% A YEAR (BOTH OF THE PURCHASE
#      PRICE), SELLING COST 6% OF THE SALE PRICE, BUYER CLOSING COST 3% OF THE
#      PURCHASE PRICE. INSURANCE AND HOA ARE NOT IN THE FORMULA.
#
# THE FORMULA, FOR A PURCHASE IN MONTH t, SOLD IN MONTH t+60:
#   PRICE P = zhvi(t). DOWN = 20% P. CLOSING = 3% P. LOAN = 80% P.
#   OWNER'S MONTHLY COST = MORTGAGE PAYMENT + (1.1% + 1%) x P / 12.
#   EACH MONTH m = 0..59: DIFFERENCE = OWNER'S COST - RENT zori(t+m).
#   RENTER: INVESTS DOWN + CLOSING IN THE S&P 500 AT t, AND INVESTS THE
#           DIFFERENCE IN MONTHS WHEN OWNING COSTS MORE.
#   BUYER:  INVESTS THE SAVING IN MONTHS WHEN RENT COSTS MORE.
#   MONEY INVESTED IN MONTH m GROWS BY spx_price(t+60) / spx_price(t+m).
#   BUYER WEALTH  = zhvi(t+60) x (1 - 6%) - LOAN BALANCE AFTER 60 PAYMENTS
#                   + BUYER'S INVESTMENTS
#   RENTER WEALTH = RENTER'S INVESTMENTS
#   net_buy_advantage_dollars = BUYER WEALTH - RENTER WEALTH
#   buy_beats_rent = 1 IF net_buy_advantage_dollars > 0, ELSE 0
#   A TARGET IS NA (NOT FILLED IN) WHEN ANY NEEDED VALUE IS MISSING:
#   zhvi AT t AND t+60, THE RATE AT t, RENT IN ALL 60 MONTHS, S&P AT t..t+60.
#
# READS:  data/processed/metro_month_panel.csv  (FROM 01_collect_and_join.R)
# WRITES: data/processed/metro_month_clean.csv
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/02_clean_data.R
# =============================================================================

library(tidyverse)

# ---- 0. ASSUMPTIONS (STUDENT'S CHOICES, 2026-12-18) -------------------------
down_pct      <- 0.20
closing_pct   <- 0.03
selling_pct   <- 0.06
tax_pct       <- 0.011   # PER YEAR, OF PURCHASE PRICE
maint_pct     <- 0.010   # PER YEAR, OF PURCHASE PRICE
loan_months   <- 360
hold_months   <- 60

panel <- read_csv("data/processed/metro_month_panel.csv", show_col_types = FALSE)
cat("CHECKPOINT 0: ROWS READ:", nrow(panel), "\n")

# ---- 1. TARGETS (BUILT ON THE FULL PANEL SO FUTURE MONTHS CAN BE LOOKED UP) --
p <- panel |>
  arrange(RegionID, date) |>
  group_by(RegionID) |>
  mutate(
    month_index = row_number(),          # EVERY METRO HAS ALL 143 MONTHS IN ORDER
    price      = zhvi,
    loan       = (1 - down_pct) * price,
    r          = mortgage30_rate / 100 / 12,
    monthly_pi_payment = loan * r / (1 - (1 + r)^(-loan_months)),
    price_to_rent = zhvi / (12 * zori),   # HOME VALUE / ONE YEAR OF RENT (PREDICTOR)
    owner_monthly_cost = monthly_pi_payment + (tax_pct + maint_pct) * price / 12,
    zhvi_t60   = lead(zhvi, hold_months),
    spx_t      = spx_price,
    spx_t60    = lead(spx_price, hold_months),
    loan_balance_t60 = loan * (1 + r)^hold_months -
                       monthly_pi_payment * ((1 + r)^hold_months - 1) / r
  )

renter_inv <- numeric(nrow(p)); buyer_inv <- numeric(nrow(p)); inputs_ok <- rep(TRUE, nrow(p))
for (m in 0:(hold_months - 1)) {
  step <- p |> mutate(rent_m = lead(zori, m), spx_m = lead(spx_price, m)) |> ungroup()
  diff <- step$owner_monthly_cost - step$rent_m        # > 0: OWNING COSTS MORE THIS MONTH
  growth <- step$spx_t60 / step$spx_m
  renter_inv <- renter_inv + pmax(diff, 0) * growth
  buyer_inv  <- buyer_inv  + pmax(-diff, 0) * growth
  inputs_ok  <- inputs_ok & !is.na(diff) & !is.na(growth)
}

p <- p |> ungroup() |>
  mutate(
    target_inputs_complete = inputs_ok & !is.na(zhvi_t60) & !is.na(spx_t) & !is.na(spx_t60),
    buyer_wealth_t60  = if_else(target_inputs_complete,
                                zhvi_t60 * (1 - selling_pct) - loan_balance_t60 + buyer_inv, NA_real_),
    renter_wealth_t60 = if_else(target_inputs_complete,
                                (down_pct + closing_pct) * price * spx_t60 / spx_t + renter_inv, NA_real_),
    net_buy_advantage_dollars = buyer_wealth_t60 - renter_wealth_t60,
    buy_beats_rent = if_else(net_buy_advantage_dollars > 0, 1L, 0L)   # NA STAYS NA
  ) |>
  select(RegionID:spx_price, price_to_rent, monthly_pi_payment, owner_monthly_cost,
         target_inputs_complete, buyer_wealth_t60, renter_wealth_t60,
         net_buy_advantage_dollars, buy_beats_rent)

cat("CHECKPOINT 1: ROWS WITH A TARGET (BEFORE DROPPING):", sum(p$target_inputs_complete), "\n")

# ---- 2. DECISION 1: DROP ROWS MISSING zhvi OR zori -------------------------
before <- nrow(p)
clean <- p |> filter(!is.na(zhvi), !is.na(zori))
cat("CHECKPOINT 2: DROPPED", before - nrow(clean), "ROWS MISSING zhvi OR zori:",
    before, "->", nrow(clean), "\n")
cat("   OF THOSE DROPPED: zhvi MISSING", sum(is.na(p$zhvi)), " zori MISSING", sum(is.na(p$zori)),
    " BOTH", sum(is.na(p$zhvi) & is.na(p$zori)), "\n")

# ---- 3. SAVE ---------------------------------------------------------------
write_csv(clean, "data/processed/metro_month_clean.csv")
cat("\n================ CHECKPOINTS ================\n")
cat("ROWS:", nrow(clean), "  COLUMNS:", ncol(clean), "  METROS:", n_distinct(clean$RegionID), "\n")
cat("ROWS 2022-2026 KEPT (NO TARGET POSSIBLE):", sum(clean$date > as.Date("2021-11-30")), "\n")
cat("ROWS WITH A TARGET:", sum(clean$target_inputs_complete), "  IN",
    n_distinct(clean$RegionID[clean$target_inputs_complete]), "METROS\n")
if (sum(!is.na(clean$spx_price)) == 0)
  cat("NOTE: NO S&P 500 VALUES YET, SO NO TARGET CAN BE COMPUTED. RE-RUN AFTER THE S&P 500 FILE IS IN data/raw.\n")
cat("SAVED: data/processed/metro_month_clean.csv\n")
