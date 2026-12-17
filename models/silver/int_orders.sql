{{ 
   config(materialized='incremental', 
   incremental_strategy='append') 
}}

select 
     o.order_id, o.source_order_id, 
     o.order_date, o.ship_date,
     s.ship_mode, 
     datediff(day, o.order_date, o.ship_date) as shipping_days,
     o.batch_seq
from {{ ref('stg__raw_orders') }} o
join {{ ref('stg__raw_ship_modes') }} s 
on o.shipmode_id = s.shipmode_id
{% if is_incremental() %}
where o.batch_seq > (select coalesce(max(batch_seq), 0) 
from {{ this }})
{% endif %}
