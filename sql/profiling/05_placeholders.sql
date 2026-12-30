-- How much of each column we want to cut by is masked or empty? One row per visitor.
WITH u AS (
  SELECT user_pseudo_id, ANY_VALUE(traffic_source.source) AS source, ANY_VALUE(traffic_source.medium) AS medium, ANY_VALUE(device.category) AS device,
    ANY_VALUE(device.operating_system) AS os, ANY_VALUE(geo.country) AS country, LOGICAL_OR(event_name = 'purchase') AS bought,
    COUNT(DISTINCT device.category) AS n_devices, COUNT(DISTINCT geo.country) AS n_countries, COUNT(DISTINCT traffic_source.medium) AS n_mediums
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` GROUP BY user_pseudo_id
), long AS (
  SELECT col, val, bought FROM u UNPIVOT INCLUDE NULLS (val FOR col IN (source, medium, device, os, country))
)
SELECT col, ROUND(100 * COUNTIF(IFNULL(val, '') IN ('', '<Other>', '(data deleted)', '(not set)')) / COUNT(*), 1) AS pct_masked_visitors,
  ROUND(100 * COUNTIF(bought AND IFNULL(val, '') IN ('', '<Other>', '(data deleted)', '(not set)')) / COUNTIF(bought), 1) AS pct_masked_buyers,
  COUNT(DISTINCT val) AS n_values
FROM long GROUP BY col
UNION ALL SELECT 'visitors with 2+ devices / countries / channels', ROUND(100 * COUNTIF(n_devices > 1) / COUNT(*), 1), ROUND(100 * COUNTIF(n_countries > 1) / COUNT(*), 1), COUNTIF(n_mediums > 1) FROM u
ORDER BY col;
