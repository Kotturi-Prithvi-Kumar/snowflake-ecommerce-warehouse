-- Category performance analysis
-- Grain: one row per product category
-- Metric: delivered product sales excluding freight

SELECT
    COALESCE(
        p.PRODUCT_CATEGORY_ENGLISH,
        'unknown'
    ) AS PRODUCT_CATEGORY,

    COUNT(DISTINCT f.ORDER_ID) AS TOTAL_ORDERS,

    COUNT(DISTINCT f.PRODUCT_ID) AS UNIQUE_PRODUCTS,

    COUNT(*) AS UNITS_SOLD,

    ROUND(SUM(f.PRODUCT_REVENUE), 2)
        AS TOTAL_PRODUCT_SALES,

    ROUND(
        SUM(f.PRODUCT_REVENUE)
        / NULLIF(COUNT(*), 0),
        2
    ) AS AVG_ITEM_PRICE,

    ROUND(
        100.0 * SUM(f.PRODUCT_REVENUE)
        / NULLIF(
            SUM(SUM(f.PRODUCT_REVENUE)) OVER (),
            0
        ),
        2
    ) AS SALES_SHARE_PCT

FROM ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS f

INNER JOIN ECOMMERCE_DB.MARTS.DIM_PRODUCTS p
    ON f.PRODUCT_ID = p.PRODUCT_ID

WHERE f.ORDER_STATUS = 'delivered'
  AND f.IS_VALID_FINANCIAL_RECORD = TRUE

GROUP BY 1

ORDER BY TOTAL_PRODUCT_SALES DESC;