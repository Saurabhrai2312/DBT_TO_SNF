{{ config(
    materialized='incremental',
    unique_key='customer_name',
    incremental_strategy='merge'
) }}

with customer_category_rank as (
    select
        customer_name,
        product_category,
        count(*) as category_order_count,
        row_number() over (
            partition by customer_name
            order by count(*) desc, product_category
        ) as rn
    from {{ ref('int_orders_enriched') }}
    group by 1, 2
),
customer_region_rank as (
    select
        customer_name,
        region,
        count(*) as region_order_count,
        row_number() over (
            partition by customer_name
            order by count(*) desc, region
        ) as rn
    from {{ ref('int_orders_enriched') }}
    group by 1, 2
),
customer_rollup as (
    select
        customer_name,
        count(*) as total_orders,
        round(sum(order_amount), 2) as total_revenue,
        round(avg(order_amount), 2) as avg_order_value,
        min(order_date) as first_order_date,
        max(order_date) as latest_order_date,
        sum(is_completed_order) as completed_orders,
        sum(is_cancelled_order) as cancelled_orders,
        round(avg(is_successful_fulfillment), 4) as fulfillment_rate,
        round(avg(is_completed_order), 4) as completion_rate,
        sum(has_review) as review_count,
        sum(case when has_review = 1 then 1 else 0 end) as reviewed_order_count,
        round(avg(review_score), 2) as avg_review_score,
        round(avg(helpful_votes), 2) as avg_helpful_votes,
        round(avg(order_amount_vs_category_avg), 2) as avg_order_amount_vs_category_avg,
        round(avg(customer_tenure_days_at_order), 0) as avg_customer_tenure_days_at_order
    from {{ ref('int_orders_enriched') }}
    group by 1
)
select
    cr.customer_name,
    cr.total_orders,
    cr.total_revenue,
    cr.avg_order_value,
    cr.first_order_date,
    cr.latest_order_date,
    cr.completed_orders,
    cr.cancelled_orders,
    cr.fulfillment_rate,
    cr.completion_rate,
    cr.review_count,
    cr.reviewed_order_count,
    cr.avg_review_score,
    cr.avg_helpful_votes,
    cr.avg_order_amount_vs_category_avg,
    cr.avg_customer_tenure_days_at_order,
    ccr.product_category as primary_category,
    crr.region as primary_region,
    case
        when cr.total_revenue >= 2500 and cr.total_orders >= 8 then 'High Value'
        when cr.total_revenue >= 1200 or cr.total_orders >= 5 then 'Growth'
        when cr.cancelled_orders >= cr.completed_orders and cr.total_orders >= 3 then 'At Risk'
        else 'Core'
    end as customer_segment
from customer_rollup cr
left join customer_category_rank ccr
    on cr.customer_name = ccr.customer_name
   and ccr.rn = 1
left join customer_region_rank crr
    on cr.customer_name = crr.customer_name
   and crr.rn = 1
