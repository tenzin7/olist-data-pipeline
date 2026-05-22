SELECT 
    SUM(CASE 
        WHEN order_status = 'delivered' THEN 1
        ELSE 0 
    END) AS total_delivered,
    
    SUM(CASE
        WHEN order_status = 'delivered' AND
        order_delivered_customer_date > order_estimated_delivery_date
        THEN 1 ELSE 0
    END) AS late_orders,

    ROUND((
       SUM(CASE
        WHEN order_status = 'delivered' AND
        order_delivered_customer_date > order_estimated_delivery_date
        THEN 1 ELSE 0
    END)::numeric
    /
    NULLIF(
       SUM(CASE 
            WHEN order_status = 'delivered' THEN 1
            ELSE 0 
        END), 0 
        ) 
    ) * 100,2) AS late_pct

FROM orders;
        
