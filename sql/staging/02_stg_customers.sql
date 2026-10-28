CREATE OR REPLACE VIEW STAGING.STG_CUSTOMERS AS

SELECT
    -- Customer identifiers
    customer_id,
    customer_unique_id,

    -- Geographic standardization
    INITCAP(TRIM(customer_city))
        AS customer_city,

    UPPER(TRIM(customer_state))
        AS customer_state,

    -- Preserve ZIP prefix as text
    LPAD(
        TRIM(customer_zip_code_prefix::VARCHAR),
        5,
        '0'
    ) AS customer_zip_code_prefix

FROM RAW.RAW_CUSTOMERS;