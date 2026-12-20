{{ config(materialized = 'view') }}

select 
      date_trunc('month', date_key) as sales_month,
      count(distinct order_id) as total_orders,
      sum(sales) as revenue,
      sum(profit) as profit
from {{ ref('fct_sales') }} group by sales_month