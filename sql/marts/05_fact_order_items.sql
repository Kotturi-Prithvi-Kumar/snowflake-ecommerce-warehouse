-- Fact table: E-commerce order items
-- Grain: one row per (order_id, order_item_id)
-- Sources: STG_ORDER_ITEMS, STG_ORDERS

CREATE TABLE IF NOT EXISTS ECOMMERCE_DB.MARTS.FACT_ORDER_ITEMS AS
SELECT
    i.order_id,
    i.order_item_id,

    -- Dimension keys
    o.customer_id,
    i.product_id,
    i.seller_id,
    TO_NUMBER(
        TO_CHAR(o.order_purchase_timestamp, 'YYYYMMDD')
    ) AS purchase_date_key,

    -- Order attributes
    o.order_status,
    o.order_purchase_timestamp,
    i.shipping_limit_date,

    -- Financial measures
    i.price AS product_revenue,
    i.freight_value,
    i.total_item_value,

    -- Data quality
    i.is_valid_financial_record

FROM ECOMMERCE_DB.STAGING.STG_ORDER_ITEMS i
LEFT JOIN ECOMMERCE_DB.STAGING.STG_ORDERS o
    ON i.order_id = o.order_id;