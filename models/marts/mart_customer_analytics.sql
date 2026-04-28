{{ config(
    materialized='incremental',
    unique_key='customer_name',
    incremental_strategy='merge'
) }}

select
    c.customer_name,
    c.email,
    c.age,
    c.gender,
    c.city,
    c.state,
    c.membership_tier,
    c.signup_date,
    c.lifetime_orders,
    c.credit_score,
    m.total_orders,
    m.total_revenue,
    m.avg_order_value,
    m.first_order_date,
    m.latest_order_date,
    datediff('day', m.latest_order_date, current_date) as days_since_last_order,
    m.completed_orders,
    m.cancelled_orders,
    m.fulfillment_rate,
    m.completion_rate,
    m.review_count,
    m.reviewed_order_count,
    m.avg_review_score,
    m.avg_helpful_votes,
    m.avg_order_amount_vs_category_avg,
    m.avg_customer_tenure_days_at_order,
    m.primary_category,
    m.primary_region,
    m.customer_segment
from {{ ref('stg_customer_details') }} c
left join {{ ref('int_customer_order_metrics') }} m
    on c.customer_name = m.customer_name
