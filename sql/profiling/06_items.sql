-- Are the products inside each event good enough for "seen a lot, bought little"?
WITH i AS (
  SELECT event_name, event_date, i.item_id, i.item_name, i.item_category, i.quantity, i.price_in_usd, i.item_revenue_in_usd
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`, UNNEST(items) AS i WHERE event_name IN ('view_item', 'add_to_cart', 'purchase')
)
SELECT event_name, COUNT(*) AS n_items, COUNT(DISTINCT item_id) AS n_ids, COUNT(DISTINCT item_name) AS n_names,
  COUNTIF(IFNULL(item_name, '') IN ('', '(not set)')) AS no_name, COUNTIF(IFNULL(item_category, '') IN ('', '(not set)')) AS no_category,
  COUNTIF(price_in_usd IS NULL OR price_in_usd = 0) AS no_price, COUNTIF(quantity IS NULL) AS no_quantity,
  MIN(event_date) AS first_day, MAX(event_date) AS last_day, ROUND(SUM(item_revenue_in_usd)) AS item_revenue_usd
FROM i GROUP BY event_name ORDER BY event_name;
