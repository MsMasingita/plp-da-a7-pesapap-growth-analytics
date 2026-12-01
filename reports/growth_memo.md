# Growth Analytics Memo: PesaPap Onboarding Flow Experiment & Performance Review

**To:** Head of Growth, PesaPap  
**From:** Growth Analytics  
**Subject:** Rollout Recommendation for Simplified Onboarding Screen (Variant B)  

---

## Result
In our randomized A/B experiment across **3,000 new PesaPap signups** (1,443 in Group A and 1,557 in Group B, with balanced covariate distributions across all five counties and four acquisition channels), the **simplified sign-up screen (Group B)** significantly outperformed the existing multi-step onboarding flow (Group A):
- **Group A (Control) Conversion Rate:** **10.46%** (151 / 1,443 users)
- **Group B (Simplified Flow) Conversion Rate:** **13.81%** (215 / 1,557 users)
- **Lift & Statistical Significance:** **+3.34 percentage points** absolute lift (**+31.96% relative lift**), statistically significant at $\alpha = 0.05$ ($\chi^2 = 7.8197$, $p = 0.0052$, 95% CI: **[+1.01 pp, +5.67 pp]**).
- **Core Platform Baseline:** After filtering out 3,737 pre-signup timestamp anomalies (`txn_date < signup_date`), PesaPap recorded **8,263 valid transactions** worth **KES 10,956,778** in Total Payment Volume (TPV) across **2,716 active users** (90.53% activation rate; KES 1,326.00 ATV; KES 4,034.16 volume per active user), led by **Send Money** (34.89% of TPV) and **Champions** (24.19% of active users driving 41.83% of TPV).

---

## Impact
Scaling Variant B to 100% of incoming traffic delivers immediate top-of-funnel and downstream transaction volume gains:
- **Incremental Activated Users:** For every **10,000 prospective signups**, a +3.34 percentage point lift generates **~334 additional converted users** (95% CI: 101 to 567 incremental users) at zero extra customer acquisition cost.
- **Projected Payment Volume Upside:** At PesaPap's current average of **3.04 valid transactions per active user** and **KES 4,034.16 in payment volume per active user**, 334 incremental converted users represent roughly **KES 1.35 million in additional payment volume** (range: KES 407K to KES 2.29M) per 10,000 signups—compounding as monthly acquisition scales.

---

## Recommendation
1. **Roll out the simplified onboarding screen (Variant B) to 100% of new PesaPap signups immediately.** The conversion lift (+31.96% relative) is statistically robust ($p = 0.0052$) and expands the top of the funnel without increasing paid marketing spend.
2. **Pair the rollout with Day-7 and Day-14 lifecycle nudges targeting "Recent / Promising" (20.36% of users) and "Hibernating / Low Activity" (30.56% of users) RFM segments.** Encouraging a second **Send Money** or **Airtime** transaction will accelerate migration into **Loyal Customers** and **Champions** (which together generate 71.06% of TPV).

---

## Caveats
- **Pre-Signup Timestamp Anomalies:** Exactly **31.14% of raw transactions** (3,737 of 12,000 records, totaling KES 5,022,531) had `txn_date < signup_date` due to independent date generation and were excluded from all KPI, RFM, and cohort metrics. Engineering should enforce `txn_timestamp >= signup_timestamp` in production event logging.
- **Slight Sample Ratio Skew (SRM):** Random assignment produced a 48.1% / 51.9% split (1,443 vs. 1,557 users; SRM goodness-of-fit $p = 0.0374$). Although county and acquisition channel shares remained evenly balanced across arms, engineering should audit the randomization bucket assignment before full rollout.
- **Short-Term Conversion vs. 30-Day Retention:** The experiment tracked initial onboarding conversion (`converted`), not downstream 30-day transaction retention or ATV. Post-launch monitoring must confirm that Variant B users transact at the same frequency and volume as Group A.
- **Right-Censored Cohort Window & KYC Compliance:** June 2026 covers only a partial month (13 days), creating incomplete trailing cells across all four signup cohorts. Additionally, product and compliance teams must confirm that the simplified screen preserves all Central Bank of Kenya (CBK) KYC and anti-fraud checks.
