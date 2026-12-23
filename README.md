# Commercial Analytics & Revenue Optimization — Online Retail II

> **End-to-End Business Intelligence & Market Basket Analysis Case Study**  
> Integrating **Power BI** (Star Schema, DAX, What-If Simulation, RFM Segmentation) and **R** (Apriori Association Rules) into a unified commercial decision framework.

[![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%7C%20Star%20Schema-B59461?style=flat-square&logo=powerbi&logoColor=white)](#power-bi-dashboard)
[![R](https://img.shields.io/badge/R-arules%20%7C%20tidyverse-1A1A1A?style=flat-square&logo=r&logoColor=white)](#market-basket-analysis-r)
[![Report](https://img.shields.io/badge/Report-PDF%20(LaTeX%20%2F%20Overleaf)-555555?style=flat-square)](#deliverables)

---

## Executive Summary

Descriptive reporting alone does not protect margins or expand customer lifetime value. This project combines **interactive executive visualization in Power BI** with **unsupervised machine learning (Apriori) in R** on the `Online Retail II` dataset (**1,067,371 raw rows** → **39,524 unique valid invoices** | **19.41M€ net sales**) to answer four core business questions:

1. **Where is revenue coming from?** → **19.41M€ net sales** across 39,524 orders (**509.48 € AOV**), anchored by the United Kingdom (16.6M€) and peaking in November.
2. **Where is revenue leaking?** → Returns total **-726.92K€ (3.61% return rate)**. A dynamic *What-If* simulation shows that a **30% reduction in returns recovers 218.07K€** in net revenue, lowering the return rate to **2.53%**.
3. **Who drives the business?** → Just **973 Champions (VIP)** customers (16.6% of the 5,877 identified buyers) generate **11.2M€** in net sales.
4. **How are products bought together?** → Apriori association rules uncover strong collection-building behavior led by the *Regency* tableware line (**90.61% confidence, lift 37.68**) and occasion-driven party sets (**lift 42.57**).

---

## Project Architecture & Data Alignment

Both pipelines (Power Query / Power BI and R) operate on the exact same raw file (`online_retail_II.csv`) and enforce identical business-logic cleaning rules:

- **Returns & Cancellations:** Invoices starting with `"C"` and negative quantities (`Quantity <= 0`) are tracked separately in Power BI to quantify return leakage, and excluded in R to model clean purchasing baskets.
- **Non-Product Codes:** Removed administrative and accounting codes (`POST`, `DOT`, `M`, `BANK CHARGES`, `AMAZONFEE`, `D`, `ADJUST`, etc.).
- **Missing Prices & Descriptions:** Excluded rows with null descriptions or `Price <= 0`.
- **Guest Checkout (`Customer ID`):** Retained in R for accurate basket composition (valid invoice numbers), while Power BI RFM segmentation focuses on the **5,877 identified customers**.
- **Retail Basket Filtering (R):** Filtered to invoices with **2 to 50 distinct items** (90th percentile cutoff) to exclude single-item orders and extreme wholesale purchases → **32,351 retail baskets** and **5,169 unique SKUs** (0.34% matrix density).

---

## Key Deliverables

| Deliverable | Description |
| :--- | :--- |
| **`CommercialAnalysis_RevenueOptimization.pdf`** | Full 9-page executive report (LaTeX / Overleaf) matching the *quiet luxury* palette. |
| **`OnlineRetail_Dashboard.pbix`** | Interactive 3-page Power BI dashboard (Star Schema, DAX, What-If simulator, RFM). |
| **`OnlineRetail_Short.mp4`** | 52-second walkthrough video demonstrating filters, navigation, and dynamic simulation. |
| **`market_basket_analysis.qmd`** | Reproducible R / Quarto script implementing Apriori, sensitivity analysis, and plots. |

---

## Power BI Dashboard

Designed with a minimalist *quiet luxury* aesthetic (`#1A1A1A` charcoal, `#B59461` champagne, `#F7F5F2` cream) on a clean Star Schema (`Fact_Sales`, `Dim_Customer`, `Dim_Product`, `Dim_Calendar`).

1. **Page 1 — Executive Overview:** Net Sales (`19.41M€`), Total Orders (`39,524`), AOV (`509.48 €`), Return Rate (`3.61%`), monthly seasonality, top 5 markets, and top 5 SKUs.
2. **Page 2 — Product & Returns:** SKU performance matrix, top return offenders (e.g., `REGENCY CAKESTAND 3 TIER` at **4.86% return rate**), and a dynamic **What-If parameter (`Return Reduction (%)`)** calculating `Recovered Revenue` and `New Return Rate (%)`.
3. **Page 3 — Customer Intelligence (RFM):** Segmentation of **5,877 identified customers**, highlighting **973 Champions (VIP)** (`11.2M€`) and **793 At Risk** customers (`1.6M€` at stake).

---

## Market Basket Analysis (R)

Using `arules` and `arulesViz` with thresholds selected via a 6-pair sensitivity analysis (**min. support = 0.01**, **min. confidence = 0.50**, `maxlen = 3`), **46 non-redundant rules** were extracted and filtered to **lift > 5 & support > 0.012** (**30 high-impact rules**).

| Antecedent (LHS) | Consequent (RHS) | Supp. | Conf. | Lift | Conv. | Orders |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| PINK REGENCY TEACUP + ROSES REGENCY TEACUP | GREEN REGENCY TEACUP | 0.0134 | **0.9061** | 37.68 | **10.50** | 434 |
| GREEN REGENCY TEACUP + PINK REGENCY TEACUP | ROSES REGENCY TEACUP | 0.0134 | 0.8477 | 31.06 | 6.48 | 434 |
| SET/6 RED SPOTTY PAPER CUPS | SET/6 RED SPOTTY PAPER PLATES | 0.0125 | 0.7435 | **42.57** | 3.85 | 403 |
| SET/6 RED SPOTTY PAPER PLATES | SET/6 RED SPOTTY PAPER CUPS | 0.0125 | 0.7133 | **42.57** | 3.44 | 403 |

**Lead Rule:** 9 out of 10 buyers who add both the `PINK` and `ROSES` *Regency* teacups also add the `GREEN` variant (**434 invoices, lift 37.68, conviction 10.50**).

---

## Strategic Recommendations

1. **Curated Collection Bundling:** Launch a ready-to-ship 3-piece *Regency* teacup trio box and implement one-click cart cross-sell prompts for occasion pairings (`SET/6 RED SPOTTY PAPER CUPS & PLATES`).
2. **VIP-First Activation:** Offer early bundle access to the **973 Champions (VIP)** segment (`11.2M€`) and trigger win-back campaigns for **793 At Risk** buyers (`1.6M€`).
3. **Return Leakage Control:** Audit packaging, sizing expectations, and product descriptions on top return SKUs (`REGENCY CAKESTAND 3 TIER`, `WHITE HANGING HEART T-LIGHT HOLDER`).

---

## Limitations & Enterprise Production Roadmap

- **Revenue vs. Gross Margin:** Modeled on top-line revenue due to the absence of unit cost (`COGS`) and reverse-logistics data.
- **Guest Checkout:** RFM segmentation covers only identified buyers (5,877 customers).
- **Causal Validation:** Historical co-occurrence does not guarantee causal uplift.
- **Next Steps in Production:** Automated incremental refreshes, **Row-Level Security (RLS)** in Power BI Service, `COGS`/margin integration, and live **A/B testing** of cross-sell prompts and bundles.

---

## Repository Structure

```text
├── data/                    # Instructions / link to raw Online Retail II CSV
├── dashboard/               # Power BI (.pbix) & walkthrough video (.mp4)
├── r_analysis/              # Quarto (.qmd) script & exported figures
├── report/                  # Final LaTeX PDF report & screenshots
└── README.md
