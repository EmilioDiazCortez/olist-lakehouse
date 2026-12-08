-- Fails if any zip prefix lost its leading zeros or is malformed.
select 'customers' as tbl, zip_prefix from {{ ref('stg_customers') }} where length(zip_prefix) <> 5
union all
select 'sellers', zip_prefix from {{ ref('stg_sellers') }} where length(zip_prefix) <> 5
union all
select 'geolocation', zip_prefix from {{ ref('stg_geolocation') }} where length(zip_prefix) <> 5
