with 
source as (
    select * from {{ source('retail', 'raw_states') }}
),
stg_states as (
    select
        try_to_number(state_id) as state_id,
        state,
        try_to_number(region_id) as region_id,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_states