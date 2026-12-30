{# Value of one event parameter. type: string_value, int_value or double_value. #}
{% macro event_param(key, type='string_value') -%}
  (SELECT value.{{ type }} FROM UNNEST(event_params) WHERE key = '{{ key }}')
{%- endmacro %}

{# Product name without case, spaces or symbols, so that "Land & Sea" and "Land+&+Sea" match. #}
{% macro product_key(column) -%}
  NULLIF(LOWER(REGEXP_REPLACE({{ column }}, r'[^A-Za-z0-9]', '')), '')
{%- endmacro %}
