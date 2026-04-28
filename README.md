# dbt_to_snf

A production-style `dbt` project for Snowflake that transforms raw commerce-style source tables into analytics-ready marts.

This repository is designed to showcase a complete `dbt` workflow:

- source-aligned staging models
- reusable intermediate business logic
- analytics-ready marts for BI and reporting
- incremental materializations
- documentation and data quality tests
- GitHub CI for parse-time validation

## Project Overview

The project assumes raw data already lands in Snowflake. `dbt` handles the transformation layer from raw source tables to curated analytics models.

Current raw sources in `SALES_DB.PUBLIC`:

- `CUSTOMER_DETAILS`
- `CUSTOMER_SALES`
- `ORDER_REVIEWS`
- `PRODUCT_CATALOG`
- `SAMPLE_ORDERS`

Core analytics outputs:

- `mart_customer_analytics`: customer profile, spend, fulfillment, review, and segmentation metrics
- `mart_order_analytics`: order-level analytics with customer, review, and category benchmark context

## Architecture

```text
raw Snowflake tables
    -> staging models
    -> intermediate business logic
    -> marts for analytics consumption
```

Model layers:

- `models/staging`: source cleanup and standardized naming
- `models/intermediate`: reusable metrics and enrichment logic
- `models/marts`: final reporting tables
- `tests`: singular quality checks for business rules
- `docs`: project notes and architecture details

## Business Logic

The project currently models a simple commerce analytics domain:

- customer profiles from `CUSTOMER_DETAILS`
- order behavior from `SAMPLE_ORDERS`
- order sentiment from `ORDER_REVIEWS`
- product benchmarks from `PRODUCT_CATALOG`

Transformations include:

- category-level pricing, margin, rating, and stock benchmarks
- order enrichment with customer attributes and review summaries
- customer-level metrics such as total revenue, average order value, completion rate, review activity, and segment assignment

Customer segments are derived with simple, explainable rules:

- `High Value`
- `Growth`
- `At Risk`
- `Core`

## Incremental Strategy

All current staging, intermediate, and mart models are configured as incremental models using Snowflake `merge` semantics.

This keeps the project fast for repeat runs while preserving deterministic keys:

- orders keyed by `order_id`
- reviews keyed by `review_id`
- products keyed by `product_id`
- customers keyed by `customer_name`

Note: because the raw sample tables do not include a true `updated_at` column, the incremental filters use business dates and numeric identifiers as watermarks. For mutable upstream datasets, a periodic `--full-refresh` is still recommended.

## Local Setup

1. Create and activate a Python virtual environment.
2. Install `dbt-snowflake`.
3. Copy `profiles.yml.example` to your local `~/.dbt/profiles.yml` or point `DBT_PROFILES_DIR` at a custom profiles directory.
4. Fill in your Snowflake credentials using environment variables.

Example:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install dbt-snowflake
$env:SNOWFLAKE_ACCOUNT = "your_account"
$env:SNOWFLAKE_USER = "your_user"
$env:SNOWFLAKE_PASSWORD = "your_password"
$env:SNOWFLAKE_ROLE = "your_role"
$env:SNOWFLAKE_DATABASE = "SALES_DB"
$env:SNOWFLAKE_WAREHOUSE = "COMPUTE_WH"
$env:SNOWFLAKE_SCHEMA = "PUBLIC"
```

## Useful Commands

```powershell
dbt debug
dbt parse
dbt build --select staging
dbt build --select intermediate marts
dbt build --full-refresh
dbt docs generate
```

If you prefer the repository helper script:

```powershell
.\run_dbt.ps1 build --select marts
```

## Data Quality

The project includes:

- uniqueness and not-null tests on key columns
- accepted-value tests for categorical fields
- singular tests for numeric sanity checks and business rules

## GitHub Readiness

This repo is set up to be safe for publishing:

- `profiles.yml` is ignored by git
- the example profile uses environment variables instead of hardcoded credentials
- GitHub Actions validates the project structure with `dbt parse`

Before publishing, make sure any local Snowflake credentials have been rotated if they were ever stored in a working file.

## Next Enhancements

- add snapshots for slowly changing customer or product attributes
- add source freshness checks when load timestamps are available
- add exposures or semantic-layer style reporting metadata for BI consumers
