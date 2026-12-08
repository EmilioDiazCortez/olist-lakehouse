-- Silver: one row per item in an order. Prices cast to decimals.
-- Data profile rule: #4

select
    trim(order_id)                                       as order_id,
    try_cast(order_item_id as int)                       as order_item_id,
    trim(product_id)                                     as product_id,
    trim(seller_id)                                      as seller_id,
    try_cast(shipping_limit_date as timestamp)           as shipping_limit_at,
    try_cast(price as decimal(10, 2))                    as price,
    try_cast(freight_value as decimal(10, 2))            as freight_value,
    _ingested_at,
    _batch_id
from {{ source('bronze', 'order_items') }}
