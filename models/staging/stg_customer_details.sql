{{ config(
    materialized='incremental',
    unique_key='customer_name',
    incremental_strategy='merge'
) }}

select
    customer_name,
    email,
    age,
    gender,
    city,
    state,
    membership_tier,
    signup_date,
    lifetime_orders,
    credit_score
from {{ source('raw', 'CUSTOMER_DETAILS') }}
{% if is_incremental() %}
where signup_date >= (
    select coalesce(max(signup_date), '1900-01-01'::date)
    from {{ this }}
)
{% endif %}
