-- Sales after counting each order once: same visitor and same order number = one order.
WITH p AS (
  SELECT user_pseudo_id, event_timestamp, IF(IFNULL(ecommerce.transaction_id, '') IN ('', '(not set)'), NULL, ecommerce.transaction_id) AS id, IFNULL(ecommerce.purchase_revenue_in_usd, 0) AS revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name = 'purchase'
), o AS (
  SELECT user_pseudo_id, IFNULL(id, CONCAT('no number ', CAST(event_timestamp AS STRING))) AS order_key, id IS NULL AS no_id, MAX(revenue) AS revenue, COUNT(*) AS n FROM p GROUP BY 1, 2, 3
)
SELECT COUNT(*) AS n_orders, COUNTIF(revenue > 0) AS n_orders_with_value, ROUND(SUM(revenue)) AS revenue_usd, ROUND(SUM(revenue) / COUNTIF(revenue > 0), 2) AS average_order_usd,
  COUNTIF(n > 1) AS orders_sent_twice_or_more, COUNTIF(no_id AND revenue > 0) AS no_number_with_value, COUNTIF(no_id AND revenue = 0) AS no_number_no_value FROM o;
