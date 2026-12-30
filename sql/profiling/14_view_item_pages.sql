-- On which pages does "view_item" fire? The path depth tells a product page from a category page.
WITH v AS (
  SELECT REGEXP_REPLACE((SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'page_location'), r'[?#].*', '') AS url, ARRAY_LENGTH(items) AS n_items
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name = 'view_item' AND _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
)
SELECT CASE WHEN url IS NULL THEN 'no page' WHEN REGEXP_CONTAINS(url, r'\.axd') THEN 'product code page (.axd)' WHEN REGEXP_CONTAINS(url, r'(?i)/google\+redesign/.+/[^/]*google.*|/[^/]+\+[^/]+\+[^/]+$') THEN 'looks like a product page'
    WHEN REGEXP_CONTAINS(url, r'(?i)basket|checkout|signin|asearch') THEN 'basket, checkout, sign-in, search' ELSE 'looks like a category or other page' END AS page_type,
  COUNT(*) AS n_events, COUNT(DISTINCT url) AS n_urls, COUNTIF(n_items = 0) AS no_items, APPROX_TOP_COUNT(REGEXP_EXTRACT(url, r'https?://[^/]+(/.*)'), 4) AS examples
FROM v GROUP BY page_type ORDER BY n_events DESC;
