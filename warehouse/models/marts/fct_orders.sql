-- One row per order. Problem 7: the same visitor and the same order number is one order, however many times it was sent.
-- Purchases with no order number count one by one.
WITH purchases AS (
  SELECT
    *,
    CONCAT(visitor_id, '-', IFNULL(order_number, CONCAT('no number ', CAST(UNIX_MICROS(event_at) AS STRING)))) AS order_id
  FROM {{ ref('stg_events') }}
  WHERE event_name = 'purchase'
)

SELECT
  order_id,
  order_number,
  visitor_id,
  session_id,
  event_date AS order_date,
  -- The first time it was sent, even when the row kept (highest value) is a later one.
  MIN(event_at) OVER (PARTITION BY order_id) AS ordered_at,
  revenue,
  revenue > 0 AS has_value,
  shipping_method,
  items
FROM purchases
QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY revenue DESC, event_at) = 1
