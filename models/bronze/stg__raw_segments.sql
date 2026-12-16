with 
source as (
    select * from {{ source('retail', 'raw_segments') }}
),
stg_segment as (
    select
        try_to_number(segment_id) as segment_id,
        segment,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_segment