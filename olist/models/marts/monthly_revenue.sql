SELECT
    date_trunc('month', purchased_at::TIMESTAMP) AS month,
    SUM(item_revenue) AS total_revenue,
    count(DISTINCT s.order_id) AS order_count
FROM {{ ref('stg_order_items')}} s 
INNER JOIN {{ ref('stg_orders')}} o
USING(order_id)
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1