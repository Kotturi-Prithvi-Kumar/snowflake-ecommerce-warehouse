CREATE OR REPLACE VIEW STAGING.STG_CATEGORY_TRANSLATION AS

SELECT
    LOWER(TRIM(product_category_name))
        AS product_category_name,

    LOWER(TRIM(product_category_name_english))
        AS product_category_name_english

FROM RAW.RAW_CATEGORY_TRANSLATION;
