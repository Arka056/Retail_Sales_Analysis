with 
source as (
    select * from {{ source('retail', 'raw_geography') }}
),
stg_geography as (
    select
        try_to_number(geography_id) as geography_id,
        try_to_number(country_id) as country_id,
        try_to_number(region_id) as region_id,
        try_to_number(state_id) as state_id,
        try_to_number(city_id) as city_id,
        postal_code,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_geography