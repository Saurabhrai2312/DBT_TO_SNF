{{ config(
    materialized='incremental',
    unique_key=['customer_id', 'sale_date', 'product'],
    incremental_strategy='merge'
) }}

select
    customer_id,
    customer_name,
    region,
    product,
    sale_amount,
    sale_date,
    status
from {{ source('raw', 'CUSTOMER_SALES') }}
{% if is_incremental() %}
where sale_date >= (
    select coalesce(max(sale_date), '1900-01-01'::date)
    from {{ this }}
)
{% endif %}
