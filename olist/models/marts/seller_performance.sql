SELECT
    oi.seller_id, 
    s.seller_city,
    s.seller_state,
    SUM(oi.item_revenue) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM {{ ref('stg_sellers') }} s
INNER JOIN {{ ref('stg_order_items') }} oi
    USING(seller_id)
INNER JOIN {{ ref('stg_orders') }} o 
    USING(order_id)
WHERE o.order_status = 'delivered'
GROUP BY 1,2,3
ORDER BY total_revenue DESC
LIMIT 10