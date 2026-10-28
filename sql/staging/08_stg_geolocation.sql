CREATE OR REPLACE VIEW STAGING.STG_GEOLOCATION AS

WITH normalized AS (
    SELECT
        LPAD(
            TRIM(geolocation_zip_code_prefix::VARCHAR),
            5,
            '0'
        ) AS zip_code_prefix,

        INITCAP(TRIM(geolocation_city))
            AS geolocation_city,

        UPPER(TRIM(geolocation_state))
            AS geolocation_state,

        geolocation_lat,
        geolocation_lng

    FROM RAW.RAW_GEOLOCATION
),

state_counts AS (
    SELECT
        zip_code_prefix,
        geolocation_state,
        COUNT(*) AS state_record_count

    FROM normalized
    GROUP BY 1, 2
),

ranked_states AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY zip_code_prefix
            ORDER BY state_record_count DESC,
                     geolocation_state ASC
        ) AS state_rank

    FROM state_counts
),

selected_states AS (
    SELECT
        zip_code_prefix,
        geolocation_state
    FROM ranked_states
    WHERE state_rank = 1
),

city_counts AS (
    SELECT
        n.zip_code_prefix,
        n.geolocation_state,
        n.geolocation_city,
        COUNT(*) AS city_record_count

    FROM normalized n

    INNER JOIN selected_states s
        ON n.zip_code_prefix = s.zip_code_prefix
       AND n.geolocation_state = s.geolocation_state

    GROUP BY 1, 2, 3
),

ranked_cities AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY zip_code_prefix
            ORDER BY city_record_count DESC,
                     geolocation_city ASC
        ) AS city_rank

    FROM city_counts
),

representative_coordinates AS (
    SELECT
        n.zip_code_prefix,

        MEDIAN(n.geolocation_lat)
            AS geolocation_lat,

        MEDIAN(n.geolocation_lng)
            AS geolocation_lng

    FROM normalized n

    INNER JOIN selected_states s
        ON n.zip_code_prefix = s.zip_code_prefix
       AND n.geolocation_state = s.geolocation_state

    GROUP BY n.zip_code_prefix
),

zip_quality AS (
    SELECT
        zip_code_prefix,
        COUNT(*) AS source_record_count,
        COUNT(DISTINCT geolocation_state)
            AS distinct_state_count

    FROM normalized
    GROUP BY zip_code_prefix
)

SELECT
    s.zip_code_prefix,

    c.geolocation_city,
    s.geolocation_state,

    r.geolocation_lat,
    r.geolocation_lng,

    q.source_record_count,

    IFF(
        q.distinct_state_count > 1,
        TRUE,
        FALSE
    ) AS has_state_conflict

FROM selected_states s

INNER JOIN ranked_cities c
    ON s.zip_code_prefix = c.zip_code_prefix
   AND c.city_rank = 1

INNER JOIN representative_coordinates r
    ON s.zip_code_prefix = r.zip_code_prefix

INNER JOIN zip_quality q
    ON s.zip_code_prefix = q.zip_code_prefix;