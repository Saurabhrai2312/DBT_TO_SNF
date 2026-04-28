{{ config(
    materialized='incremental',
    unique_key='order_id',
    incremental_strategy='merge'
) }}

select
    order_id,
    customer_name,
    email,
    membership_tier,
    state,
    product_category,
    order_amount,
    order_date,
    region,
    order_status,
    review_score,
    review_count,
    review_date,
    helpful_votes,
    verified_purchase,
    category_product_count,
    category_avg_unit_price,
    category_avg_cost_price,
    category_avg_margin_amount,
    category_avg_margin_pct,
    category_avg_rating,
    category_total_stock_quantity,
    has_review,
    is_completed_order,
    is_cancelled_order,
    is_successful_fulfillment,
    order_amount_vs_category_avg,
    customer_tenure_days_at_order
from {{ ref('int_orders_enriched') }}
