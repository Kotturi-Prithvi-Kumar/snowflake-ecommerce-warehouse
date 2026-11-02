-- Repeat purchase analysis
-- Grain: one row per unique customer
-- Population: customers with delivered orders

WITH customer_orders AS (
    SELECT
        c.CUSTOMER_UNIQUE_ID,

        COUNT(DISTINCT f.ORDER_ID)
            AS TOTAL_ORDERS,

        SUM(f.PRODUCT_REVENUE)
            AS TOTAL_SPENDING

    FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS f

    INNER JOIN ECOMMERCE_DB.MARTS.DIM_CUSTOMERS c
        ON f.CUSTOMER_ID = c.CUSTOMER_ID

    WHERE f.ORDER_STATUS = 'delivered'
      AND f.IS_VALID_FINANCIAL_RECORD = TRUE

    GROUP BY c.CUSTOMER_UNIQUE_ID
)

SELECT
    COUNT(*) AS TOTAL_CUSTOMERS,

    COUNT_IF(TOTAL_ORDERS = 1)
        AS ONE_TIME_CUSTOMERS,

    COUNT_IF(TOTAL_ORDERS > 1)
        AS REPEAT_CUSTOMERS,

    ROUND(
        100.0 * COUNT_IF(TOTAL_ORDERS > 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS REPEAT_PURCHASE_RATE_PCT,

    ROUND(AVG(TOTAL_ORDERS), 2)
        AS AVG_ORDERS_PER_CUSTOMER,

    MAX(TOTAL_ORDERS)
        AS MAX_ORDERS_PER_CUSTOMER

FROM customer_orders;