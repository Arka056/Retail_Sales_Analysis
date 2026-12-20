select
      calendar_date AS date_key,
      YEAR(calendar_date) AS year,
      QUARTER(calendar_date) AS quarter,
      MONTH(calendar_date) AS month,
      MONTHNAME(calendar_date) AS month_name,
      DAY(calendar_date) AS day,
      DAYNAME(calendar_date) AS day_name
from {{ ref('stg_calender_dates') }}