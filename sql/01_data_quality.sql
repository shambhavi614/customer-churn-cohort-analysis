-- PROJECT: Subscription Intelligence
-- MODULE: Data Quality and Validation
-- AUTHOR: Shambhavi Jha

-- 1. Validate table record counts

SELECT 'accounts' AS table_name, COUNT(*) AS total_records
FROM accounts
UNION ALL
SELECT 'subscriptions', COUNT(*) FROM subscriptions
UNION ALL
SELECT 'plans', COUNT(*) FROM plans
UNION ALL
SELECT 'invoices', COUNT(*) FROM invoices
UNION ALL
SELECT 'payments', COUNT(*) FROM payments;

-- 2. Check duplicate customer IDs

SELECT account_id, COUNT(*) AS duplicate_count
FROM accounts
GROUP BY account_id
HAVING COUNT(*) > 1;

-- 3. Check duplicate subscription IDs

SELECT subscription_id, COUNT(*) AS duplicate_count
FROM subscriptions
GROUP BY subscription_id
HAVING COUNT(*) > 1;

-- 4. Check missing customer information

SELECT
    SUM(CASE WHEN region IS NULL OR region = ''
        THEN 1 ELSE 0 END) AS missing_region,
    SUM(CASE WHEN segment IS NULL OR segment = ''
        THEN 1 ELSE 0 END) AS missing_segment,
    SUM(CASE WHEN acquisition_channel IS NULL
        OR acquisition_channel = ''
        THEN 1 ELSE 0 END) AS missing_channel
FROM accounts;

-- 5. Validate subscription status

SELECT status, COUNT(*) AS total_subscriptions
FROM subscriptions
GROUP BY status;

-- 6. Validate subscription date range

SELECT
    MIN(started_at) AS earliest_subscription,
    MAX(started_at) AS latest_subscription,
    MIN(NULLIF(ended_at, '')) AS earliest_cancellation,
    MAX(NULLIF(ended_at, '')) AS latest_cancellation
FROM subscriptions;

-- 7. Check inconsistent subscription records

SELECT *
FROM subscriptions
WHERE
    (status = 'active'
     AND NULLIF(ended_at, '') IS NOT NULL)
    OR
    (status = 'cancelled'
     AND NULLIF(ended_at, '') IS NULL);

-- 8. Check invalid subscription dates

SELECT *
FROM subscriptions
WHERE DATE(ended_at) < DATE(started_at);

-- 9. Check orphan subscription records

SELECT s.*
FROM subscriptions s
LEFT JOIN accounts a
    ON s.account_id = a.account_id
WHERE a.account_id IS NULL;

-- 10. Check invalid revenue values

SELECT *
FROM subscriptions
WHERE mrr < 0 OR mrr IS NULL;