-- Silver: one row per (review_id, order_id). Duplicates removed, keeping the latest answer.
-- Data profile rules: #7, #8

with typed as (
    select
        trim(review_id)                                  as review_id,
        trim(order_id)                                   as order_id,
        try_cast(review_score as int)                    as review_score,
        review_comment_title,
        review_comment_message,
        try_cast(review_creation_date as timestamp)      as review_created_at,
        try_cast(review_answer_timestamp as timestamp)   as review_answered_at,
        _ingested_at,
        _batch_id
    from {{ source('bronze', 'order_reviews') }}
),

ranked as (
    select
        *,
        row_number() over (
            partition by review_id, order_id
            order by review_answered_at desc
        ) as rn
    from typed
)

select
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_created_at,
    review_answered_at,
    _ingested_at,
    _batch_id
from ranked
where rn = 1
