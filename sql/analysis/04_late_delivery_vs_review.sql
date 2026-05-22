SELECT 
    CASE 
        WHEN o.order_delivered_customer_date < o.order_estimated_delivery_date
        THEN 'on_time' 
        ELSE 'late'
    END AS delivery_status,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    COUNT(*) AS order_count
FROM orders o
INNER JOIN order_reviews r
    ON o.order_id = r.order_id
WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
GROUP BY 1
;
