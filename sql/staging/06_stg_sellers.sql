CREATE OR REPLACE VIEW STAGING.STG_SELLERS AS

SELECT
    -- Seller business key
    seller_id,

    -- Standardize city names
    INITCAP(TRIM(seller_city))
        AS seller_city,

    -- Standardize state codes
    UPPER(TRIM(seller_state))
        AS seller_state,

    -- Preserve five-digit ZIP prefixes
    LPAD(
        TRIM(seller_zip_code_prefix::VARCHAR),
        5,
        '0'
    ) AS seller_zip_code_prefix

FROM RAW.RAW_SELLERS;