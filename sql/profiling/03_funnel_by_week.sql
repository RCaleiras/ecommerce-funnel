-- Does every step exist in every week? A step that starts late would look like lost sales.
SELECT DATE_TRUNC(PARSE_DATE('%Y%m%d', event_date), ISOWEEK) AS week_start,
  COUNT(DISTINCT IF(event_name = 'view_item', user_pseudo_id, NULL)) AS view_item,
  COUNT(DISTINCT IF(event_name = 'add_to_cart', user_pseudo_id, NULL)) AS add_to_cart,
  COUNT(DISTINCT IF(event_name = 'begin_checkout', user_pseudo_id, NULL)) AS begin_checkout,
  COUNT(DISTINCT IF(event_name = 'add_shipping_info', user_pseudo_id, NULL)) AS add_shipping_info,
  COUNT(DISTINCT IF(event_name = 'add_payment_info', user_pseudo_id, NULL)) AS add_payment_info,
  COUNT(DISTINCT IF(event_name = 'purchase', user_pseudo_id, NULL)) AS purchase,
  COUNTIF(event_name = 'purchase' AND IFNULL(ecommerce.transaction_id, '(not set)') IN ('', '(not set)')) AS purchases_no_number,
  COUNTIF(event_name = 'purchase' AND IFNULL(ecommerce.purchase_revenue_in_usd, 0) = 0) AS purchases_no_value
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` GROUP BY week_start ORDER BY week_start;
