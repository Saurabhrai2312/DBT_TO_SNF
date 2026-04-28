{{ config(
    materialized='incremental',
    unique_key='order_id',
    incremental_strategy='merge'
) }}

select
    order_id,
    customer_name,
    product_category,
    order_amount,
    order_date,
    region,
    status
from {{ source('raw', 'SAMPLE_ORDERS') }}
{% if is_incremental() %}
where order_id > (
    select coalesce(max(order_id), 0)
    from {{ this }}
)
{% endif %}
