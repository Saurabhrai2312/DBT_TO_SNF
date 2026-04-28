{{ config(
    materialized='incremental',
    unique_key='product_category',
    incremental_strategy='merge'
) }}

select
    product_category,
    count(*) as category_product_count,
    round(avg(unit_price), 2) as avg_unit_price,
    round(avg(cost_price), 2) as avg_cost_price,
    round(avg(unit_price - cost_price), 2) as avg_margin_amount,
    round(avg((unit_price - cost_price) / nullif(unit_price, 0)), 4) as avg_margin_pct,
    round(avg(rating), 2) as avg_rating,
    sum(stock_quantity) as total_stock_quantity,
    max(launch_date) as latest_launch_date
from {{ ref('stg_product_catalog') }}
group by 1
