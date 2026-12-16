with 
source as (
    select * from {{ source('retail', 'raw_cities') }}
),
stg_city as (
    select
        try_to_number(city_id) as city_id,
        city,
        try_to_number(state_id) as state_id,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_city