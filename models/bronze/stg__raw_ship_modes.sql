with 
source as (
    select * from {{ source('retail', 'raw_ship_modes') }}
),
stg_ship_modes as (
    select
        try_to_number(shipmode_id) as shipmode_id,
        ship_mode,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_ship_modes