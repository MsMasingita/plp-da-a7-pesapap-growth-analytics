# PesaPap Growth Analytics & Onboarding A/B Experiment

## Project Summary
This project evaluates growth performance, customer retention, and an onboarding A/B experiment for **PesaPap**, a Kenyan digital-payments startup. Using a SQLite relational database (`pesapap.db`), SQL analytical queries, and Python (`pandas`, `numpy`, `scipy`, `seaborn`, `matplotlib`), the analysis delivers:
1. **Data Validation:** Detection and filtering of synthetic pre-signup transaction records (`txn_date < signup_date`).
2. **SQL Business Analytics:** Eight business queries (`a`–`h`) covering product performance, top counties, monthly running totals (`strftime` + window function), acquisition channels (`JOIN`), top users (`RANK()`), high-ATV products (`HAVING`), user value tiers (`CTE` + `CASE WHEN`), and month-over-month active user changes (`LAG`).
3. **KPI Scorecard & Metric Dictionary:** Core growth metrics with standardized business definitions and formulas.
4. **Customer Analytics:** RFM segmentation and monthly cohort retention heatmap with incomplete trailing periods flagged.
5. **Onboarding Experiment Analysis:** Randomized A/B test evaluation comparing the existing onboarding flow (Group A) against a simplified sign-up screen (Group B).

---

## Database Schema & Table Descriptions

The SQLite database `pesapap.db` contains three relational tables generated from `generate_data.py` (seed `77`):

### 1. `users` (3,000 rows)
Stores registered user profile and acquisition metadata.
- **`user_id` (Primary Key, INTEGER):** Unique identifier for each registered PesaPap user (`1`–`3000`).
- **`signup_date` (TEXT):** Account registration date (`YYYY-MM-DD`, spanning `2026-01-01` to `2026-04-30`).
- **`county` (TEXT):** Kenyan county of registration (`Nairobi`, `Mombasa`, `Kisumu`, `Nakuru`, `Eldoret`).
- **`acquisition_channel` (TEXT):** Marketing channel that acquired the user (`Referral`, `Social`, `Agent`, `Search`).

### 2. `transactions` (12,000 raw rows)
Logs individual payment transactions across PesaPap products.
- **`txn_id` (Primary Key, INTEGER):** Unique transaction identifier (`1`–`12000`).
- **`user_id` (Foreign Key → `users.user_id`, INTEGER):** Identifier of the user initiating the transaction.
- **`txn_date` (TEXT):** Date of the transaction (`YYYY-MM-DD`).
- **`product` (TEXT):** Payment product category (`Send Money`, `Airtime`, `Bill Pay`, `Merchant Pay`).
- **`amount` (REAL):** Transaction value in Kenyan Shillings (`KES`).

### 3. `experiment` (3,000 rows)
Tracks randomized assignment and conversion outcomes for the onboarding flow experiment.
- **`user_id` (Primary Key & Foreign Key → `users.user_id`, INTEGER):** Unique identifier linking each experiment participant to `users`.
- **`group` (TEXT):** Experiment arm (`A` = Control existing flow; `B` = Treatment simplified sign-up screen).
- **`converted` (INTEGER):** Binary conversion indicator (`1` = completed onboarding conversion, `0` = did not convert).

---

## Repository Structure
```text
plp-da-a7-pesapap-growth-analytics/
├── .gitignore               # Excludes *.db and generated *.csv files
├── README.md                # Project documentation, schema, setup, and headline recommendation
├── generate_data.py         # Synthetic dataset generator (seed 77)
├── pesapap_analysis.ipynb   # End-to-end SQLite setup, SQL queries, KPIs, RFM, cohorts, and A/B test
├── requirements.txt         # Python dependencies
├── reports/
│   └── growth_memo.md       # One-page executive growth memo (Result, Impact, Recommendation, Caveats)
└── sql/
    └── queries.sql          # Validation query and business questions a–h
