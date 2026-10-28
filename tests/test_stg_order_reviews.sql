WITH test_results AS (

    -- Test 1: Preserve all raw records
    SELECT
        'row_count_mismatch' AS test_name,
        IFF(
            (SELECT COUNT(*) FROM RAW.RAW_ORDER_REVIEWS)
            =
            (SELECT COUNT(*) FROM STAGING.STG_ORDER_REVIEWS),
            0, 1
        ) AS failure_count

    UNION ALL

    -- Test 2: Composite key must be unique
    SELECT
        'duplicate_review_order_pairs',
        COUNT(*)
    FROM (
        SELECT review_id, order_id
        FROM STAGING.STG_ORDER_REVIEWS
        GROUP BY review_id, order_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- Test 3: Required identifiers must exist
    SELECT
        'null_review_identifiers',
        COUNT(*)
    FROM STAGING.STG_ORDER_REVIEWS
    WHERE review_id IS NULL
       OR order_id IS NULL

    UNION ALL

    -- Test 4: Review scores must be 1–5
    SELECT
        'invalid_review_scores',
        COUNT(*)
    FROM STAGING.STG_ORDER_REVIEWS
    WHERE review_score IS NULL
       OR review_score NOT BETWEEN 1 AND 5

    UNION ALL

    -- Test 5: Comment flags must match cleaned text
    SELECT
        'comment_flag_mismatch',
        COUNT(*)
    FROM STAGING.STG_ORDER_REVIEWS
    WHERE has_comment_title
          IS DISTINCT FROM (review_comment_title IS NOT NULL)
       OR has_comment_message
          IS DISTINCT FROM (review_comment_message IS NOT NULL)

    UNION ALL

    -- Test 6: Satisfaction flags must match scores
    SELECT
        'satisfaction_flag_mismatch',
        COUNT(*)
    FROM STAGING.STG_ORDER_REVIEWS
    WHERE is_positive_review
          IS DISTINCT FROM (review_score >= 4)
       OR is_negative_review
          IS DISTINCT FROM (review_score <= 2)

    UNION ALL

    -- Test 7: Every review references an existing order
    SELECT
        'orphan_order_references',
        COUNT(*)
    FROM STAGING.STG_ORDER_REVIEWS r
    LEFT JOIN STAGING.STG_ORDERS o
        ON r.order_id = o.order_id
    WHERE o.order_id IS NULL

)

SELECT *
FROM test_results
WHERE failure_count > 0;