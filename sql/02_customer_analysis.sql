-- PROJECT: Subscription Intelligence
-- MODULE: Customer and Acquisition Analysis
-- AUTHOR: Shambhavi Jha

-- 1. Total customers

SELECT COUNT(DISTINCT account_id) AS total_customers
FROM accounts;

-- 2. Customers by region

SELECT
    region,
    COUNT(*) AS total_customers
FROM accounts
GROUP BY region
ORDER BY total_customers DESC;

-- 3. Customers by segment

SELECT
    segment,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM accounts), 2
    ) AS customer_percentage
FROM accounts
GROUP BY segment
ORDER BY total_customers DESC;

-- 4. Customers by acquisition channel

SELECT
    acquisition_channel,
    COUNT(*) AS total_customers
FROM accounts
GROUP BY acquisition_channel
ORDER BY total_customers DESC;

-- 5. Customers by subscription plan

SELECT
    p.plan_name,
    COUNT(s.subscription_id) AS total_subscriptions
FROM subscriptions s
JOIN plans p
    ON s.plan_id = p.plan_id
GROUP BY p.plan_name
ORDER BY total_subscriptions DESC;

-- 6. Monthly subscription acquisitions

SELECT
    STRFTIME('%Y-%m', started_at) AS acquisition_month,
    COUNT(*) AS new_subscriptions
FROM subscriptions
GROUP BY acquisition_month
ORDER BY acquisition_month;

-- 7. Monthly acquisitions and cancellations

WITH RECURSIVE months(month_start) AS (
    SELECT DATE(MIN(started_at), 'start of month')
    FROM subscriptions

    UNION ALL

    SELECT DATE(month_start, '+1 month')
    FROM months
    WHERE month_start < '2025-12-01'
),

acquisitions AS (
    SELECT
        STRFTIME('%Y-%m', started_at) AS month,
        COUNT(*) AS new_customers
    FROM subscriptions
    GROUP BY month
),

cancellations AS (
    SELECT
        STRFTIME('%Y-%m', ended_at) AS month,
        COUNT(*) AS cancelled_customers
    FROM subscriptions
    WHERE status = 'cancelled'
    GROUP BY month
)

SELECT
    STRFTIME('%Y-%m', m.month_start) AS month,
    COALESCE(a.new_customers, 0) AS new_customers,
    COALESCE(c.cancelled_customers, 0)
        AS cancelled_customers,
    COALESCE(a.new_customers, 0)
        - COALESCE(c.cancelled_customers, 0)
        AS net_customer_growth,

    SUM(
        COALESCE(a.new_customers, 0)
        - COALESCE(c.cancelled_customers, 0)
    ) OVER (ORDER BY m.month_start)
        AS cumulative_active_customers

FROM months m
LEFT JOIN acquisitions a
    ON STRFTIME('%Y-%m', m.month_start) = a.month
LEFT JOIN cancellations c
    ON STRFTIME('%Y-%m', m.month_start) = c.month
ORDER BY m.month_start;

-- 8. Single-seat and multi-seat subscriptions

SELECT
    STRFTIME('%Y-%m', started_at) AS month,
    COUNT(*) AS total_subscriptions,

    SUM(CASE WHEN seats = 1
        THEN 1 ELSE 0 END) AS single_seat,

    SUM(CASE WHEN seats > 1
        THEN 1 ELSE 0 END) AS multi_seat

FROM subscriptions
GROUP BY month
ORDER BY month;