-- Day 4: MARTS data quality tests
-- Expected result: all tests return PASS

WITH checks AS (
    SELECT
        'fact_row_count' AS test_name,
        IFF(COUNT(*) = 112650, 'PASS', 'FAIL') AS result
    FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS

    UNION ALL

    SELECT
        'fact_grain_unique',
        IFF(
            COUNT(*) = COUNT(DISTINCT order_id || '|' || order_item_id),
            'PASS', 'FAIL'
        )
    FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS

    UNION ALL

    SELECT
        'product_revenue_reconciliation',
        IFF(
            (SELECT SUM(product_revenue)
             FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS)
            =
            (SELECT SUM(price)
             FROM ECOMMERCE_DB.STAGING.STG_ORDER_ITEMS),
            'PASS', 'FAIL'
        )

    UNION ALL

    SELECT
        'freight_reconciliation',
        IFF(
            (SELECT SUM(freight_value)
             FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS)
            =
            (SELECT SUM(freight_value)
             FROM ECOMMERCE_DB.STAGING.STG_ORDER_ITEMS),
            'PASS', 'FAIL'
        )

        UNION ALL

    SELECT
        'customer_dimension_unique',
        IFF(
            COUNT(*) = COUNT(DISTINCT customer_id)
            AND COUNT_IF(customer_id IS NULL) = 0,
            'PASS', 'FAIL'
        )
    FROM ECOMMERCE_DB.MARTS.DIM_CUSTOMERS

    UNION ALL

    SELECT
        'product_dimension_unique',
        IFF(
            COUNT(*) = COUNT(DISTINCT product_id)
            AND COUNT_IF(product_id IS NULL) = 0,
            'PASS', 'FAIL'
        )
    FROM ECOMMERCE_DB.MARTS.DIM_PRODUCTS

    UNION ALL

    SELECT
        'seller_dimension_unique',
        IFF(
            COUNT(*) = COUNT(DISTINCT seller_id)
            AND COUNT_IF(seller_id IS NULL) = 0,
            'PASS', 'FAIL'
        )
    FROM ECOMMERCE_DB.MARTS.DIM_SELLERS

    UNION ALL

    SELECT
        'date_dimension_unique',
        IFF(
            COUNT(*) = COUNT(DISTINCT date_key)
            AND COUNT_IF(date_key IS NULL) = 0,
            'PASS', 'FAIL'
        )
    FROM ECOMMERCE_DB.MARTS.DIM_DATE


        UNION ALL

    SELECT
        'fact_dimension_references',
        IFF(
            COUNT(*) = 112650
            AND COUNT_IF(c.customer_id IS NULL) = 0
            AND COUNT_IF(p.product_id IS NULL) = 0
            AND COUNT_IF(s.seller_id IS NULL) = 0
            AND COUNT_IF(d.date_key IS NULL) = 0,
            'PASS',
            'FAIL'
        )
    FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS f

    LEFT JOIN ECOMMERCE_DB.MARTS.DIM_CUSTOMERS c
        ON f.customer_id = c.customer_id

    LEFT JOIN ECOMMERCE_DB.MARTS.DIM_PRODUCTS p
        ON f.product_id = p.product_id

    LEFT JOIN ECOMMERCE_DB.MARTS.DIM_SELLERS s
        ON f.seller_id = s.seller_id

    LEFT JOIN ECOMMERCE_DB.MARTS.DIM_DATE d
        ON f.purchase_date_key = d.date_key
)
SELECT *
FROM checks
ORDER BY test_name;