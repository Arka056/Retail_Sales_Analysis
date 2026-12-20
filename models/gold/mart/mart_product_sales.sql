{{ config(materialized = 'view') }}

select
      p.category,
      p.sub_category,
      sum(f.sales) as revenue,
      sum(f.profit) as profit
from {{ ref('fct_sales') }} f
join {{ ref('dim_products') }} p
on f.product_id = p.product_id
group by p.category, p.sub_category;