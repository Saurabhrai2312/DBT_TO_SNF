{{ config(
    materialized='incremental',
    unique_key='product_id',
    incremental_strategy='merge'
) }}

select
    product_id,
    product_name,
    product_category,
    brand,
    unit_price,
    cost_price,
    supplier,
    stock_quantity,
    rating,
    launch_date
from {{ source('raw', 'PRODUCT_CATALOG') }}
{% if is_incremental() %}
where launch_date >= (
    select coalesce(max(launch_date), '1900-01-01'::date)
    from {{ this }}
)
{% endif %}
