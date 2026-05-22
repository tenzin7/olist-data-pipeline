SELECT COUNT(*) AS total_customers,
    COUNT(*) FILTER(WHERE orders_placed > 1) AS repeat_customers,
    ROUND(
        COUNT(*) FILTER(WHERE orders_placed > 1)*100.0 / COUNT(*),2
    ) AS repeat_pct
FROM (
        SELECT c.customer_unique_id,
                COUNT(o.order_id) AS orders_placed    
        FROM customers c
        INNER JOIN orders o
        USING(customer_id)
GROUP BY 1) AS customer_orders;