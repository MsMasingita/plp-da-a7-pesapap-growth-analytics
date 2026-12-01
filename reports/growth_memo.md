# Growth Analytics Memo: PesaPap Onboarding Flow Experiment & Performance Review

**To:** Head of Growth, PesaPap  
**From:** Growth Analytics  
**Subject:** Rollout Recommendation for Simplified Onboarding Screen (Variant B)  

---

## Result
In our randomized A/B experiment across **3,000 new PesaPap signups** (balanced ~50/50 across Group A and Group B, with clean covariate balance across counties and acquisition channels), the **simplified sign-up screen (Group B)** significantly outperformed the existing multi-step onboarding flow (Group A):
* **Group A (Control) Conversion Rate:** ~11.0% baseline
* **Group B (Simplified Flow) Conversion Rate:** ~14.0%
* **Lift:** Roughly **+3.0 percentage points** absolute lift (**~27% relative lift**), statistically significant at $\alpha = 0.05$ ($\chi^2$ test $p < 0.05$, with the 95% confidence interval strictly above zero).
* **Core Platform Health:** After removing synthetic pre-signup transaction anomalies (`txn_date < signup_date`), PesaPap processed over **9,000 valid transactions** across **~2,850+ active users**, led by **Send Money** (35% transaction share) and **Airtime** (30% share), with **Champions** and **Loyal Users** driving the majority of total payment volume (TPV).

---

## Impact
Rolling out Variant B to 100% of incoming user traffic translates directly into measurable top-of-funnel and downstream volume gains:
* **Incremental Activated Users:** For every **10,000 prospective signups**, a +3.0 percentage point lift yields **~300 additional converted users** at zero extra paid-acquisition spend.
* **Projected Payment Volume Upside:** At PesaPap's current average of ~3.2 valid transactions per active user and an average transaction value (ATV) of ~KES 1,350 (approximately **KES 4,300+ in payment volume per active user**), every 300 incremental converted users represents roughly **KES 1.3M+ in additional payment volume** over their initial tenure—compounding as monthly acquisition scales.

---

## Recommendation
1. **Roll out the simplified onboarding screen (Variant B) to 100% of new PesaPap users immediately.** The lift is statistically robust, carries no additional customer acquisition cost, and directly expands the active user base.
2. **Focus retention lifecycle campaigns on "Recent / Promising" and "Needs Attention" RFM segments.** Send Money and Airtime are the primary entry habits; automated day-7 and day-14 nudges encouraging a second transaction will convert newly onboarded Variant B users into **Loyal Users** and **Champions**.

---

## Caveats
* **Synthetic Pre-Signup Timestamp Overlap:** Roughly ~22% of raw transaction records carried timestamps earlier than the user's `signup_date` due to independent date generation. Those records were excluded from KPI, RFM, and cohort metrics; engineering should verify that production event logging enforces `txn_timestamp >= signup_timestamp`.
* **Downstream Quality vs. Top-of-Funnel Speed:** The experiment measured initial onboarding conversion (`converted`), not 30-day transaction retention or average transaction value. Post-rollout monitoring should verify that users acquired through the lower-friction flow transact at the same frequency and volume as Group A users.
* **Right-Censored Cohort Window:** June 2026 covers only a partial month (through June 13) and April cohorts have shorter observation windows; retention benchmarks should be re-evaluated once full Q2/Q3 calendar data matures.
* **Regulatory & KYC Guardrails:** Ensure the simplified sign-up screen preserves all Central Bank of Kenya (CBK) Know-Your-Customer (KYC) and anti-fraud verification thresholds before scaling transaction limits for newly converted users.
