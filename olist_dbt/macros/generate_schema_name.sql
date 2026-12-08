{#
  Use the schema name exactly as configured (silver, gold) instead of dbt's
  default "<target_schema>_<custom_schema>" (which would give silver_silver).
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
