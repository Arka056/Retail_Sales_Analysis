with 
source as (
    select * from {{ source('retail', 'raw_subcategories') }}
),
stg_subcategory as (
    select
        try_to_number(subcategory_id) as subcategory_id,
        sub_category,
        try_to_number(category_id) as category_id,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_subcategory