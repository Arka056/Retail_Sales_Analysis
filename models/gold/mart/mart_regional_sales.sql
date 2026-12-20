{{ config(materialized = 'view') }}

select 
      g.region,
      sum(f.sales) as revenue,
      sum(f.profit) as profit
from {{ ref('fct_sales') }} f 
join {{ ref('dim_geography') }} g
on f.geography_id = g.geography_id
group by g.region;