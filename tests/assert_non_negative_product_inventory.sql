select *
from {{ ref('stg_product_catalog') }}
where stock_quantity < 0
