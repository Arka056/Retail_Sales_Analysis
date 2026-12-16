with 
source as (
    select * from {{ source('retail', 'raw_products') }}
),
stg_product as (
    select
        try_to_number(product_id) as product_id,
        source_product_id,
        product_name,
        try_to_number(subcategory_id) as subcategory_id,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_product