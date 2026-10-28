CREATE OR REPLACE VIEW STAGING.STG_ORDER_REVIEWS AS

SELECT
    -- Composite business key
    review_id,
    order_id,

    -- Customer satisfaction score
    review_score,

    -- Clean optional text fields
    NULLIF(TRIM(review_comment_title), '')
        AS review_comment_title,

    NULLIF(TRIM(review_comment_message), '')
        AS review_comment_message,

    -- Preserve review timestamps
    review_creation_date,
    review_answer_timestamp,

    -- Review completeness indicators
    IFF(
        NULLIF(TRIM(review_comment_title), '') IS NOT NULL,
        TRUE,
        FALSE
    ) AS has_comment_title,

    IFF(
        NULLIF(TRIM(review_comment_message), '') IS NOT NULL,
        TRUE,
        FALSE
    ) AS has_comment_message,

    -- Customer satisfaction indicators
    IFF(review_score >= 4, TRUE, FALSE)
        AS is_positive_review,

    IFF(review_score <= 2, TRUE, FALSE)
        AS is_negative_review

FROM RAW.RAW_ORDER_REVIEWS;