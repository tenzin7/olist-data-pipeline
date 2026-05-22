SELECT
    COALESCE(pc.product_category_name_english, 'uncategorized') AS category_english,
    SUM(oi.item_revenue) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS order_count 
FROM {{ ref('stg_order_items') }} oi
LEFT JOIN {{ ref('stg_products') }} p
    ON oi.product_id = p.product_id
LEFT JOIN {{ ref('stg_category_translation') }} pc
    ON p.product_category_name = pc.product_category_name
GROUP BY pc.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10
