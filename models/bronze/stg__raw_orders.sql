with 
source as (
    select * from {{ source('retail', 'raw_orders') }}
),
stg_order as (
    select
        try_to_number(order_key) as order_id,
        source_order_id,
        try_to_date(order_date) as order_date,
        try_to_date(ship_date) as ship_date,
        try_to_number(shipmode_id) as shipmode_id,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)
select * from stg_order