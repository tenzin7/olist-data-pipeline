SELECT 
    CASE 
        WHEN o.delivered_at < o.estimated_delivery_at
        THEN 'on_time' 
        ELSE 'late'
    END AS delivery_status,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    COUNT(*) AS order_count
FROM {{ ref('stg_orders') }} o
INNER JOIN {{ ref('stg_order_reviews') }} r
    ON o.order_id = r.order_id
WHERE order_status = 'delivered'
    AND delivered_at IS NOT NULL
GROUP BY 1

