with 
source as (
    select * from {{ source('retail', 'raw_sales') }}
),
stg_sales as (
    select
        try_to_number(sales_key) as sales_id,
        try_to_number(order_key) as order_id,
        try_to_number(customer_key) as customer_id,
        try_to_number(product_key) as product_id,
        try_to_number(geography_key) as geography_id,
        try_to_decimal(sales, 18, 2) as sales,
        try_to_number(quantity) as quantity,
        try_to_decimal(discount, 18, 2) as discount,
        try_to_decimal(profit, 18, 2) as profit,
        batch_seq,
        source_file_name,
        source_row_number,
        ingested_at
    from source
)

select * from stg_sales