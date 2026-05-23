select 
    c.customer_unique_id, 
    o.order_id, 
    o.purchased_at,
    ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.purchased_at ASC) AS order_sequence, 
    FIRST_VALUE(DATE_TRUNC('month', o.purchased_at)) OVER (PARTITION BY c.customer_unique_id ORDER BY o.purchased_at) AS cohort_month
from {{ ref('stg_orders') }} o
inner join {{ ref('stg_customers') }} c
    using(customer_id)