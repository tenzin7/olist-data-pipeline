SELECT COUNT(*) AS total_customers,
    COUNT(CASE WHEN orders_placed > 1 THEN 1 END) AS repeat_customers,
    ROUND(
        COUNT(CASE WHEN orders_placed > 1 THEN 1 END) * 100.0 / COUNT(*),2
    ) AS repeat_pct
FROM (
        SELECT c.customer_unique_id,
                COUNT(o.order_id) AS orders_placed    
        FROM {{ ref('stg_customers') }} c
        INNER JOIN {{ ref('stg_orders') }} o
        USING(customer_id)
GROUP BY 1) AS customer_orders