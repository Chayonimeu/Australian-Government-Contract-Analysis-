# Australian Government Procurement Intelligence Analysis (Jan–Sep 2025)

![Python](https://img.shields.io/badge/Python-Data%20Analysis-blue)
![SQL](https://img.shields.io/badge/SQL-Data%20Warehouse-green)
![PowerBI](https://img.shields.io/badge/PowerBI-Executive%20Dashboard-yellow)
![Tableau](https://img.shields.io/badge/Tableau-Business%20Intelligence-orange)
![Machine Learning](https://img.shields.io/badge/Machine%20Learning-Logistic%20Regression-red)

End-to-end analytics project analysing **Australian Federal Government procurement spending** using **SQL, Python, Machine Learning, Power BI, and Tableau**.

Dataset Source: **AusTender Federal Procurement Contracts (Jan–Sep 2025)**

This project simulates a **real-world government analytics engagement**, combining **data engineering, economic analysis, and predictive modelling** to generate procurement intelligence insights.

---

# Executive Summary

This analysis evaluates **federal procurement spending patterns, supplier market structure, and high-value contract dynamics**.

Key insights include:

• **Department of Defence dominates procurement spending (~$22B)**, accounting for the largest share of federal contracts.  
• **7% of contracts generate ~89% of total procurement expenditure**, confirming a strong Pareto distribution.  
• Supplier spending shows **extreme inequality (Gini ≈ 0.95)** but **low market concentration (HHI ≈ 0.009)**.  
• High-value contracts (**>$1M**) can be predicted with strong separability (**ROC-AUC ≈ 0.87**).  

These results reveal a procurement ecosystem characterised by:

• Strategic multi-year contracts  
• A core tier of large contractors  
• Thousands of smaller suppliers forming a long-tail market structure.

---

# Project Objectives

The project investigates key procurement intelligence questions:

1. Which government agencies account for the largest share of procurement spending?
2. Which suppliers receive the highest contract value?
3. Is government spending concentrated among a small group of vendors?
4. Which industries dominate procurement activity?
5. Do procurement patterns follow financial-year cycles?
6. Can contract metadata predict **high-value procurement events**?

---

# Dataset Overview

**Source:** AusTender Open Data  
**Period:** January – September 2025

| Metric | Value |
|------|------|
Total Contracts | 44,603 |
Total Procurement Spend | ~$51.98B |
Unique Suppliers | 16,924 |

The dataset includes procurement metadata such as:

- Government agency
- Supplier
- Contract category
- Contract value
- Contract duration
- Contract publication dates

---

# Procurement Intelligence KPIs

The dashboards monitor procurement performance indicators commonly used in public-sector financial oversight.

| KPI | Description |
|----|----|
Total Contract Value | Total procurement expenditure |
Total Contracts | Number of contracts awarded |
Average Contract Value | Mean contract size |
High-Value Contract % | Share of contracts above $1M |
Supplier Concentration (CR5 / CR10) | Share of spend controlled by top suppliers |
Gini Coefficient | Supplier spending inequality |
HHI | Market concentration index |
Monthly Spend Growth | Procurement seasonality indicator |

---

# Project Architecture
aus-gov-procurement-analysis/

data/
AusTender Contracts Jan2025_Sep2025.xlsx
austender_cleaned_2025.csv
procurement_final_dataset.csv

notebooks/
01_data_cleaning.ipynb
02_advanced.ipynb

sql/
Analytical-Advance.sql



powerbi/
AusTender.pbix

tableau/
AusTender.twbx

dashboard_screenshots/


README.md

---

# Data Engineering

Python was used to clean and prepare the raw dataset.

Key feature engineering steps:

• Contract duration calculation  
• Contract value segmentation  
• Supplier participation frequency  
• Log transformation of contract values  

Engineered variables:
contract_duration_days
value_band
supplier_frequency
log_value

These variables enable **market concentration analysis and predictive modelling**.

---

# Data Warehouse Design

A **star schema** data warehouse was designed to support structured SQL analytics.

### Fact Table

**contracts**

| Column |
|------|
cn_id  
agency_id  
supplier_id  
category_id  
publish_date  
contract_start_date  
contract_end_date  
execution_date  
value_aud  
contract_duration_days  
value_band  
supplier_frequency  
log_value  

### Dimension Tables

**agency_dim**

- agency_id
- agency_name

**supplier_dim**

- supplier_id
- supplier_name

**category_dim**

- category_id
- category_name

---

# Key Analytical Insights

## Agency Spending Power

The **Department of Defence** accounts for the largest share of procurement spending.

| Agency | Contracts | Spend |
|------|------|------|
Department of Defence | 17,157 | ~$22.15B |

Defence procurement is **2–3× larger than the next agency**, reflecting large-scale capability and infrastructure investments.

---

## Supplier Concentration

| Metric | Value |
|------|------|
CR5 | ~16% |
Top 10 Share | ~23.5% |
Top 20 Share | ~33.9% |

Interpretation:

The procurement ecosystem contains a **strategic supplier core**, alongside a broad competitive supplier base.

---

## Procurement Seasonality

Government procurement shows strong **financial-year spending cycles**.

Major spending spikes:

| Month | Spend |
|------|------|
July 2025 | ~$11.6B |
September 2025 | ~$12.3B |

These spikes reflect **large multi-year contracts and fiscal cycle procurement activity**.

---

## Contract Value Distribution

Procurement spending follows a **Pareto distribution**.

| Value Band | Contracts | Spend |
|------|------|------|
> $1M | 3,109 | $46.23B |
$250K–$1M | 8,242 | $3.84B |
$50K–$250K | 13,081 | $1.44B |
< $50K | 20,171 | $457M |

**7% of contracts generate ~89% of procurement spending.**

---

# Market Structure Analysis

Advanced statistical analysis was conducted using Python.

### Gini Coefficient

**Gini ≈ 0.95**

This indicates extremely unequal supplier spending distribution.

Most suppliers receive very small contracts while a small number secure multi-billion dollar agreements.

---

### Herfindahl-Hirschman Index

**HHI ≈ 0.009**

Despite high inequality, market concentration remains low.

Interpretation:

• Highly unequal spending  
• Competitive supplier ecosystem  
• No single dominant contractor

---

# Predictive Modelling

A **logistic regression model** was developed to predict **high-value contracts (> $1M)**.

### Class Distribution

High-value contracts represent **6.9% of all contracts**, creating a class imbalance.

---

### Model Performance

| Metric | Value |
|------|------|
ROC-AUC | 0.867 |
Recall | 0.75 |
Precision | 0.23 |

The model shows that **high-value procurement events are structurally predictable** based on:

• Agency  
• Contract category  
• Supplier frequency  
• Contract duration  
• Seasonal procurement patterns  

---

# Power BI Dashboard

Interactive executive dashboard presenting procurement intelligence metrics.

### Procurement Overview

- Total procurement spend
- Total contracts
- Average contract value
- Monthly spending trend

![Power BI Dashboard 1](Page1.png)
![Power BI Dashboard 2](Page2.png)
---

# Tableau Dashboard

A Tableau version of the procurement dashboard was developed to demonstrate **cross-platform business intelligence capabilities**.

Dashboard components:

• Procurement spending overview  
• Supplier concentration analysis  
• Category exposure analysis  
• High-value contract monitoring  

![Supplier Analysis](dashboard_screenshots/supplier_analysis.png)

---

# Business Impact

This analysis provides a framework for **monitoring procurement transparency and supplier risk**.

Potential applications include:

• Identifying supplier concentration risks  
• Monitoring agency procurement behaviour  
• Detecting large procurement cycles  
• Supporting public sector financial oversight  

The predictive modelling demonstrates that **large procurement events follow identifiable structural patterns rather than random distribution**.

---

# Future Improvements

Potential extensions include:

• Random Forest / XGBoost modelling  
• Procurement time-series forecasting  
• Supplier network analysis  
• Contract risk scoring models  
• Natural language analysis of contract descriptions  

---

# Author

Data Science & Analytics Portfolio Project

Tools used:

**Python | SQL | Machine Learning | Power BI | Tableau**