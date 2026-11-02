# E-commerce Analytics — Business KPI Definitions

## 1. Overview

This document defines the business metrics used in the Snowflake E-commerce Analytics Warehouse.

**Data source:** Brazilian E-commerce Public Dataset by Olist  
**Analytics layer:** `ECOMMERCE_DB.MARTS`  
**Primary fact table:** `FACT_ORDER_ITEMS`  
**Reporting currency:** Brazilian Real (BRL)

## 2. Revenue Metrics

### Gross Product Sales

Sum of `PRODUCT_REVENUE` across all order statuses, excluding freight.

**Validated value:** R$13,591,643.70

### Delivered Product Sales

Sum of `PRODUCT_REVENUE` where:

- `ORDER_STATUS = 'delivered'`
- `IS_VALID_FINANCIAL_RECORD = TRUE`

**Validated value:** R$13,221,498.11

This is the primary operational sales KPI. It does not represent accounting-recognized net revenue.

### Average Order Value (AOV)

Delivered product sales divided by the number of distinct delivered orders.

Freight charges are excluded.

## 3. Sales Trend Metrics

### Monthly Delivered Product Sales

Delivered product sales grouped by the calendar month of `ORDER_PURCHASE_TIMESTAMP`.

This measures purchase-month sales for orders eventually delivered, rather than sales by actual delivery date.

### Month-over-Month Growth

Percentage change in delivered product sales compared with the previous calendar month.

Months with zero sales are included in the calendar. Growth is undefined when the previous month's sales are zero.

## 4. Product Performance Metrics

### Product Sales

Total delivered product sales grouped by `PRODUCT_ID`.

### Units Sold

Number of qualifying order-item records. Each record represents one order-item unit in this dataset.

### Category Sales Share

Category delivered product sales divided by total delivered product sales, multiplied by 100.

**Highest-sales category:** Health & Beauty — R$1,233,131.72 (9.33%).

**Unknown category sales:** R$170,726.63.

## 5. Customer Analytics

### Unique Customers

Distinct `CUSTOMER_UNIQUE_ID` values associated with qualifying delivered orders.

**Validated value:** 93,358

### Customer Spending

Sum of delivered product sales grouped by `CUSTOMER_UNIQUE_ID`, excluding freight.

### Repeat Customers

Customers with more than one distinct delivered order.

**Validated value:** 2,801

### Repeat Purchase Rate

Repeat customers divided by total customers, multiplied by 100.

**Validated value:** 3.00%

This is an observed repeat purchase rate over the dataset, not a cohort-based retention rate.

## 6. Data Quality and Reconciliation

The following checks were executed successfully:

- Product dimension join row-count reconciliation
- Product dimension join sales reconciliation
- Customer dimension join row-count reconciliation
- Customer dimension join sales reconciliation
- Customer order-count reconciliation

**Automated SQL test file:** `tests/test_analytics_quality.sql`

All five checks returned `PASS`.

## 7. Known Limitations

- The dataset covers historical transactions rather than live sales.
- Canceled and non-delivered orders are excluded from the primary delivered-sales KPI.
- Product sales exclude freight, refunds, taxes, and other accounting adjustments.
- Missing product categories are grouped as `unknown`.
- Repeat purchase rate does not measure time-based customer retention.
- Sales trends may be affected by incomplete or sparse reporting periods.