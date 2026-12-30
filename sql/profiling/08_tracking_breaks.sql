-- The days when a step starts being recorded, or when order numbers are missing.
SELECT event_date, COUNTIF(event_name = 'view_item') AS view_item, COUNTIF(event_name = 'add_to_cart') AS add_to_cart, COUNTIF(event_name = 'purchase') AS purchase,
  COUNTIF(event_name = 'purchase' AND IFNULL(ecommerce.transaction_id, '(not set)') IN ('', '(not set)')) AS no_number
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20201126' OR _TABLE_SUFFIX >= '20210122'
GROUP BY event_date ORDER BY event_date;
