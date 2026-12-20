{{ 
    config(
      materialized = 'incremental',
      unique_key = 'sales_id',
      incremental_strategy = 'merge' 
)}}

with incoming as(
    select * from {{ ref('stg__raw_sales') }}
    {% if is_incremental() %}
      where batch_seq >= (select coalesce(max(batch_seq), 0)
      from {{ this }})
    {% endif %}
), deduplicated as(
    select 
         *
    from incoming
    qualify row_number() over (
        partition by sales_id
        order by batch_seq desc, 
        ingested_at desc,
        source_file_name desc,
        source_row_number desc
    ) = 1 
)

select 
     *,
     {{ calculate_profit_margin('profit', 'sales') }}
     --round(profit / nullif(sales, 0) * 100, 2)
     as profit_margin_pct
from deduplicated