-- =====================================================
-- Project: Snowflake E-commerce Analytics Warehouse
-- Layer: RAW
-- Purpose: Create source-aligned customer table
-- =====================================================

USE DATABASE ECOMMERCE_DB;
USE SCHEMA RAW;

CREATE TABLE IF NOT EXISTS RAW_CUSTOMERS (
    CUSTOMER_ID VARCHAR(50),
    CUSTOMER_UNIQUE_ID VARCHAR(50),
    CUSTOMER_ZIP_CODE_PREFIX VARCHAR(10),
    CUSTOMER_CITY VARCHAR(100),
    CUSTOMER_STATE VARCHAR(10)
);

-- =====================================================
-- RAW ORDERS
-- Source: olist_orders_dataset.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_ORDERS (
    ORDER_ID VARCHAR(50),
    CUSTOMER_ID VARCHAR(50),
    ORDER_STATUS VARCHAR(30),
    ORDER_PURCHASE_TIMESTAMP TIMESTAMP_NTZ,
    ORDER_APPROVED_AT TIMESTAMP_NTZ,
    ORDER_DELIVERED_CARRIER_DATE TIMESTAMP_NTZ,
    ORDER_DELIVERED_CUSTOMER_DATE TIMESTAMP_NTZ,
    ORDER_ESTIMATED_DELIVERY_DATE TIMESTAMP_NTZ
);


-- =====================================================
-- RAW ORDER ITEMS
-- Source: olist_order_items_dataset.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_ORDER_ITEMS (
    ORDER_ID VARCHAR(50),
    ORDER_ITEM_ID NUMBER(10,0),
    PRODUCT_ID VARCHAR(50),
    SELLER_ID VARCHAR(50),
    SHIPPING_LIMIT_DATE TIMESTAMP_NTZ,
    PRICE NUMBER(12,2),
    FREIGHT_VALUE NUMBER(12,2)
);

-- =====================================================
-- RAW ORDER PAYMENTS
-- Source: olist_order_payments_dataset.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_ORDER_PAYMENTS (
    ORDER_ID VARCHAR(50),
    PAYMENT_SEQUENTIAL NUMBER(10,0),
    PAYMENT_TYPE VARCHAR(30),
    PAYMENT_INSTALLMENTS NUMBER(10,0),
    PAYMENT_VALUE NUMBER(12,2)
);

-- =====================================================
-- RAW ORDER REVIEWS
-- Source: olist_order_reviews_dataset.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_ORDER_REVIEWS (
    REVIEW_ID VARCHAR(50),
    ORDER_ID VARCHAR(50),
    REVIEW_SCORE NUMBER(10,0),
    REVIEW_COMMENT_TITLE VARCHAR(500),
    REVIEW_COMMENT_MESSAGE VARCHAR(16777216),
    REVIEW_CREATION_DATE TIMESTAMP_NTZ,
    REVIEW_ANSWER_TIMESTAMP TIMESTAMP_NTZ
);

-- =====================================================
-- RAW PRODUCTS
-- Source: olist_products_dataset.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_PRODUCTS (
    PRODUCT_ID VARCHAR(50),
    PRODUCT_CATEGORY_NAME VARCHAR(255),
    PRODUCT_NAME_LENGHT NUMBER(10,0),
    PRODUCT_DESCRIPTION_LENGHT NUMBER(10,0),
    PRODUCT_PHOTOS_QTY NUMBER(10,0),
    PRODUCT_WEIGHT_G NUMBER(12,2),
    PRODUCT_LENGTH_CM NUMBER(12,2),
    PRODUCT_HEIGHT_CM NUMBER(12,2),
    PRODUCT_WIDTH_CM NUMBER(12,2)
);

-- =====================================================
-- RAW SELLERS
-- Source: olist_sellers_dataset.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_SELLERS (
    SELLER_ID VARCHAR(50),
    SELLER_ZIP_CODE_PREFIX VARCHAR(10),
    SELLER_CITY VARCHAR(100),
    SELLER_STATE VARCHAR(10)
);

-- =====================================================
-- RAW GEOLOCATION
-- Source: olist_geolocation_dataset.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_GEOLOCATION (
    GEOLOCATION_ZIP_CODE_PREFIX VARCHAR(10),
    GEOLOCATION_LAT FLOAT,
    GEOLOCATION_LNG FLOAT,
    GEOLOCATION_CITY VARCHAR(100),
    GEOLOCATION_STATE VARCHAR(10)
);

-- =====================================================
-- RAW CATEGORY TRANSLATION
-- Source: product_category_name_translation.csv
-- =====================================================

CREATE TABLE IF NOT EXISTS RAW_CATEGORY_TRANSLATION (
    PRODUCT_CATEGORY_NAME VARCHAR(255),
    PRODUCT_CATEGORY_NAME_ENGLISH VARCHAR(255)
);