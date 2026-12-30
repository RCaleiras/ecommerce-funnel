-- From 2020-11-26 on, is every step recorded every day?
WITH d AS (
  SELECT event_date, COUNTIF(event_name = 'view_item') AS v, COUNTIF(event_name = 'add_to_cart') AS c, COUNTIF(event_name = 'begin_checkout') AS b, COUNTIF(event_name = 'add_payment_info') AS a, COUNTIF(event_name = 'purchase') AS p
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131' GROUP BY event_date
)
SELECT COUNT(*) AS n_days, MIN(v) AS min_view, MIN(c) AS min_cart, MIN(b) AS min_checkout, MIN(a) AS min_payment, MIN(p) AS min_purchase, ROUND(MIN(c / v), 3) AS lowest_cart_per_view, ROUND(MAX(c / v), 3) AS highest_cart_per_view FROM d;
