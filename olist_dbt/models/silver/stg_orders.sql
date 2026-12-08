-- Silver: one row per order. Fixes types, standardizes status, adds delivery flags.
-- Data profile rules: #1, #2, #3

with src as (
    select * from {{ source('bronze', 'orders') }}
),

typed as (
    select
        trim(order_id)                                            as order_id,
        trim(customer_id)                                         as customer_id,
        lower(trim(order_status))                                 as order_status,
        try_cast(order_purchase_timestamp      as timestamp)      as purchased_at,
        try_cast(order_approved_at             as timestamp)      as approved_at,
        try_cast(order_delivered_carrier_date  as timestamp)      as shipped_at,
        try_cast(order_delivered_customer_date as timestamp)      as delivered_at,
        try_cast(order_estimated_delivery_date as timestamp)      as estimated_delivery_at,
        _ingested_at,
        _batch_id
    from src
)

select
    order_id,
    customer_id,
    order_status,
    purchased_at,
    approved_at,
    shipped_at,
    delivered_at,
    estimated_delivery_at,
    datediff(delivered_at, purchased_at)                          as delivery_days,
    case
        when delivered_at is null then null
        else delivered_at > estimated_delivery_at
    end                                                           as is_late,
    (order_status = 'delivered' and delivered_at is null)         as is_missing_delivery_date,
    _ingested_at,
    _batch_id
from typed
