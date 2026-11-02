-- Monthly delivered product sales growth
-- Includes zero-sales months in the calendar

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC(
            'MONTH',
            ORDER_PURCHASE_TIMESTAMP
        )::DATE AS SALES_MONTH,
        SUM(PRODUCT_REVENUE) AS PRODUCT_SALES
    FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS
    WHERE ORDER_STATUS = 'delivered'
      AND IS_VALID_FINANCIAL_RECORD = TRUE
    GROUP BY 1
),

calendar_months AS (
    SELECT DISTINCT
        DATE_TRUNC(
            'MONTH',
            FULL_DATE
        )::DATE AS SALES_MONTH
    FROM ECOMMERCE_DB.MARTS.DIM_DATE
    WHERE FULL_DATE BETWEEN
        (SELECT MIN(SALES_MONTH) FROM monthly_sales)
        AND
        (SELECT MAX(SALES_MONTH) FROM monthly_sales)
),

monthly_complete AS (
    SELECT
        c.SALES_MONTH,
        COALESCE(m.PRODUCT_SALES, 0)
            AS PRODUCT_SALES
    FROM calendar_months c
    LEFT JOIN monthly_sales m
        ON c.SALES_MONTH = m.SALES_MONTH
),

growth AS (
    SELECT
        SALES_MONTH,
        PRODUCT_SALES,
        LAG(PRODUCT_SALES) OVER (
            ORDER BY SALES_MONTH
        ) AS PREVIOUS_MONTH_SALES
    FROM monthly_complete
)

SELECT
    SALES_MONTH,
    ROUND(PRODUCT_SALES, 2) AS PRODUCT_SALES,
    ROUND(PREVIOUS_MONTH_SALES, 2)
        AS PREVIOUS_MONTH_SALES,
    ROUND(
        100.0 * (PRODUCT_SALES - PREVIOUS_MONTH_SALES)
        / NULLIF(PREVIOUS_MONTH_SALES, 0),
        2
    ) AS MOM_GROWTH_PCT
FROM growth
ORDER BY SALES_MONTH;