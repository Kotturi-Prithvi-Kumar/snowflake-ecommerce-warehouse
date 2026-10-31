# E-commerce Analytics Warehouse — Dimensional Model

## 1. Overview

The analytics layer follows a star schema design implemented in Snowflake.

The warehouse uses three logical layers:

- **RAW:** Nine physical tables containing ingested source data.
- **STAGING:** Nine SQL views for data cleaning and standardization.
- **MARTS:** Four dimension tables and one fact table for business analytics.

## 2. Dimension Tables

| Table | Grain | Records |
|---|---|---:|
| DIM_CUSTOMERS | One row per customer_id | 99,441 |
| DIM_PRODUCTS | One row per product_id | 32,951 |
| DIM_SELLERS | One row per seller_id | 3,095 |
| DIM_DATE | One row per calendar date | 1,096 |

Customer records preserve `customer_unique_id` for distinct-customer and repeat-purchase analysis.

Product categories use English translations where available. Original Portuguese category names are retained when translations are unavailable, and genuinely missing categories are labeled `unknown`.

## 3. Fact Table

**Table:** FACT_ORDER_ITEMS

**Grain:** One row per `(order_id, order_item_id)`.

**Records:** 112,650

**Financial measures:**

- Product revenue: 13,591,643.70
- Freight value: 2,251,909.54
- Total item value

**Dimension relationships:**

| Fact column | Dimension | Dimension key |
|---|---|---|
| customer_id | DIM_CUSTOMERS | customer_id |
| product_id | DIM_PRODUCTS | product_id |
| seller_id | DIM_SELLERS | seller_id |
| purchase_date_key | DIM_DATE | date_key |

Relationships are validated through SQL data quality tests.

## 4. Data Quality

Nine reusable SQL tests passed:

1. Fact row-count validation
2. Fact grain uniqueness
3. Product revenue reconciliation
4. Freight reconciliation
5. Customer dimension uniqueness
6. Product dimension uniqueness
7. Seller dimension uniqueness
8. Date dimension uniqueness
9. Fact-to-dimension referential integrity

All tests passed against the current dataset snapshot.

## 5. Known Data Quality Considerations

- 610 products have unknown categories.
- 13 products use untranslated Portuguese category names as fallback values.
- The category column named `product_category_english` can therefore contain Portuguese fallback values.
- The source dataset contains historical orders from September 2016 through October 2018.
- The date dimension covers the full calendar years 2016–2018.
- Fact financial totals represent item prices and freight, not necessarily realized revenue or total collected payments.
- The current MARTS tables are populated using CREATE TABLE AS SELECT and are not yet automatically refreshed.

## 6. Supported Analytics

The dimensional model supports product revenue trends, seller performance, customer geographic analysis, category performance, and order-item sales reporting.

Payment-method analytics and order-level delivery metrics may require additional fact tables to preserve their distinct grains.