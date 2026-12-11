-- PROJECT: Subscription Intelligence
-- MODULE: Customer Churn Analysis
-- AUTHOR: Shambhavi Jha

-- 1. Overall cancellation proportion
-- Not a monthly or annual churn rate.

SELECT
    COUNT(*) AS total_subscriptions,

    SUM(CASE WHEN status = 'active'
        THEN 1 ELSE 0 END) AS active_subscriptions,

    SUM(CASE WHEN status = 'cancelled'
        THEN 1 ELSE 0 END) AS cancelled_subscriptions,

    ROUND(
        100.0 * SUM(
            CASE WHEN status = 'cancelled'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS cancellation_rate

FROM subscriptions;

-- 2. Cancellation rate by subscription plan

SELECT
    p.plan_name,
    COUNT(*) AS total_subscriptions,

    SUM(CASE WHEN s.status = 'cancelled'
        THEN 1 ELSE 0 END) AS cancelled,

    SUM(CASE WHEN s.status = 'active'
        THEN 1 ELSE 0 END) AS active,

    ROUND(
        100.0 * SUM(
            CASE WHEN s.status = 'cancelled'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS cancellation_rate

FROM subscriptions s
JOIN plans p
    ON s.plan_id = p.plan_id
GROUP BY p.plan_name
ORDER BY cancellation_rate DESC;

-- 3. Cancellation rate by customer segment

SELECT
    a.segment,
    COUNT(*) AS total_customers,

    SUM(CASE WHEN s.status = 'cancelled'
        THEN 1 ELSE 0 END) AS cancelled_customers,

    ROUND(
        100.0 * SUM(
            CASE WHEN s.status = 'cancelled'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS cancellation_rate

FROM subscriptions s
JOIN accounts a
    ON s.account_id = a.account_id
GROUP BY a.segment
ORDER BY cancellation_rate DESC;

-- 4. Cancellation rate by acquisition channel

SELECT
    a.acquisition_channel,
    COUNT(*) AS total_customers,

    SUM(CASE WHEN s.status = 'cancelled'
        THEN 1 ELSE 0 END) AS cancelled_customers,

    ROUND(
        100.0 * SUM(
            CASE WHEN s.status = 'cancelled'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS cancellation_rate

FROM subscriptions s
JOIN accounts a
    ON s.account_id = a.account_id
GROUP BY a.acquisition_channel
ORDER BY cancellation_rate DESC;

-- 5. Cancellation rate by region

SELECT
    a.region,
    COUNT(*) AS total_customers,

    SUM(CASE WHEN s.status = 'cancelled'
        THEN 1 ELSE 0 END) AS cancelled_customers,

    ROUND(
        100.0 * SUM(
            CASE WHEN s.status = 'cancelled'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS cancellation_rate

FROM subscriptions s
JOIN accounts a
    ON s.account_id = a.account_id
GROUP BY a.region
ORDER BY cancellation_rate DESC;

-- 6. Monthly cancellation trend

SELECT
    STRFTIME('%Y-%m', ended_at) AS cancellation_month,
    COUNT(*) AS total_cancellations
FROM subscriptions
WHERE status = 'cancelled'
    AND NULLIF(ended_at, '') IS NOT NULL
GROUP BY cancellation_month
ORDER BY cancellation_month;

-- 7. Average tenure of cancelled subscriptions

SELECT
    p.plan_name,

    ROUND(
        AVG(
            JULIANDAY(s.ended_at)
            - JULIANDAY(s.started_at)
        ) / 30.4375, 2
    ) AS average_tenure_months

FROM subscriptions s
JOIN plans p
    ON s.plan_id = p.plan_id
WHERE s.status = 'cancelled'
GROUP BY p.plan_name
ORDER BY average_tenure_months DESC;