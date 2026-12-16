{{ config(materialized='ephemeral') }}
select 
     distinct order_date as calendar_date 
from {{ ref('stg__raw_orders') }}