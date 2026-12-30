-- The funnel of sessions that saw a product, only over days when every step is recorded (2020-11-26 to 2021-01-31).
-- A session counts in a step only if it also reached the steps before it.
WITH e AS (
  SELECT device.category AS device, event_name,
    CONCAT(user_pseudo_id, '-', CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)) AS session
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
    AND event_name IN ('view_item', 'add_to_cart', 'begin_checkout', 'add_payment_info', 'purchase')
), f AS (
  SELECT session, ANY_VALUE(device) AS device, LOGICAL_OR(event_name = 'view_item') AS v, LOGICAL_OR(event_name = 'add_to_cart') AS c, LOGICAL_OR(event_name = 'begin_checkout') AS b,
    LOGICAL_OR(event_name = 'add_payment_info') AS a, LOGICAL_OR(event_name = 'purchase') AS p FROM e GROUP BY session
)
SELECT IFNULL(device, 'ALL') AS device, COUNTIF(v) AS viewed, COUNTIF(v AND c) AS cart, COUNTIF(v AND c AND b) AS checkout, COUNTIF(v AND c AND b AND a) AS payment, COUNTIF(v AND c AND b AND a AND p) AS bought,
  COUNTIF(p) AS bought_any_path, COUNTIF(p AND NOT c) AS bought_no_cart, COUNTIF(b AND NOT c) AS checkout_no_cart, COUNTIF(b) AS checkout_any
FROM f GROUP BY ROLLUP(device) ORDER BY viewed DESC;
