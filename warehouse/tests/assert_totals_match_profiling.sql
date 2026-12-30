-- The models must give the figures found by the independent profiling queries (docs/data_quality.md; sql/profiling 01 and 12).
-- The source never changes, so these are exact.
WITH checks AS (
  SELECT 'events' AS what, COUNT(*) AS actual, 4295584 AS expected FROM {{ ref('stg_events') }}
  UNION ALL SELECT 'sessions', COUNT(*), 360129 FROM {{ ref('fct_sessions') }}
  UNION ALL SELECT 'orders', COUNT(*), 5372 FROM {{ ref('fct_orders') }}
  UNION ALL SELECT 'orders with a value', COUNTIF(has_value), 4922 FROM {{ ref('fct_orders') }}
  UNION ALL SELECT 'sales in USD', CAST(ROUND(SUM(revenue)) AS INT64), 340647 FROM {{ ref('fct_orders') }}
)

SELECT * FROM checks WHERE actual != expected
