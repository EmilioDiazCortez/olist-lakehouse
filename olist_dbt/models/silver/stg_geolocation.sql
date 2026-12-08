-- Silver: ~1M raw rows reduced to one row per zip code prefix.
-- Data profile rules: #9, #10, #16

select
    lpad(trim(geolocation_zip_code_prefix), 5, '0')      as zip_prefix,
    avg(try_cast(geolocation_lat as double))             as latitude,
    avg(try_cast(geolocation_lng as double))             as longitude,
    min(lower(trim(geolocation_city)))                   as city,
    min(upper(trim(geolocation_state)))                  as state
from {{ source('bronze', 'geolocation') }}
group by lpad(trim(geolocation_zip_code_prefix), 5, '0')
