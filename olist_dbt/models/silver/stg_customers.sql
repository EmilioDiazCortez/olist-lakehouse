-- Silver: one row per customer_id (one per order). customer_unique_id = the real person.
-- Data profile rules: #9, #10, #11

select
    trim(customer_id)                                    as customer_id,
    trim(customer_unique_id)                             as customer_unique_id,
    lpad(trim(customer_zip_code_prefix), 5, '0')         as zip_prefix,
    lower(trim(customer_city))                           as city,
    upper(trim(customer_state))                          as state,
    _ingested_at,
    _batch_id
from {{ source('bronze', 'customers') }}
