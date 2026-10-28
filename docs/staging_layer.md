# Staging Layer — Data Transformation and Quality

## Overview

The Snowflake staging layer transforms the Brazilian Olist e-commerce dataset into standardized, analytics-ready views.

The architecture follows an ELT approach:

**Raw CSV Data → Snowflake RAW Schema → STAGING Views → Analytics Marts**

## Staging Models

| View | Purpose |
|---|---|
| STG_ORDERS | Standardizes order lifecycle information and delivery metrics |
| STG_CUSTOMERS | Cleans customer geographic attributes |
| STG_ORDER_ITEMS | Validates item-level prices, freight, and relationships |
| STG_ORDER_PAYMENTS | Standardizes payment information and flags anomalies |
| STG_PRODUCTS | Cleans product categories, attributes, and measurements |
| STG_SELLERS | Standardizes seller geographic information |
| STG_ORDER_REVIEWS | Preserves review relationships and adds satisfaction indicators |
| STG_GEOLOCATION | Creates a unique geographic lookup by ZIP prefix |
| STG_CATEGORY_TRANSLATION | Standardizes Portuguese-to-English category mappings |

## Data Quality

A total of **54 SQL validation checks** were executed successfully across nine staging models.

The tests cover:

- Row count reconciliation
- Primary and composite key uniqueness
- Required field validation
- Financial value checks
- Referential integrity
- Geographic formatting and coordinate validity
- Derived field and flag consistency

## Important Findings and Decisions

### Order timestamps

Some order lifecycle timestamps are inconsistent. Original timestamps are preserved, and validation flags identify anomalous sequences.

### Product metadata

610 products have missing category metadata. These records are preserved using an `unknown` category.

Another 13 products belong to categories missing from the translation lookup. The product dimension will use a fallback instead of dropping these products.

### Review identifiers

Individual review IDs are not unique. The combination `(review_id, order_id)` uniquely identifies all 99,224 review records.

### Geolocation

The raw dataset contains 1,000,163 geographic records across 19,015 ZIP prefixes.

The staging lookup selects the most frequent state and city and uses representative median coordinates. Eight ZIP prefixes with conflicting state mappings are flagged.

### Missing review comments

Missing written comments are treated as optional information, not invalid reviews.

## Design Principles

- Preserve source records whenever possible.
- Avoid silent data loss.
- Make transformations deterministic and reproducible.
- Document data quality exceptions.
- Prevent duplicate joins from inflating analytical metrics.
- Validate each model before committing it to Git.

## Next Phase

Build dimensional models in the MARTS schema, including customer, product, seller, order, and sales-related analytical structures.