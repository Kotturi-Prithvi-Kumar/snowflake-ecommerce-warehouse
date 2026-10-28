WITH test_results AS (

    -- Test 1: Raw and staging counts match
    SELECT
        'row_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(*) FROM RAW.RAW_PRODUCTS)
            =
            (SELECT COUNT(*) FROM STAGING.STG_PRODUCTS),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: Product IDs are unique
    SELECT
        'duplicate_product_ids',
        COUNT(*)
    FROM (
        SELECT product_id
        FROM STAGING.STG_PRODUCTS
        GROUP BY product_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: Product IDs are not NULL
    SELECT
        'null_product_ids',
        COUNT(*)
    FROM STAGING.STG_PRODUCTS
    WHERE product_id IS NULL

    UNION ALL

    -- Test 4: Categories are populated
    SELECT
        'null_or_blank_categories',
        COUNT(*)
    FROM STAGING.STG_PRODUCTS
    WHERE product_category_name IS NULL
       OR TRIM(product_category_name) = ''

    UNION ALL

    -- Test 5: Cleaned measurements are positive
    SELECT
        'invalid_cleaned_measurements',
        COUNT(*)
    FROM STAGING.STG_PRODUCTS
    WHERE product_weight_g <= 0
       OR product_length_cm <= 0
       OR product_height_cm <= 0
       OR product_width_cm <= 0

    UNION ALL

    -- Test 6: Category flags match cleaned values
    SELECT
        'category_flag_mismatch',
        COUNT(*)
    FROM STAGING.STG_PRODUCTS
    WHERE
        (has_valid_category = FALSE
         AND product_category_name <> 'unknown')
        OR
        (has_valid_category = TRUE
         AND product_category_name = 'unknown')

    UNION ALL

    -- Test 7: All order-item products exist
    SELECT
        'orphan_product_references',
        COUNT(*)
    FROM STAGING.STG_ORDER_ITEMS i
    LEFT JOIN STAGING.STG_PRODUCTS p
        ON i.product_id = p.product_id
    WHERE p.product_id IS NULL

)

SELECT *
FROM test_results
WHERE failure_count > 0;