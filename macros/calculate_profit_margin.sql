{% macro calculate_profit_margin(profit, revenue) %}

    ROUND(
        ({{ profit }}) / NULLIF(({{ revenue }}), 0) * 100,
        2
    )

{% endmacro %}