# E-Commerce Analytics Data Warehouse

A portfolio project demonstrating the design and implementation of a cloud-based e-commerce analytics warehouse using Snowflake, AWS S3, Python, SQL, and Power BI.

## Business Problem

E-commerce businesses need reliable reporting to understand revenue trends, product performance, customer purchasing behavior, and geographic sales patterns.

This project aims to transform raw retail transaction data into structured, analytics-ready datasets that support business intelligence and decision-making.

## Technology Stack

- **Snowflake:** Cloud data warehouse, SQL transformations, dimensional modeling
- **AWS S3:** Raw data storage
- **Python:** File preparation, ingestion automation, and validation
- **SQL:** Data cleaning, transformations, and business analytics
- **Power BI:** Interactive business dashboards
- **pytest:** Automated data quality and pipeline tests
- **Git & GitHub:** Version control and documentation

## Planned Architecture

Online Retail II Dataset → Python → AWS S3 → Snowflake RAW → Snowflake STAGING → Snowflake MARTS → Power BI

## Data Source

UCI Machine Learning Repository — Online Retail II

https://archive.ics.uci.edu/dataset/502/online+retail+ii

The dataset contains approximately 1.07 million transaction records from a UK-based online retailer.

## Data Warehouse Design

The warehouse uses three schemas:

- `RAW`: Original ingested records
- `STAGING`: Cleaned and validated records
- `MARTS`: Analytics-ready fact and dimension tables

## Planned Analytics

- Monthly revenue trends
- Best-selling products
- Customer purchasing behavior
- Geographic sales performance
- Repeat customer analysis
- Order cancellation analysis

## Project Status

**Day 1 — In progress**

Verified:
- Snowflake account created
- X-Small virtual warehouse configured
- Warehouse resource monitor assigned
- Database and three project schemas created
- Local project directory structure created

Remaining:
- Initialize Git repository
- Commit initial project files
- Complete Day 1 documentation

## Project Roadmap

10-day implementation covering Snowflake setup, data ingestion, SQL transformations, dimensional modeling, analytics