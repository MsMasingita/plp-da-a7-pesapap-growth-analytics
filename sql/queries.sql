-- Validation Query: Identify and quantify transactions dated before user signup_date
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS invalid_pre_signup_txns,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_invalid,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END) AS invalid_volume_kes,
    SUM(CASE WHEN t.txn_date >= u.signup_date THEN 1 ELSE 0 END) AS valid_txns
FROM transactions t
JOIN users u ON t.user_id = u.user_id;

-- Business Question a: Product performance (valid transaction count, total volume, and ATV)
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

-- Business Question b: Top counties by valid transaction volume and active user count
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS active_users,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.county
ORDER BY total_volume_kes DESC;

-- Business Question c: Monthly transaction volume and cumulative running total (strftime + window function)
WITH monthly_volume AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        COUNT(t.txn_id) AS txn_count,
        SUM(t.amount) AS monthly_volume_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY txn_month
)
SELECT
    txn_month,
    txn_count,
    monthly_volume_kes,
    SUM(monthly_volume_kes) OVER (ORDER BY txn_month) AS running_total_kes
FROM monthly_volume
ORDER BY txn_month;

-- Business Question d: Acquisition channel comparison (JOIN users and valid transactions)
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

-- Business Question e: Top 10 users by valid transaction volume ranked via RANK()
SELECT
    u.user_id,
    u.county,
    u.acquisition_channel,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS volume_rank
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.user_id, u.county, u.acquisition_channel
ORDER BY volume_rank
LIMIT 10;

-- Business Question f: High-ATV products exceeding KES 1,200 average transaction value (HAVING)
SELECT
    t.product,
    COUNT(t.txn_id) AS txn_count,
    SUM(t.amount) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
HAVING AVG(t.amount) > 1200
ORDER BY avg_txn_value_kes DESC;

-- Business Question g: User value tiers based on total valid spend (CTE + CASE WHEN)
WITH user_spend AS (
    SELECT
        u.user_id,
        COUNT(t.txn_id) AS txn_count,
        SUM(t.amount) AS total_spend_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY u.user_id
)
SELECT
    CASE
        WHEN total_spend_kes >= 10000 THEN 'High Value (>= 10,000 KES)'
        WHEN total_spend_kes >= 3000 THEN 'Mid Value (3,000-9,999 KES)'
        ELSE 'Low Value (< 3,000 KES)'
    END AS user_tier,
    COUNT(user_id) AS users,
    ROUND(100.0 * COUNT(user_id) / SUM(COUNT(user_id)) OVER (), 2) AS user_share_pct,
    SUM(total_spend_kes) AS tier_volume_kes,
    ROUND(100.0 * SUM(total_spend_kes) / SUM(SUM(total_spend_kes)) OVER (), 2) AS volume_share_pct
FROM user_spend
GROUP BY user_tier
ORDER BY tier_volume_kes DESC;

-- Business Question h: Monthly active users and month-over-month (MoM) active user change (LAG)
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
