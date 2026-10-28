-- Each returned row represents a failed test.

WITH test_results AS (

    -- Test 1: Raw and staging row counts match
    SELECT
        'row_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(*) FROM RAW.RAW_CUSTOMERS)
            =
            (SELECT COUNT(*) FROM STAGING.STG_CUSTOMERS),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: Customer IDs are unique
    SELECT
        'duplicate_customer_ids',
        COUNT(*)
    FROM (
        SELECT customer_id
        FROM STAGING.STG_CUSTOMERS
        GROUP BY customer_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: Customer identifiers are populated
    SELECT
        'null_customer_identifiers',
        COUNT(*)
    FROM STAGING.STG_CUSTOMERS
    WHERE customer_id IS NULL
       OR customer_unique_id IS NULL

    UNION ALL

    -- Test 4: ZIP prefixes have five characters
    SELECT
        'invalid_zip_prefix',
        COUNT(*)
    FROM STAGING.STG_CUSTOMERS
    WHERE customer_zip_code_prefix IS NULL
       OR LENGTH(customer_zip_code_prefix) <> 5

    UNION ALL

    -- Test 5: State codes are standardized
    SELECT
        'invalid_state_format',
        COUNT(*)
    FROM STAGING.STG_CUSTOMERS
    WHERE customer_state IS NULL
       OR LENGTH(customer_state) <> 2
       OR NOT REGEXP_LIKE(customer_state, '[A-Z]{2}')

)

SELECT *
FROM test_results
WHERE failure_count > 0;