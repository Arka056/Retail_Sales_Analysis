select
      s.sales_id,
      s.order_id,
      s.customer_id,
      s.product_id,
      s.geography_id,
      o.order_date as date_key,
      s.sales,
      s.quantity,
      s.discount,
      s.profit,
      s.profit_margin_pct
from {{ ref('int_sales') }} s
join {{ ref('dim_orders') }} o on s.order_id = o.order_id