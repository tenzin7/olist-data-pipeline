SELECT
    order_id :: VARCHAR(255) AS order_id,
    customer_id :: VARCHAR(255) AS customer_id,
    order_status :: VARCHAR(100) AS order_status,
    order_purchase_timestamp::TIMESTAMP AS purchased_at,
    order_delivered_customer_date :: TIMESTAMP AS delivered_at,
    order_estimated_delivery_date:: TIMESTAMP AS estimated_delivery_at
FROM {{ source('raw', 'orders') }}
WHERE order_purchase_timestamp IS NOT NULL