WITH test_results AS (

    -- Test 1: Raw and staging row counts match
    SELECT
        'row_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(*) FROM RAW.RAW_ORDER_ITEMS)
            =
            (SELECT COUNT(*) FROM STAGING.STG_ORDER_ITEMS),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: Composite item keys are unique
    SELECT
        'duplicate_item_keys',
        COUNT(*)
    FROM (
        SELECT order_id, order_item_id
        FROM STAGING.STG_ORDER_ITEMS
        GROUP BY order_id, order_item_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: Required identifiers are populated
    SELECT
        'null_identifiers',
        COUNT(*)
    FROM STAGING.STG_ORDER_ITEMS
    WHERE order_id IS NULL
       OR order_item_id IS NULL
       OR product_id IS NULL
       OR seller_id IS NULL

    UNION ALL

    -- Test 4: Financial records are valid
    SELECT
        'invalid_financial_records',
        COUNT(*)
    FROM STAGING.STG_ORDER_ITEMS
    WHERE is_valid_financial_record IS DISTINCT FROM TRUE

    UNION ALL

    -- Test 5: Total item value is correct
    SELECT
        'incorrect_item_totals',
        COUNT(*)
    FROM STAGING.STG_ORDER_ITEMS
    WHERE total_item_value IS DISTINCT FROM
          (price + freight_value)

    UNION ALL

    -- Test 6: Every item references an existing order
    SELECT
        'orphan_order_items',
        COUNT(*)
    FROM STAGING.STG_ORDER_ITEMS i
    LEFT JOIN STAGING.STG_ORDERS o
        ON i.order_id = o.order_id
    WHERE o.order_id IS NULL

)

SELECT *
FROM test_results
WHERE failure_count > 0;