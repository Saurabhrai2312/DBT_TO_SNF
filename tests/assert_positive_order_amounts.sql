select *
from {{ ref('stg_sample_orders') }}
where order_amount < 0
