-- Fails if any review score is missing or outside 1-5.
select *
from {{ ref('stg_order_reviews') }}
where review_score is null or review_score not between 1 and 5
