-- Does the country match anything else? A US shop's domestic ground delivery cannot reach India or Spain,
-- and a real country would change the browser language and the share of visits that buy.
WITH e AS (
  SELECT IF(geo.country IN ('United States', 'India', 'Canada', 'United Kingdom', 'France', 'Spain', 'China', 'Japan'), geo.country, 'Other') AS country, event_name, device.language AS language,
    CONCAT(user_pseudo_id, '-', CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)) AS session,
    (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'shipping_tier') AS delivery
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
)
SELECT country, COUNT(DISTINCT session) AS n_sessions, COUNTIF(event_name = 'purchase' AND delivery IS NOT NULL) AS purchases_with_delivery,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(event_name = 'purchase' AND delivery LIKE '%Ground%'), COUNTIF(event_name = 'purchase' AND delivery IS NOT NULL)), 1) AS pct_us_ground_delivery,
  ROUND(100 * COUNT(DISTINCT IF(language = 'en-us', session, NULL)) / COUNT(DISTINCT session), 1) AS pct_language_en_us,
  ROUND(100 * COUNT(DISTINCT IF(STARTS_WITH(language, 'zh'), session, NULL)) / COUNT(DISTINCT session), 1) AS pct_language_chinese,
  ROUND(100 * COUNT(DISTINCT IF(event_name = 'purchase', session, NULL)) / COUNT(DISTINCT session), 2) AS pct_sessions_that_buy
FROM e GROUP BY country ORDER BY n_sessions DESC;
