-- Product dimension
-- Grain: one row per product_id
-- Source: STAGING.STG_PRODUCTS
-- Category translation: STAGING.STG_CATEGORY_TRANSLATION

CREATE TABLE IF NOT EXISTS ECOMMERCE_DB.MARTS.DIM_PRODUCTS AS
SELECT
    p.product_id,
    p.original_category_name,
    p.product_category_name,

    COALESCE(
    t.product_category_name_english,
    NULLIF(p.product_category_name, 'unknown'),
    'unknown') AS product_category_english,

    p.product_name_length,
    p.product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,
    p.has_valid_category,
    p.has_valid_dimensions

FROM ECOMMERCE_DB.STAGING.STG_PRODUCTS p

LEFT JOIN ECOMMERCE_DB.STAGING.STG_CATEGORY_TRANSLATION t
    ON p.product_category_name = t.product_category_name;