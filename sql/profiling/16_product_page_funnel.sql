-- The funnel with the first step fixed: a product page is a "view_item" with an empty product list (check 14).
-- Sessions from 2020-11-26 on; a session counts in a step if it recorded it, whatever the other steps.
WITH e AS (
  SELECT event_name, ARRAY_LENGTH(items) AS n_items, CONCAT(user_pseudo_id, '-', CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)) AS session
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
), f AS (
  SELECT session, LOGICAL_OR(event_name = 'view_item' AND n_items > 0) AS l, LOGICAL_OR(event_name = 'view_item' AND n_items = 0) AS v, LOGICAL_OR(event_name = 'add_to_cart') AS c,
    LOGICAL_OR(event_name = 'begin_checkout') AS b, LOGICAL_OR(event_name = 'add_payment_info') AS a, LOGICAL_OR(event_name = 'purchase') AS p FROM e GROUP BY session
)
SELECT COUNT(*) AS sessions, COUNTIF(l OR v) AS any_view_item, COUNTIF(v) AS product_page, COUNTIF(c) AS cart, COUNTIF(b) AS checkout, COUNTIF(a) AS payment, COUNTIF(p) AS bought,
  COUNTIF(c AND NOT v) AS cart_no_product_page, COUNTIF(p AND NOT v) AS bought_no_product_page, COUNTIF(c AND NOT b) AS cart_no_checkout, COUNTIF(b AND NOT a) AS checkout_no_payment, COUNTIF(a AND NOT p) AS payment_no_purchase
FROM f;
