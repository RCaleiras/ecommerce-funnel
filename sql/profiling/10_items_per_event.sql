-- Is the product list of an event the product itself, or everything shown on the page?
SELECT event_name, COUNT(*) AS n_events, APPROX_QUANTILES(ARRAY_LENGTH(items), 100)[OFFSET(50)] AS median_items, APPROX_QUANTILES(ARRAY_LENGTH(items), 100)[OFFSET(90)] AS p90_items,
  MAX(ARRAY_LENGTH(items)) AS max_items, COUNTIF(ARRAY_LENGTH(items) = 1) AS one_item, COUNTIF(ARRAY_LENGTH(items) = 0) AS no_item,
  COUNTIF((SELECT COUNT(DISTINCT item_name) FROM UNNEST(items)) = 1) AS one_distinct_name
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name IN ('view_item', 'add_to_cart', 'begin_checkout', 'purchase', 'select_item', 'view_item_list') GROUP BY event_name ORDER BY event_name;
