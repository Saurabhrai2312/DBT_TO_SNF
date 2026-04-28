{{ config(
    materialized='incremental',
    unique_key='order_id',
    incremental_strategy='merge'
) }}

with review_rollup as (
    select
        order_id,
        count(*) as review_count,
        round(avg(review_score), 2) as review_score,
        max(review_date) as latest_review_date,
        sum(helpful_votes) as total_helpful_votes,
        max(iff(verified_purchase, 1, 0)) as has_verified_purchase_review
    from {{ ref('stg_order_reviews') }}
    group by 1
)
select
    o.order_id,
    o.customer_name,
    o.product_category,
    o.order_amount,
    o.order_date,
    o.region,
    lower(o.status) as order_status,
    c.email,
    c.age,
    c.gender,
    c.city,
    c.state,
    c.membership_tier,
    c.signup_date,
    c.lifetime_orders,
    c.credit_score,
    rr.review_count,
    rr.review_score,
    rr.latest_review_date as review_date,
    rr.total_helpful_votes as helpful_votes,
    rr.has_verified_purchase_review as verified_purchase,
    pcm.category_product_count,
    pcm.avg_unit_price as category_avg_unit_price,
    pcm.avg_cost_price as category_avg_cost_price,
    pcm.avg_margin_amount as category_avg_margin_amount,
    pcm.avg_margin_pct as category_avg_margin_pct,
    pcm.avg_rating as category_avg_rating,
    pcm.total_stock_quantity as category_total_stock_quantity,
    case when rr.order_id is not null then 1 else 0 end as has_review,
    case when lower(o.status) = 'completed' then 1 else 0 end as is_completed_order,
    case when lower(o.status) = 'cancelled' then 1 else 0 end as is_cancelled_order,
    case when lower(o.status) in ('completed', 'shipped') then 1 else 0 end as is_successful_fulfillment,
    round(o.order_amount - coalesce(pcm.avg_unit_price, 0), 2) as order_amount_vs_category_avg,
    datediff('day', c.signup_date, o.order_date) as customer_tenure_days_at_order
from {{ ref('stg_sample_orders') }} o
left join {{ ref('stg_customer_details') }} c
    on o.customer_name = c.customer_name
left join review_rollup rr
    on o.order_id = rr.order_id
left join {{ ref('int_product_category_metrics') }} pcm
    on o.product_category = pcm.product_category
{% if is_incremental() %}
where o.order_id >= (
    select coalesce(max(order_id), 0)
    from {{ this }}
)
{% endif %}
