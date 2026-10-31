-- Date dimension
-- Grain: one row per calendar date
-- Range: 2016-01-01 to 2018-12-31

CREATE TABLE IF NOT EXISTS ECOMMERCE_DB.MARTS.DIM_DATE AS
WITH date_spine AS (
    SELECT
        DATEADD(
            DAY,
            SEQ4(),
            '2016-01-01'::DATE
        ) AS full_date
    FROM TABLE(GENERATOR(ROWCOUNT => 1096))
)
SELECT
    TO_NUMBER(TO_CHAR(full_date, 'YYYYMMDD')) AS date_key,
    full_date,
    YEAR(full_date) AS year,
    MONTH(full_date) AS month,
    MONTHNAME(full_date) AS month_name,
    QUARTER(full_date) AS quarter,
    DAY(full_date) AS day_of_month,
    DAYOFWEEKISO(full_date) AS day_of_week,
    DAYNAME(full_date) AS day_name,
    WEEKISO(full_date) AS week_of_year,
    IFF(DAYOFWEEKISO(full_date) IN (6, 7), TRUE, FALSE)
        AS is_weekend
FROM date_spine;