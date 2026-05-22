SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    price,
    freight_value,
    price + freight_value AS item_revenue
FROM {{ source('raw', 'order_items') }}