# ==============================================================================
# Market Basket Analysis using Association Rules (Apriori Algorithm)
# Author: Lloret Pujalt Paños
# Date: 2026-12
# ==============================================================================

# 1. Setup & Libraries ---------------------------------------------------------
rm(list = ls())

library(arules)
library(arulesViz)
library(tidyverse)

# Load raw dataset
datos_raw <- read_csv("online_retail_II.csv", show_col_types = FALSE)
cat("Initial dimensions:", nrow(datos_raw), "rows and", ncol(datos_raw), "columns.\n")

# 2. Data Cleaning (Retail Logic) ----------------------------------------------
non_product_codes <- c(
  "POST", "DOT", "M", "BANK CHARGES", "AMAZONFEE",
  "S", "CRUK", "D", "ADJUST", "ADJUST2", "TEST001", "TEST002"
)

datos_limpios <- datos_raw %>%
  mutate(
    Invoice     = str_trim(as.character(Invoice)),
    StockCode   = str_to_upper(str_trim(as.character(StockCode))),
    Description = str_to_upper(str_trim(as.character(Description))),
    Country     = as.factor(Country)
  ) %>%
  filter(
    !str_starts(Invoice, "C"),               # Remove cancellations/returns
    Quantity > 0,                            # Keep positive quantities
    Price > 0,                               # Remove zero/negative prices
    !is.na(Description),
    Description != "",
    !(StockCode %in% non_product_codes)      # Remove non-product fees/codes
  ) %>%
  distinct(Invoice, Description, .keep_all = TRUE)

# Filter retail baskets: between 2 and 50 distinct items
basket_sizes <- datos_limpios %>%
  group_by(Invoice) %>%
  summarise(n_items = n(), .groups = "drop")

valid_invoices <- basket_sizes %>%
  filter(n_items >= 2, n_items <= 50) %>%
  pull(Invoice)

datos_final <- datos_limpios %>%
  filter(Invoice %in% valid_invoices)

cat("Clean retail baskets:", length(valid_invoices), "\n")
cat("Distinct products:", n_distinct(datos_final$Description), "\n")

# 3. Create Transaction Matrix -------------------------------------------------
basket_list <- split(datos_final$Description, datos_final$Invoice)
transactions <- as(basket_list, "transactions")

summary(transactions)

# 4. Exploratory Plot: Top 15 Most Frequent Products ---------------------------
while (!is.null(dev.list())) dev.off()

png("top_15_frequent_products.png", width = 8.5, height = 4.8, units = "in", res = 300)
par(mar = c(11, 4.5, 3, 1))
itemFrequencyPlot(
  transactions,
  topN = 15,
  type = "relative",
  col = "#34495E",
  border = NA,
  main = "Top 15 Most Frequent Products in Retail Baskets",
  ylab = "Support (Proportion of Invoices)",
  cex.names = 0.72
)
dev.off()

# 5. Parameter Sensitivity Analysis --------------------------------------------
param_grid <- expand.grid(
  supp = c(0.015, 0.010, 0.008),
  conf = c(0.50, 0.60)
)

sensitivity_results <- pmap_dfr(param_grid, function(supp, conf) {
  r_tmp <- apriori(
    transactions,
    parameter = list(supp = supp, conf = conf, minlen = 2, maxlen = 3),
    control = list(verbose = FALSE)
  )
  tibble(
    Min_Support = supp,
    Min_Confidence = conf,
    Rules_Generated = length(r_tmp)
  )
})

print(sensitivity_results)

# 6. Apriori Algorithm & Metrics (Leverage + Conviction) -----------------------
params <- list(supp = 0.01, conf = 0.50, minlen = 2, maxlen = 3)
rules <- apriori(
  transactions,
  parameter = params,
  control = list(verbose = FALSE)
)

# Remove redundant rules
rules <- rules[!is.redundant(rules)]
cat("Non-redundant rules:", length(rules), "\n")

# Add Leverage and Conviction
calc_leverage <- function(suppAB, suppA, suppB) {
  suppAB - suppA * suppB
}

calc_conviction <- function(conf, suppB) {
  ifelse(conf == 1, Inf, (1 - suppB) / (1 - conf))
}

suppAB <- quality(rules)$support
suppA  <- interestMeasure(rules, measure = "support", trans = transactions, lhs = TRUE)
suppB  <- interestMeasure(rules, measure = "support", trans = transactions, rhs = TRUE)
conf   <- quality(rules)$confidence

quality(rules)$leverage   <- calc_leverage(suppAB, suppA, suppB)
quality(rules)$conviction <- calc_conviction(conf, suppB)

# Filter high-impact rules (Lift > 5 & Support > 0.012)
rules_filtered <- subset(rules, subset = lift > 5 & support > 0.012)
cat("Filtered high-impact rules:", length(rules_filtered), "\n")

# Export Top 10 rules sorted by Conviction
top_10_rules <- DATAFRAME(sort(rules_filtered, by = "conviction", decreasing = TRUE)) %>%
  head(10) %>%
  mutate(
    support    = round(support, 4),
    confidence = round(confidence, 4),
    lift       = round(lift, 2),
    leverage   = round(leverage, 4),
    conviction = round(conviction, 2)
  ) %>%
  select(LHS, RHS, support, confidence, lift, leverage, conviction, count)

print(top_10_rules)
write_csv(top_10_rules, "top_10_association_rules.csv")

# 7. Association Rule Visualizations (300 DPI) ---------------------------------
# Graph network of Top 15 rules by Lift
top15_lift <- head(sort(rules_filtered, by = "lift", decreasing = TRUE), 15)

png("rules_network_top15_lift.png", width = 8.5, height = 5.2, units = "in", res = 300)
plot(
  top15_lift,
  method = "graph",
  control = list(type = "items"),
  main = "Association Rules Network (Top 15 by Lift)"
)
dev.off()

# Grouped matrix of Top 15 rules by Confidence
top15_conf <- head(sort(rules_filtered, by = "confidence", decreasing = TRUE), 15)

png("rules_grouped_top15_confidence.png", width = 8.5, height = 5.2, units = "in", res = 300)
plot(
  top15_conf,
  method = "grouped",
  control = list(rhs_max = 6),
  main = "Grouped Matrix of Top 15 Rules by Confidence"
)
dev.off()

cat("Done! All plots (PNG) and top rules (CSV) have been saved.\n")