-- Day 5: Analytics Data Quality Tests
-- Validates delivered sales, dimensional joins,
-- and customer order reconciliation.

WITH delivered_facts AS (
    SELECT *
    FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS
    WHERE ORDER_STATUS = 'delivered'
      AND IS_VALID_FINANCIAL_RECORD = TRUE
),

product_join AS (
    SELECT
        COUNT(*) AS JOINED_ROWS,
        SUM(f.PRODUCT_REVENUE) AS JOINED_SALES
    FROM delivered_facts f
    INNER JOIN ECOMMERCE_DB.MARTS.DIM_PRODUCTS p
        ON f.PRODUCT_ID = p.PRODUCT_ID
),

customer_join AS (
    SELECT
        COUNT(*) AS JOINED_ROWS,
        SUM(f.PRODUCT_REVENUE) AS JOINED_SALES
    FROM delivered_facts f
    INNER JOIN ECOMMERCE_DB.MARTS.DIM_CUSTOMERS c
        ON f.CUSTOMER_ID = c.CUSTOMER_ID
),

customer_orders AS (
    SELECT
        c.CUSTOMER_UNIQUE_ID,
        COUNT(DISTINCT f.ORDER_ID) AS TOTAL_ORDERS
    FROM delivered_facts f
    INNER JOIN ECOMMERCE_DB.MARTS.DIM_CUSTOMERS c
        ON f.CUSTOMER_ID = c.CUSTOMER_ID
    GROUP BY c.CUSTOMER_UNIQUE_ID
),

checks AS (
    SELECT
        'product_join_row_count' AS TEST_NAME,
        IFF(
            (SELECT JOINED_ROWS FROM product_join)
            = (SELECT COUNT(*) FROM delivered_facts),
            'PASS', 'FAIL'
        ) AS RESULT

    UNION ALL

    SELECT
        'product_join_sales',
        IFF(
            (SELECT JOINED_SALES FROM product_join)
            = (SELECT SUM(PRODUCT_REVENUE) FROM delivered_facts),
            'PASS', 'FAIL'
        )

    UNION ALL

    SELECT
        'customer_join_row_count',
        IFF(
            (SELECT JOINED_ROWS FROM customer_join)
            = (SELECT COUNT(*) FROM delivered_facts),
            'PASS', 'FAIL'
        )

    UNION ALL

    SELECT
        'customer_join_sales',
        IFF(
            (SELECT JOINED_SALES FROM customer_join)
            = (SELECT SUM(PRODUCT_REVENUE) FROM delivered_facts),
            'PASS', 'FAIL'
        )

    UNION ALL

    SELECT
        'customer_order_reconciliation',
        IFF(
            (SELECT SUM(TOTAL_ORDERS) FROM customer_orders)
            = (SELECT COUNT(DISTINCT ORDER_ID) FROM delivered_facts),
            'PASS', 'FAIL'
        )
)

SELECT
    TEST_NAME,
    RESULT
FROM checks
ORDER BY TEST_NAME;