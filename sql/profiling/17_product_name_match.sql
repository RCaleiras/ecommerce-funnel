-- Can the product seen (last part of the page address) be linked to the product bought (its name)?
WITH pages AS (
  SELECT LOWER(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_EXTRACT(REGEXP_REPLACE((SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'page_location'), r'[?#].*|\.axd', ''), r'([^/]+)/?$'), r'%[0-9A-Fa-f]{2}', ''), r'[^A-Za-z0-9]', '')) AS k
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name = 'view_item' AND ARRAY_LENGTH(items) = 0 AND _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
), seen AS (SELECT k, COUNT(*) AS n_views FROM pages GROUP BY k),
sold AS (
  SELECT LOWER(REGEXP_REPLACE(i.item_name, r'[^A-Za-z0-9]', '')) AS k, SUM(i.quantity) AS units, SUM(i.item_revenue_in_usd) AS revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`, UNNEST(items) AS i WHERE event_name = 'purchase' AND _TABLE_SUFFIX BETWEEN '20201126' AND '20210131' GROUP BY k
)
SELECT (SELECT COUNT(*) FROM seen) AS pages_seen, (SELECT SUM(n_views) FROM seen) AS views, (SELECT COUNT(*) FROM sold) AS products_sold,
  COUNT(*) AS matched, SUM(n_views) AS views_matched, ROUND(100 * SUM(n_views) / (SELECT SUM(n_views) FROM seen), 1) AS pct_views_matched, ROUND(100 * SUM(revenue) / (SELECT SUM(revenue) FROM sold), 1) AS pct_revenue_matched
FROM seen JOIN sold USING (k);
