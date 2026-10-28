CREATE OR REPLACE VIEW STAGING.STG_PRODUCTS AS

SELECT
    -- Product identifier
    product_id,

    -- Preserve original category
    product_category_name
        AS original_category_name,

    -- Standardized category
    COALESCE(
        NULLIF(LOWER(TRIM(product_category_name)), ''),
        'unknown'
    ) AS product_category_name,

    -- Correct source column spelling
    product_name_lenght
        AS product_name_length,

    product_description_lenght
        AS product_description_length,

    product_photos_qty,

    -- Clean product measurements
    CASE
        WHEN product_weight_g > 0
        THEN product_weight_g
        ELSE NULL
    END AS product_weight_g,

    CASE
        WHEN product_length_cm > 0
        THEN product_length_cm
        ELSE NULL
    END AS product_length_cm,

    CASE
        WHEN product_height_cm > 0
        THEN product_height_cm
        ELSE NULL
    END AS product_height_cm,

    CASE
        WHEN product_width_cm > 0
        THEN product_width_cm
        ELSE NULL
    END AS product_width_cm,

    -- Quality flags
    IFF(
        product_category_name IS NOT NULL
        AND TRIM(product_category_name) <> '',
        TRUE,
        FALSE
    ) AS has_valid_category,

    IFF(
        product_weight_g > 0
        AND product_length_cm > 0
        AND product_height_cm > 0
        AND product_width_cm > 0,
        TRUE,
        FALSE
    ) AS has_valid_dimensions

FROM RAW.RAW_PRODUCTS;