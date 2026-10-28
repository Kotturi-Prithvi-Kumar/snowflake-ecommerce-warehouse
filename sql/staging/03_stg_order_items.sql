CREATE OR REPLACE VIEW STAGING.STG_ORDER_ITEMS AS

SELECT
    -- Composite business key
    order_id,
    order_item_id,

    -- Dimension references
    product_id,
    seller_id,

    -- Shipping information
    shipping_limit_date,

    -- Financial measures
    price,
    freight_value,

    -- Item value including freight
    price + freight_value
        AS total_item_value,

    -- Data quality flags
    CASE
        WHEN price >= 0
         AND freight_value >= 0
        THEN TRUE
        ELSE FALSE
    END AS is_valid_financial_record

FROM RAW.RAW_ORDER_ITEMS;