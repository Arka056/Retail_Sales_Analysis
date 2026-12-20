select
     p.product_id, 
     p.source_product_id,
     {{ standardize_text('p.product_name') }} as product_name,
     s.sub_category,
     c.category
from {{ ref('stg__raw_products') }} p
join {{ ref('stg__raw_subcategories') }} s
on p.subcategory_id = s.subcategory_id
join {{ ref('stg__raw_categories') }} c
on s.category_id = c.category_id