-- =====================================================
-- Project: Snowflake E-commerce Analytics Warehouse
-- Purpose: Create internal stage for CSV ingestion
-- =====================================================

USE DATABASE ECOMMERCE_DB;
USE SCHEMA RAW;

CREATE STAGE IF NOT EXISTS ECOMMERCE_CSV_STAGE
    FILE_FORMAT = ECOMMERCE_CSV_FORMAT;