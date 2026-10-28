WITH test_results AS (

    -- Test 1: Raw and staging row counts match
    SELECT
        'row_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(*) FROM RAW.RAW_ORDER_PAYMENTS)
            =
            (SELECT COUNT(*) FROM STAGING.STG_ORDER_PAYMENTS),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: Composite payment keys are unique
    SELECT
        'duplicate_payment_keys',
        COUNT(*)
    FROM (
        SELECT order_id, payment_sequential
        FROM STAGING.STG_ORDER_PAYMENTS
        GROUP BY order_id, payment_sequential
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: Required payment fields are populated
    SELECT
        'null_required_fields',
        COUNT(*)
    FROM STAGING.STG_ORDER_PAYMENTS
    WHERE order_id IS NULL
       OR payment_sequential IS NULL
       OR payment_type IS NULL
       OR payment_value IS NULL

    UNION ALL

    -- Test 4: No negative payment amounts
    SELECT
        'negative_payment_values',
        COUNT(*)
    FROM STAGING.STG_ORDER_PAYMENTS
    WHERE payment_value < 0

    UNION ALL

    -- Test 5: All payments reference existing orders
    SELECT
        'orphan_payments',
        COUNT(*)
    FROM STAGING.STG_ORDER_PAYMENTS p
    LEFT JOIN STAGING.STG_ORDERS o
        ON p.order_id = o.order_id
    WHERE o.order_id IS NULL

    UNION ALL

    -- Test 6: Raw and staging financial totals match
    SELECT
        'payment_total_mismatch',
        IFF(
            (SELECT SUM(payment_value)
             FROM RAW.RAW_ORDER_PAYMENTS)
            =
            (SELECT SUM(payment_value)
             FROM STAGING.STG_ORDER_PAYMENTS),
            0, 1
        )

)

SELECT *
FROM test_results
WHERE failure_count > 0;