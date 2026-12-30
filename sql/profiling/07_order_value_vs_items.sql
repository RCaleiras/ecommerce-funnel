-- Does the value of a purchase match the sum of its products?
WITH p AS (
  SELECT IFNULL(ecommerce.purchase_revenue_in_usd, 0) AS revenue, (SELECT IFNULL(SUM(item_revenue_in_usd), 0) FROM UNNEST(items)) AS items_revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name = 'purchase'
)
SELECT CASE WHEN revenue = 0 AND items_revenue = 0 THEN 'both zero' WHEN revenue = 0 THEN 'only items have value' WHEN items_revenue = 0 THEN 'only the order has value'
    WHEN ABS(revenue - items_revenue) <= 1 THEN 'match (within 1 dollar)' WHEN revenue > items_revenue THEN 'order larger' ELSE 'items larger' END AS result,
  COUNT(*) AS n_purchases, ROUND(SUM(revenue)) AS order_usd, ROUND(SUM(items_revenue)) AS items_usd
FROM p GROUP BY result ORDER BY n_purchases DESC;
