{{ config(materialized = 'view') }}

select 
      date_trunc('month', date_key) as sales_month,
      count(distinct order_id) as total_orders,
      sum(sales) as revenue,
      sum(profit) as profit,
      {{ calculate_profit_margin(
        'SUM(profit)',
        'SUM(sales)'
    ) }} AS profit_margin_pct
from {{ ref('fct_sales') }} group by sales_month