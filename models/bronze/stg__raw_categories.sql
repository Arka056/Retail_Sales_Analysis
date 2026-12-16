with 
source as (
    select * from {{ source('retail', 'raw_categories') }}
),
stg_categories as (
    select
        try_to_number(category_id) as category_id,
        category,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_categories