select
    g.geography_id,
    g.postal_code,
    c.city,
    s.state,
    r.region,
    cn.country
from {{ ref('stg__raw_geography') }} g

join {{ ref('stg__raw_cities') }} c
    on g.city_id = c.city_id

join {{ ref('stg__raw_states') }} s
    on g.state_id = s.state_id

join {{ ref('stg__raw_regions') }} r
    on g.region_id = r.region_id

join {{ ref('stg__raw_countries') }} cn
    on g.country_id = cn.country_id