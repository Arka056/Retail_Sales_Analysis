with
customers as(
    select 
       *
    from {{ ref('stg__raw_customers') }}
    qualify row_number() over (
        partition by customer_id 
        order by batch_seq desc,
        ingested_at desc,
        source_file_name desc,
        source_row_number desc) = 1
)
select 
  c.customer_id,
  c.source_customer_id,
  {{ standardize_text('c.customer_name') }} as customer_name,
  s.segment
from customers c
join {{ ref('stg__raw_segments') }} s on c.segment_id = s.segment_id