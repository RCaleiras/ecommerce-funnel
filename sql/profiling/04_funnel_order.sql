-- Do buyers pass through the earlier steps? By visitor and by session.
WITH e AS (
  SELECT user_pseudo_id AS visitor, event_name,
    CONCAT(user_pseudo_id, '-', CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)) AS session
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name IN ('view_item', 'add_to_cart', 'begin_checkout', 'add_shipping_info', 'add_payment_info', 'purchase')
), k AS (
  SELECT 'visitor' AS grain, visitor AS id, event_name FROM e UNION ALL SELECT 'session', session, event_name FROM e
), f AS (
  SELECT grain, id, LOGICAL_OR(event_name = 'view_item') AS v, LOGICAL_OR(event_name = 'add_to_cart') AS c, LOGICAL_OR(event_name = 'begin_checkout') AS b,
    LOGICAL_OR(event_name = 'add_shipping_info') AS s, LOGICAL_OR(event_name = 'add_payment_info') AS a, LOGICAL_OR(event_name = 'purchase') AS p
  FROM k GROUP BY grain, id
)
SELECT grain, COUNTIF(v) AS viewed, COUNTIF(c) AS cart, COUNTIF(b) AS checkout, COUNTIF(s) AS shipping, COUNTIF(a) AS payment, COUNTIF(p) AS bought,
  COUNTIF(p AND NOT v) AS bought_no_view, COUNTIF(p AND NOT c) AS bought_no_cart, COUNTIF(p AND NOT b) AS bought_no_checkout, COUNTIF(p AND NOT a) AS bought_no_payment,
  COUNTIF(b AND NOT c) AS checkout_no_cart, COUNTIF(b AND NOT s) AS checkout_no_shipping, COUNTIF(s AND NOT b) AS shipping_no_checkout
FROM f GROUP BY grain ORDER BY grain;
