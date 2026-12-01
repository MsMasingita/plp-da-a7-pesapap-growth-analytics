-- Validation Query: Identify and quantify transactions dated before user signup_date
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS invalid_pre_signup_txns,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_invalid,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END) AS invalid_volume_kes,
    SUM(CASE WHEN t.txn_date >= u.signup_date THEN 1 ELSE 0 END) AS valid_txns
FROM transactions t
JOIN users u ON t.user_id = u.user_id;

-- Business Question a: Who are the top 10 users by total valid transaction volume (KES)?
SELECT
    u.user_id,
    u.county,
    u.acquisition_channel,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.user_id, u.county, u.acquisition_channel
ORDER BY total_volume_kes DESC
LIMIT 10;

-- Business Question b: What is the transaction volume, count, and average transaction value (ATV) per product?
SELECT
    t.product,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes,
    ROUND(100.0 * SUM(t.amount) / SUM(SUM(t.amount)) OVER (), 2) AS volume_share_pct
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY total_volume_kes DESC;

-- Business Question c: How do acquisition channels compare in transacting users, volume, and ATV?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS active_users,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.acquisition_channel
ORDER BY total_volume_kes DESC;

-- Business Question d: Which counties generated more than 1,500 valid transactions?
SELECT
    u.county,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.county
HAVING COUNT(t.txn_id) > 1500
ORDER BY txn_count DESC;

-- Business Question e: How do all counties rank by total valid transaction volume?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS active_users,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS volume_rank
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.county
ORDER BY volume_rank;

-- Business Question f: How are valid transactions distributed across Small, Medium, and Large value tiers?
SELECT
    CASE
        WHEN t.amount < 500 THEN 'Small (< 500 KES)'
        WHEN t.amount BETWEEN 500 AND 2000 THEN 'Medium (500-2,000 KES)'
        ELSE 'Large (> 2,000 KES)'
    END AS txn_tier,
    COUNT(t.txn_id) AS txn_count,
    ROUND(100.0 * COUNT(t.txn_id) / SUM(COUNT(t.txn_id)) OVER (), 2) AS txn_share_pct,
    SUM(t.amount) AS total_volume_kes,
    ROUND(100.0 * SUM(t.amount) / SUM(SUM(t.amount)) OVER (), 2) AS volume_share_pct
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY txn_tier
ORDER BY total_volume_kes DESC;

-- Business Question g: What is the monthly transaction volume and month-over-month (MoM) growth trend?
WITH monthly_volume AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        COUNT(t.txn_id) AS txn_count,
        SUM(t.amount) AS total_volume_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY txn_month
)
SELECT
    txn_month,
    txn_count,
    total_volume_kes,
    LAG(total_volume_kes) OVER (ORDER BY txn_month) AS prev_month_volume_kes,
    total_volume_kes - LAG(total_volume_kes) OVER (ORDER BY txn_month) AS mom_change_kes,
    ROUND(
        100.0 * (total_volume_kes - LAG(total_volume_kes) OVER (ORDER BY txn_month))
        / LAG(total_volume_kes) OVER (ORDER BY txn_month), 2
    ) AS mom_growth_pct,
    CASE
        WHEN LAG(total_volume_kes) OVER (ORDER BY txn_month) IS NULL THEN 'Baseline'
        WHEN total_volume_kes > LAG(total_volume_kes) OVER (ORDER BY txn_month) THEN 'Growth'
        ELSE 'Decline'
    END AS trend_status
FROM monthly_volume
ORDER BY txn_month;

-- Business Question h: How many unique users transacted each month, and how did active user count change MoM?
WITH monthly_users AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        COUNT(DISTINCT t.user_id) AS active_users,
        SUM(CASE WHEN t.product = 'Send Money' THEN 1 ELSE 0 END) AS send_money_txns
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY txn_month
)
SELECT
    txn_month,
    active_users,
    send_money_txns,
    LAG(active_users) OVER (ORDER BY txn_month) AS prev_month_users,
    active_users - LAG(active_users) OVER (ORDER BY txn_month) AS mom_user_change,
    CASE
        WHEN LAG(active_users) OVER (ORDER BY txn_month) IS NULL THEN 'Baseline'
        WHEN active_users > LAG(active_users) OVER (ORDER BY txn_month) THEN 'Expanding'
        ELSE 'Contracting'
    END AS user_base_status
FROM monthly_users
ORDER BY txn_month;
