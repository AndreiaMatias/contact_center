# Contact Center Analytics – Data Pipeline & Dashboard

## Overview

This project builds an end-to-end data pipeline and analytical layer for a contact center dataset, transforming raw operational data into a structured model ready for dashboarding and business insights.

The objective is to analyze customer satisfaction (NPS/OSAT) and identify the main drivers behind performance changes, with a focus on operational efficiency and customer experience.

## Data Architecture

The project follows a structured approach:

Raw → Staging (stg) → Analytical View (vw) → Dashboard
1. Raw Layer
Contains uncleaned operational data with inconsistencies (text, nulls, formats)
2. Staging Layer (stg_contact_center_data)

This is the core transformation layer where data is cleaned, standardized, and enriched.

Key Transformations

Data Cleaning

Removal of diacritics and normalization of text
Standardization of categorical values (e.g., service names, operation levels)
Handling of "NA" values → converted to NULL
Fix of swapped columns (City ↔ Postal_Code)

Feature Engineering

tenure_known → flag for usable tenure
Service_Phase → Post-sale vs Sale/Installation
Delivery_Type → Field vs Non-field
Customer_Type → B2B vs B2C
Billing_Type → Recurring vs One-shot
Product_Category → derived via regex classification
HT (Handling Time) → minutes between start and close
HT_response → days between creation and response

Data Enrichment

Missing Zone inferred using reliable Postal_Code → Zone mapping

Standardization

Extensive normalization of Operation_Level_3 into business-friendly categories
(e.g., "FATURACAO - 2ª VIA - FATURA", "CONTRATO - ALTERACAO")
3. Reusable SQL Functions

Defined in functions.sql to ensure modularity and consistency:

clean_text_basic() → removes accents, trims, standardizes spacing
normalize_service() → harmonizes service naming conventions
clean_service() → removes noise and irrelevant patterns
clean_operation_level() → standardizes operation categories

This modular approach improves:

Reusability
Maintainability
Scalability of transformations
4. Analytical View (vw_contact_center)

A simplified, analysis-ready layer designed for BI tools.

Purpose:
Remove unnecessary columns
Keep only business-relevant fields
Optimize performance for dashboard consumption

Includes:

Customer experience metrics (NPS, OSAT, Effort)
Operational metrics (Handling Time, Escalation)
Categorized drivers (Operation Levels, Product Category)
Time dimensions for trend analysis

## Exploratory Data Analysis (EDA)

Performed in eda_contact_center.sql.

Key Findings:
- 94% of contacts are via email
- 81% of cases are marked as immediate
- Only 1.5% are complaints → dataset is mostly operational requests
- Billing (~23%) and Contracts (~16%) are main drivers
- Lisbon (~26%) and Porto (~17%) dominate volume
- Handling and response times derived for operational analysis
- Several fields have high null rates (alerts, support fields)
Customer Experience:
NPS ≈ 16
Avg Satisfaction ≈ 7.19
Operator satisfaction is consistently higher than overall satisfaction

Insight:
Customer dissatisfaction is more linked to process inefficiencies than agent performance.

## Dashboard Objective

The dashboard focuses on:

Core Business Question:

What is driving customer dissatisfaction and how has it evolved over time?

Key Analytical Components:
NPS trend vs previous period
Volume × dissatisfaction (impact analysis)
Top complaint drivers
Operational metrics (HT, escalation)
Segmentation by:
Service
Operation category
Channel
### Design Choices
Staging-first approach → ensures clean, reusable data
Heavy categorization in SQL → reduces BI complexity
Derived metrics in SQL (HT, flags) → improves performance
View layer for BI → keeps dashboard lightweight
### Data Limitations
High percentage of nulls in some operational fields
Tenure is mostly missing or zero (~77%)
Contact method heavily skewed (email-dominant)
Some classifications rely on regex assumptions
### Next Steps / Improvements
Introduce dimensional modeling (star schema)
Improve tenure data quality or derive proxies
Build resolution rate & FCR metrics
Add customer journey tracking
Implement automated data quality checks
Extend analysis with predictive modeling (e.g., churn risk)

## Tech Stack
SQL (BigQuery)
Data Cleaning & Transformation (UDFs, CTEs)
Data Modeling (Staging + View)
BI-ready dataset for tools like Power BI