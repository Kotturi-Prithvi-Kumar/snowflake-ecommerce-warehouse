CREATE OR REPLACE VIEW STAGING.STG_ORDER_PAYMENTS AS

SELECT
    -- Composite payment identifier
    order_id,
    payment_sequential,

    -- Standardized payment information
    LOWER(TRIM(payment_type))
        AS payment_type,

    payment_installments,
    payment_value,

    -- Data quality flags
    CASE
        WHEN payment_installments > 0
        THEN TRUE
        ELSE FALSE
    END AS is_valid_installment,

    CASE
        WHEN payment_value = 0
        THEN TRUE
        ELSE FALSE
    END AS is_zero_value_payment,

    CASE
        WHEN payment_type IS NULL
          OR LOWER(TRIM(payment_type)) = 'not_defined'
        THEN FALSE
        ELSE TRUE
    END AS is_defined_payment_type

FROM RAW.RAW_ORDER_PAYMENTS;