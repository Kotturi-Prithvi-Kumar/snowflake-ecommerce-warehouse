WITH test_results AS (

    -- Test 1: Raw and staging row counts match
    SELECT
        'row_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(*) FROM RAW.RAW_CATEGORY_TRANSLATION)
            =
            (SELECT COUNT(*) FROM STAGING.STG_CATEGORY_TRANSLATION),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: Portuguese category keys are unique
    SELECT
        'duplicate_portuguese_categories',
        COUNT(*)
    FROM (
        SELECT product_category_name
        FROM STAGING.STG_CATEGORY_TRANSLATION
        GROUP BY product_category_name
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: Required category values are populated
    SELECT
        'missing_category_values',
        COUNT(*)
    FROM STAGING.STG_CATEGORY_TRANSLATION
    WHERE product_category_name IS NULL
       OR product_category_name_english IS NULL
       OR TRIM(product_category_name) = ''
       OR TRIM(product_category_name_english) = ''

    UNION ALL

    -- Test 4: Category values are lowercase and trimmed
    SELECT
        'nonstandard_category_format',
        COUNT(*)
    FROM STAGING.STG_CATEGORY_TRANSLATION
    WHERE product_category_name
          <> LOWER(TRIM(product_category_name))
       OR product_category_name_english
          <> LOWER(TRIM(product_category_name_english))

    UNION ALL

    -- Test 5: English category names are unique
    SELECT
        'duplicate_english_categories',
        COUNT(*)
    FROM (
        SELECT product_category_name_english
        FROM STAGING.STG_CATEGORY_TRANSLATION
        GROUP BY product_category_name_english
        HAVING COUNT(*) > 1
    )

)

SELECT *
FROM test_results
WHERE failure_count > 0;