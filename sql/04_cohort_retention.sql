-- PROJECT: Subscription Intelligence
-- MODULE: Cohort Retention Analysis
-- AUTHOR: Shambhavi Jha

-- Observation cutoff: December 2025
-- Month 0 represents the initial cohort baseline.
-- Unobserved future months are excluded.

WITH RECURSIVE month_offsets AS (

    SELECT 0 AS month_number

    UNION ALL

    SELECT month_number + 1
    FROM month_offsets
    WHERE month_number < 35

),

customer_cohorts AS (

    SELECT
        subscription_id,
        account_id,
        STRFTIME('%Y-%m', started_at) AS cohort_month,
        DATE(started_at, 'start of month') AS cohort_date,

        CASE
            WHEN ended_at IS NULL OR ended_at = ''
                THEN NULL
            ELSE
                (
                    CAST(STRFTIME('%Y', ended_at) AS INTEGER)
                    - CAST(STRFTIME('%Y', started_at) AS INTEGER)
                ) * 12
                +
                (
                    CAST(STRFTIME('%m', ended_at) AS INTEGER)
                    - CAST(STRFTIME('%m', started_at) AS INTEGER)
                )
        END AS cancellation_month_offset

    FROM subscriptions

),

cohort_sizes AS (

    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_month

),

retention_data AS (

    SELECT
        c.cohort_month,
        m.month_number,

        SUM(
            CASE
                WHEN m.month_number = 0 THEN 1

                WHEN c.cancellation_month_offset IS NULL
                    THEN 1

                WHEN c.cancellation_month_offset
                    > m.month_number THEN 1

                ELSE 0
            END
        ) AS retained_customers

    FROM customer_cohorts c
    CROSS JOIN month_offsets m

    WHERE DATE(
        c.cohort_date,
        '+' || m.month_number || ' months'
    ) <= '2025-12-01'

    GROUP BY
        c.cohort_month,
        m.month_number

)

SELECT
    r.cohort_month,
    r.month_number,
    s.cohort_size,
    r.retained_customers,

    s.cohort_size - r.retained_customers
        AS lost_customers,

    ROUND(
        r.retained_customers * 100.0
        / NULLIF(s.cohort_size, 0), 2
    ) AS retention_rate,

    ROUND(
        (s.cohort_size - r.retained_customers)
        * 100.0 / NULLIF(s.cohort_size, 0), 2
    ) AS cumulative_churn_rate

FROM retention_data r
JOIN cohort_sizes s
    ON r.cohort_month = s.cohort_month

ORDER BY
    r.cohort_month,
    r.month_number;