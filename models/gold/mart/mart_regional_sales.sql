{{ config(materialized = 'view') }}

select 
      g.region,
      sum(f.sales) as revenue,
      sum(f.profit) as profit,
      {{ calculate_profit_margin(
        'SUM(f.profit)',
        'SUM(f.sales)'
    ) }} AS profit_margin_pct
from {{ ref('fct_sales') }} f 
join {{ ref('dim_geography') }} g
on f.geography_id = g.geography_id
group by g.region