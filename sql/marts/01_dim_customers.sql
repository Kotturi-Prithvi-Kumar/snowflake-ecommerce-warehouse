-- Customer dimension
-- Grain: one row per customer_id
-- Source: STAGING.STG_CUSTOMERS

CREATE TABLE IF NOT EXISTS ECOMMERCE_DB.MARTS.DIM_CUSTOMERS AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM ECOMMERCE_DB.STAGING.STG_CUSTOMERS;