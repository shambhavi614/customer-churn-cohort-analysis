-- PROJECT: Subscription Intelligence
-- MODULE: Revenue and MRR Analysis
-- AUTHOR: Shambhavi Jha

-- Revenue values use dataset monetary units.
-- Cancelled MRR is not cumulative historical revenue loss.

-- 1. Revenue summary by subscription status

SELECT
    status,
    COUNT(*) AS total_subscriptions,
    ROUND(SUM(mrr), 2) AS total_mrr,
    ROUND(AVG(mrr), 2) AS average_mrr
FROM subscriptions
GROUP BY status;

-- 2. Active monthly recurring revenue

SELECT
    COUNT(*) AS active_subscriptions,
    ROUND(SUM(mrr), 2) AS active_mrr,
    ROUND(AVG(mrr), 2) AS average_active_mrr
FROM subscriptions
WHERE status = 'active';

-- 3. Cancelled subscription MRR

SELECT
    COUNT(*) AS cancelled_subscriptions,
    ROUND(SUM(mrr), 2) AS cancelled_mrr,
    ROUND(AVG(mrr), 2) AS average_cancelled_mrr
FROM subscriptions
WHERE status = 'cancelled';

-- 4. Cancelled MRR by subscription plan

WITH plan_revenue AS (

    SELECT
        p.plan_name,
        COUNT(*) AS cancelled_subscriptions,
        SUM(s.mrr) AS cancelled_mrr,
        AVG(s.mrr) AS average_cancelled_mrr

    FROM subscriptions s
    JOIN plans p
        ON s.plan_id = p.plan_id

    WHERE s.status = 'cancelled'
    GROUP BY p.plan_name

)

SELECT
    plan_name,
    cancelled_subscriptions,
    ROUND(cancelled_mrr, 2) AS cancelled_mrr,
    ROUND(average_cancelled_mrr, 2)
        AS average_cancelled_mrr,

    ROUND(
        cancelled_mrr * 100.0 /
        NULLIF(SUM(cancelled_mrr) OVER (), 0), 2
    ) AS revenue_loss_share

FROM plan_revenue
ORDER BY cancelled_mrr DESC;

-- 5. Cancelled MRR by customer segment

SELECT
    a.segment,
    COUNT(*) AS cancelled_customers,
    ROUND(SUM(s.mrr), 2) AS cancelled_mrr
FROM subscriptions s
JOIN accounts a
    ON s.account_id = a.account_id
WHERE s.status = 'cancelled'
GROUP BY a.segment
ORDER BY cancelled_mrr DESC;

-- 6. Monthly cancelled MRR

SELECT
    STRFTIME('%Y-%m', ended_at) AS cancellation_month,
    COUNT(*) AS cancelled_subscriptions,
    ROUND(SUM(mrr), 2) AS cancelled_mrr
FROM subscriptions
WHERE status = 'cancelled'
GROUP BY cancellation_month
ORDER BY cancellation_month;

-- 7. Revenue exposure by acquisition channel

SELECT
    a.acquisition_channel,
    COUNT(*) AS cancelled_subscriptions,
    ROUND(SUM(s.mrr), 2) AS cancelled_mrr
FROM subscriptions s
JOIN accounts a
    ON s.account_id = a.account_id
WHERE s.status = 'cancelled'
GROUP BY a.acquisition_channel
ORDER BY cancelled_mrr DESC;

-- 8. Hypothetical revenue retention scenario
-- Assumption: 10% of cancelled Enterprise and Scale
-- subscription value can be retained or recovered.

SELECT
    ROUND(SUM(s.mrr), 2) AS targeted_cancelled_mrr,

    ROUND(SUM(s.mrr) * 0.10, 2)
        AS potential_monthly_revenue_retention

FROM subscriptions s
JOIN plans p
    ON s.plan_id = p.plan_id

WHERE s.status = 'cancelled'
    AND LOWER(p.plan_name) IN ('enterprise', 'scale');