CREATE OR REPLACE VIEW STAGING.STG_ORDERS AS

SELECT
    order_id,
    customer_id,

    LOWER(TRIM(order_status))
        AS order_status,

    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    -- Data quality: carrier cannot precede purchase
    CASE
        WHEN order_delivered_carrier_date IS NULL
            THEN NULL
        WHEN order_delivered_carrier_date
             < order_purchase_timestamp
            THEN FALSE
        ELSE TRUE
    END AS is_valid_carrier_timeline,

    -- Data quality: delivery cannot precede carrier
    CASE
        WHEN order_delivered_customer_date IS NULL
          OR order_delivered_carrier_date IS NULL
            THEN NULL
        WHEN order_delivered_customer_date
             < order_delivered_carrier_date
            THEN FALSE
        ELSE TRUE
    END AS is_valid_delivery_timeline,

    -- Safe delivery duration in days
    CASE
        WHEN order_delivered_customer_date
             >= order_purchase_timestamp
        THEN DATEDIFF(
            'day',
            order_purchase_timestamp,
            order_delivered_customer_date
        )
        ELSE NULL
    END AS delivery_days

FROM RAW.RAW_ORDERS;