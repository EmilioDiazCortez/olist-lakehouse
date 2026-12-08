-- Silver: one row per payment (an order can have several). Summed per order in gold.
-- Data profile rules: #5, #6

select
    trim(order_id)                                       as order_id,
    try_cast(payment_sequential as int)                  as payment_sequential,
    lower(trim(payment_type))                            as payment_type,
    try_cast(payment_installments as int)                as payment_installments,
    try_cast(payment_value as decimal(10, 2))            as payment_value,
    coalesce(try_cast(payment_value as decimal(10, 2)), 0) = 0 as is_zero_payment,
    _ingested_at,
    _batch_id
from {{ source('bronze', 'order_payments') }}
