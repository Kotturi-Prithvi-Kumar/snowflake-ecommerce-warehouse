-- Validate row counts across all RAW tables

USE WAREHOUSE ECOMMERCE_WH;
USE DATABASE ECOMMERCE_DB;
USE SCHEMA RAW;

WITH actual_counts AS (
    SELECT 'RAW_CUSTOMERS' AS table_name, COUNT(*) AS actual_rows
    FROM RAW_CUSTOMERS

    UNION ALL
    SELECT 'RAW_ORDERS', COUNT(*) FROM RAW_ORDERS

    UNION ALL
    SELECT 'RAW_ORDER_ITEMS', COUNT(*) FROM RAW_ORDER_ITEMS

    UNION ALL
    SELECT 'RAW_ORDER_PAYMENTS', COUNT(*) FROM RAW_ORDER_PAYMENTS

    UNION ALL
    SELECT 'RAW_ORDER_REVIEWS', COUNT(*) FROM RAW_ORDER_REVIEWS

    UNION ALL
    SELECT 'RAW_PRODUCTS', COUNT(*) FROM RAW_PRODUCTS

    UNION ALL
    SELECT 'RAW_SELLERS', COUNT(*) FROM RAW_SELLERS

    UNION ALL
    SELECT 'RAW_GEOLOCATION', COUNT(*) FROM RAW_GEOLOCATION

    UNION ALL
    SELECT 'RAW_CATEGORY_TRANSLATION', COUNT(*)
    FROM RAW_CATEGORY_TRANSLATION
),
expected_counts AS (
    SELECT
        column1 AS table_name,
        column2 AS expected_rows
    FROM VALUES
        ('RAW_CUSTOMERS', 99441),
        ('RAW_ORDERS', 99441),
        ('RAW_ORDER_ITEMS', 112650),
        ('RAW_ORDER_PAYMENTS', 103886),
        ('RAW_ORDER_REVIEWS', 99224),
        ('RAW_PRODUCTS', 32951),
        ('RAW_SELLERS', 3095),
        ('RAW_GEOLOCATION', 1000163),
        ('RAW_CATEGORY_TRANSLATION', 71)
)
SELECT
    a.table_name,
    e.expected_rows,
    a.actual_rows,
    IFF(a.actual_rows = e.expected_rows, 'PASS', 'FAIL') AS status
FROM actual_counts a
JOIN expected_counts e
    ON a.table_name = e.table_name
ORDER BY a.table_name;