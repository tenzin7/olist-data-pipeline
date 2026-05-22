SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp AS purchased_at,
    order_delivered_customer_date AS delivered_at,
    order_estimated_delivery_date AS estimated_delivery_at
FROM {{ source('raw', 'orders') }}
WHERE order_purchase_timestamp IS NOT NULL