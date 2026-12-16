with 
source as (
    select * from {{ source('retail', 'raw_countries') }}
),
stg_countries as (
    select
        try_to_number(country_id) as country_id,
        country,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_countries