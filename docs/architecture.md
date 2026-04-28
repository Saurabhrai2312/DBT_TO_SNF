# Architecture Notes

## Layers

`staging`

- maps raw Snowflake tables into standardized model names
- preserves source grain
- applies light normalization and incremental watermarks

`intermediate`

- introduces reusable business logic
- aggregates product category benchmarks
- enriches orders with customer and review context
- rolls enriched orders into customer behavior metrics

`marts`

- publishes analytics-ready models for BI, notebooks, and dashboards
- keeps one clean grain per published table

## Grain

- `stg_customer_details`: one row per customer name
- `stg_order_reviews`: one row per review id
- `stg_product_catalog`: one row per product id
- `stg_sample_orders`: one row per order id
- `int_orders_enriched`: one row per order id
- `int_customer_order_metrics`: one row per customer name with observed order activity
- `mart_order_analytics`: one row per order id
- `mart_customer_analytics`: one row per customer name

## Modeling Decisions

- Reviews are rolled up before joining to orders because the source contains multiple reviews for some orders.
- Product benchmarks are modeled at the category level because `SAMPLE_ORDERS` only provides category, not product id.
- Incremental filters use ids and business dates because the raw sample sources do not include reliable update timestamps.
