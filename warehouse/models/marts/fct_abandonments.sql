-- One row per visit and step where the visit stopped before the next step. Did the visitor order later anyway?
-- Without this, every stop looks like a lost sale.
WITH sessions AS (
  SELECT * FROM {{ ref('fct_sessions') }} WHERE is_funnel_period
),

stops AS (
  SELECT session_id, visitor_id, channel, visit_type, 1 AS step_order, 'Cart' AS stopped_after, first_cart_at AS stopped_at
  FROM sessions WHERE has_cart AND NOT has_checkout AND NOT has_purchase
  UNION ALL
  SELECT session_id, visitor_id, channel, visit_type, 2, 'Checkout', first_checkout_at
  FROM sessions WHERE has_checkout AND NOT has_payment AND NOT has_purchase
  UNION ALL
  SELECT session_id, visitor_id, channel, visit_type, 3, 'Payment details', first_payment_at
  FROM sessions WHERE has_payment AND NOT has_purchase
),

data_end AS (
  SELECT MAX(event_at) AS last_event_at FROM {{ ref('stg_events') }}
),

next_orders AS (
  SELECT stops.session_id, stops.step_order, MIN(orders.ordered_at) AS next_order_at
  FROM stops
  INNER JOIN {{ ref('fct_orders') }} AS orders
    ON stops.visitor_id = orders.visitor_id AND orders.ordered_at > stops.stopped_at
  GROUP BY stops.session_id, stops.step_order
)

SELECT
  CONCAT(stops.session_id, '-', CAST(stops.step_order AS STRING)) AS abandonment_id,
  stops.*,
  next_orders.next_order_at,
  -- Late stops have too few days left in the data to tell, so they are left out of the rate.
  TIMESTAMP_DIFF(data_end.last_event_at, stops.stopped_at, HOUR) >= 24 * {{ var('cart_follow_up_days') }} AS has_full_follow_up,
  IFNULL(TIMESTAMP_DIFF(next_orders.next_order_at, stops.stopped_at, HOUR) < 24 * {{ var('cart_follow_up_days') }}, FALSE) AS ordered_later
FROM stops
CROSS JOIN data_end
LEFT JOIN next_orders USING (session_id, step_order)
