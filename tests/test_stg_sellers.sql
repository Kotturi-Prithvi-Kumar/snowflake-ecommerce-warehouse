WITH test_results AS (

    -- Test 1: Raw and staging row counts match
    SELECT
        'row_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(*) FROM RAW.RAW_SELLERS)
            =
            (SELECT COUNT(*) FROM STAGING.STG_SELLERS),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: Seller IDs are unique
    SELECT
        'duplicate_seller_ids',
        COUNT(*)
    FROM (
        SELECT seller_id
        FROM STAGING.STG_SELLERS
        GROUP BY seller_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: Required identifiers are not NULL
    SELECT
        'null_seller_ids',
        COUNT(*)
    FROM STAGING.STG_SELLERS
    WHERE seller_id IS NULL

    UNION ALL

    -- Test 4: ZIP prefixes contain exactly five digits
    SELECT
        'invalid_zip_prefixes',
        COUNT(*)
    FROM STAGING.STG_SELLERS
    WHERE seller_zip_code_prefix IS NULL
       OR NOT REGEXP_LIKE(seller_zip_code_prefix, '[0-9]{5}')

    UNION ALL

    -- Test 5: State codes are uppercase two-letter values
    SELECT
        'invalid_state_codes',
        COUNT(*)
    FROM STAGING.STG_SELLERS
    WHERE seller_state IS NULL
       OR NOT REGEXP_LIKE(seller_state, '[A-Z]{2}')

    UNION ALL

    -- Test 6: City names are populated
    SELECT
        'missing_seller_cities',
        COUNT(*)
    FROM STAGING.STG_SELLERS
    WHERE seller_city IS NULL
       OR TRIM(seller_city) = ''

    UNION ALL

    -- Test 7: Every order-item seller exists
    SELECT
        'orphan_seller_references',
        COUNT(*)
    FROM STAGING.STG_ORDER_ITEMS i
    LEFT JOIN STAGING.STG_SELLERS s
        ON i.seller_id = s.seller_id
    WHERE s.seller_id IS NULL

)

SELECT *
FROM test_results
WHERE failure_count > 0;