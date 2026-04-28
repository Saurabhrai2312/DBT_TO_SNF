{{ config(
    materialized='incremental',
    unique_key='review_id',
    incremental_strategy='merge'
) }}

select
    review_id,
    order_id,
    customer_name,
    review_score,
    review_text,
    review_date,
    helpful_votes,
    verified_purchase
from {{ source('raw', 'ORDER_REVIEWS') }}
{% if is_incremental() %}
where review_id > (
    select coalesce(max(review_id), 0)
    from {{ this }}
)
{% endif %}
