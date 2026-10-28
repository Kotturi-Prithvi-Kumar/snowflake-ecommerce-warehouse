WITH test_results AS (

    -- Test 1: Every raw ZIP prefix is represented
    SELECT
        'zip_prefix_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(DISTINCT geolocation_zip_code_prefix)
             FROM RAW.RAW_GEOLOCATION)
            =
            (SELECT COUNT(*)
             FROM STAGING.STG_GEOLOCATION),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: ZIP prefixes are unique
    SELECT
        'duplicate_zip_prefixes',
        COUNT(*)
    FROM (
        SELECT zip_code_prefix
        FROM STAGING.STG_GEOLOCATION
        GROUP BY zip_code_prefix
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: ZIP prefixes contain exactly five digits
    SELECT
        'invalid_zip_prefixes',
        COUNT(*)
    FROM STAGING.STG_GEOLOCATION
    WHERE zip_code_prefix IS NULL
       OR NOT REGEXP_LIKE(zip_code_prefix, '[0-9]{5}')

    UNION ALL

    -- Test 4: Coordinates are present and valid
    SELECT
        'invalid_coordinates',
        COUNT(*)
    FROM STAGING.STG_GEOLOCATION
    WHERE geolocation_lat IS NULL
       OR geolocation_lng IS NULL
       OR geolocation_lat NOT BETWEEN -90 AND 90
       OR geolocation_lng NOT BETWEEN -180 AND 180

    UNION ALL

    -- Test 5: State codes are valid
    SELECT
        'invalid_state_codes',
        COUNT(*)
    FROM STAGING.STG_GEOLOCATION
    WHERE geolocation_state IS NULL
       OR NOT REGEXP_LIKE(geolocation_state, '[A-Z]{2}')

    UNION ALL

    -- Test 6: All source records are accounted for
    SELECT
        'source_record_count_mismatch',
        IFF(
            (SELECT SUM(source_record_count)
             FROM STAGING.STG_GEOLOCATION)
            =
            (SELECT COUNT(*)
             FROM RAW.RAW_GEOLOCATION),
            0, 1
        )

    UNION ALL

    -- Test 7: State conflict flags match source data
    SELECT
        'state_conflict_flag_mismatch',
        COUNT(*)
    FROM STAGING.STG_GEOLOCATION g
    INNER JOIN (
        SELECT
            LPAD(
                TRIM(geolocation_zip_code_prefix::VARCHAR),
                5,
                '0'
            ) AS zip_code_prefix,
            COUNT(DISTINCT UPPER(TRIM(geolocation_state)))
                AS state_count
        FROM RAW.RAW_GEOLOCATION
        GROUP BY 1
    ) r
        ON g.zip_code_prefix = r.zip_code_prefix
    WHERE g.has_state_conflict
          IS DISTINCT FROM (r.state_count > 1)

)

SELECT *
FROM test_results
WHERE failure_count > 0;