-- Seller dimension
-- Grain: one row per seller_id
-- Source: STAGING.STG_SELLERS

CREATE TABLE IF NOT EXISTS ECOMMERCE_DB.MARTS.DIM_SELLERS AS
SELECT
    seller_id,
    seller_city,
    seller_state,
    seller_zip_code_prefix
FROM ECOMMERCE_DB.STAGING.STG_SELLERS;