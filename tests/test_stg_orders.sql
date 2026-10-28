-- Test 1: Raw and staging row counts must match
SELECT
    'row_count_mismatch' AS test_name,
    COUNT(*) AS failure_count
FROM (
    SELECT COUNT(*) AS row_count
    FROM RAW.RAW_ORDERS

    UNION ALL

    SELECT -COUNT(*) AS row_count
    FROM STAGING.STG_ORDERS
)
HAVING SUM(row_count) <> 0

UNION ALL

-- Test 2: Order IDs must be unique
SELECT
    'duplicate_order_ids' AS test_name,
    COUNT(*) AS failure_count
FROM (
    SELECT order_id
    FROM STAGING.STG_ORDERS
    GROUP BY order_id
    HAVING COUNT(*) > 1
)
HAVING COUNT(*) > 0

UNION ALL

-- Test 3: Order IDs cannot be NULL
SELECT
    'null_order_ids' AS test_name,
    COUNT(*) AS failure_count
FROM STAGING.STG_ORDERS
WHERE order_id IS NULL
HAVING COUNT(*) > 0

UNION ALL

-- Test 4: Delivery duration cannot be negative
SELECT
    'negative_delivery_days' AS test_name,
    COUNT(*) AS failure_count
FROM STAGING.STG_ORDERS
WHERE delivery_days < 0
HAVING COUNT(*) > 0;