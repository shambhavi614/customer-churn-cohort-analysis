-- PROJECT: Subscription Intelligence
-- MODULE: Payment Performance Analysis
-- AUTHOR: Shambhavi Jha

-- 1. Payment status distribution

SELECT
    payment_status,
    COUNT(*) AS total_attempts,
    ROUND(SUM(amount), 2) AS total_attempted_amount,
    ROUND(AVG(amount), 2) AS average_amount
FROM payments
GROUP BY payment_status;

-- 2. Overall payment failure rate

SELECT
    COUNT(*) AS total_payment_attempts,

    SUM(CASE WHEN payment_status = 'failed'
        THEN 1 ELSE 0 END) AS failed_attempts,

    SUM(CASE WHEN payment_status = 'succeeded'
        THEN 1 ELSE 0 END) AS successful_attempts,

    ROUND(
        100.0 * SUM(
            CASE WHEN payment_status = 'failed'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS failed_payment_rate

FROM payments;

-- 3. Monthly payment failure trends

SELECT
    STRFTIME('%Y-%m', attempted_at) AS payment_month,
    COUNT(*) AS total_attempts,

    SUM(CASE WHEN payment_status = 'failed'
        THEN 1 ELSE 0 END) AS failed_attempts,

    ROUND(
        100.0 * SUM(
            CASE WHEN payment_status = 'failed'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS failure_rate

FROM payments
GROUP BY payment_month
ORDER BY payment_month;

-- 4. Invoice recovery analysis
-- Recovery indicator means the invoice has both
-- failed and successful payment attempts.
-- It does not establish full invoice settlement.

WITH invoice_payment_summary AS (

    SELECT
        i.invoice_id,

        SUM(CASE WHEN p.payment_status = 'failed'
            THEN 1 ELSE 0 END) AS failed_attempts,

        SUM(CASE WHEN p.payment_status = 'succeeded'
            THEN 1 ELSE 0 END) AS successful_attempts

    FROM invoices i
    LEFT JOIN payments p
        ON i.invoice_id = p.invoice_id

    GROUP BY i.invoice_id

)

SELECT
    COUNT(*) AS total_invoices,

    SUM(CASE WHEN failed_attempts > 0
        THEN 1 ELSE 0 END) AS invoices_with_failures,

    SUM(CASE WHEN failed_attempts > 0
        AND successful_attempts > 0
        THEN 1 ELSE 0 END) AS recovered_invoices,

    SUM(CASE WHEN failed_attempts > 0
        AND successful_attempts = 0
        THEN 1 ELSE 0 END) AS unresolved_invoices,

    ROUND(
        100.0 * SUM(
            CASE WHEN failed_attempts > 0
            AND successful_attempts > 0
            THEN 1 ELSE 0 END
        ) /
        NULLIF(
            SUM(CASE WHEN failed_attempts > 0
                THEN 1 ELSE 0 END), 0
        ), 2
    ) AS invoice_recovery_indicator

FROM invoice_payment_summary;

-- 5. Payment failure exposure by subscription status
-- Association does not establish causation.

WITH subscription_payment_history AS (

    SELECT
        s.subscription_id,
        s.status,

        MAX(
            CASE WHEN p.payment_status = 'failed'
                THEN 1 ELSE 0 END
        ) AS experienced_failure

    FROM subscriptions s

    LEFT JOIN invoices i
        ON s.subscription_id = i.subscription_id

    LEFT JOIN payments p
        ON i.invoice_id = p.invoice_id

    GROUP BY s.subscription_id, s.status

)

SELECT
    status,
    COUNT(*) AS total_subscriptions,
    SUM(experienced_failure) AS subscriptions_with_failures,

    ROUND(
        SUM(experienced_failure) * 100.0
        / COUNT(*), 2
    ) AS failure_exposure_percentage

FROM subscription_payment_history
GROUP BY status;

-- 6. Payment failure rate by subscription plan

SELECT
    pl.plan_name,
    COUNT(*) AS total_payment_attempts,

    SUM(CASE WHEN p.payment_status = 'failed'
        THEN 1 ELSE 0 END) AS failed_attempts,

    ROUND(
        100.0 * SUM(
            CASE WHEN p.payment_status = 'failed'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS failure_rate

FROM payments p
JOIN invoices i
    ON p.invoice_id = i.invoice_id
JOIN subscriptions s
    ON i.subscription_id = s.subscription_id
JOIN plans pl
    ON s.plan_id = pl.plan_id

GROUP BY pl.plan_name
ORDER BY failure_rate DESC;