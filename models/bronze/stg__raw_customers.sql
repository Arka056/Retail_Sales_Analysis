with 
source as (
    select * from {{ source('retail', 'raw_customers') }}
),
stg_customer as (
    select
        try_to_number(customer_id) as customer_id,
        source_customer_id,
        customer_name,
        try_to_number(segment_id) as segment_id,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_customer