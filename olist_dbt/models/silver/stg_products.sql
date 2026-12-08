-- Silver: one row per product. English category names, typo columns renamed.
-- Data profile rules: #12, #13, #14, #15

with products as (
    select * from {{ source('bronze', 'products') }}
),

translation as (
    select
        trim(product_category_name)                      as category_name_pt,
        trim(product_category_name_english)              as category_name_en
    from {{ source('bronze', 'category_translation') }}
)

select
    trim(p.product_id)                                   as product_id,
    coalesce(t.category_name_en,
             trim(p.product_category_name),
             'unknown')                                  as category_name,
    trim(p.product_category_name)                        as category_name_pt,
    try_cast(p.product_name_lenght as int)               as product_name_length,
    try_cast(p.product_description_lenght as int)        as product_description_length,
    try_cast(p.product_photos_qty as int)                as product_photos_qty,
    try_cast(p.product_weight_g as int)                  as product_weight_g,
    try_cast(p.product_length_cm as int)                 as product_length_cm,
    try_cast(p.product_height_cm as int)                 as product_height_cm,
    try_cast(p.product_width_cm as int)                  as product_width_cm,
    p._ingested_at,
    p._batch_id
from products p
left join translation t
    on trim(p.product_category_name) = t.category_name_pt
