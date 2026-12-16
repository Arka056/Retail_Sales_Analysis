with 
source as (
    select * from {{ source('retail', 'raw_regions') }}
),
stg_regions as (
    select
        try_to_number(region_id) as region_id,
        region,
        try_to_number(country_id) as country_id,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_regions