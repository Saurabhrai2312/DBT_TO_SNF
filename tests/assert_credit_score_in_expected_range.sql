select *
from {{ ref('stg_customer_details') }}
where credit_score < 300
   or credit_score > 850
