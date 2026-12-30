-- Questions 1 and 2: how many visits recorded each step, in total and by segment. Funnel period only.
-- Only the visit type is a sound segment. Channel and device are here to show that they make no difference (problems 12 and 14).
-- One row per segment type and segment, ready for the dashboard.
WITH sessions AS (
  SELECT * FROM {{ ref('fct_sessions') }} WHERE is_funnel_period
),

segments AS (
  SELECT 'All' AS segment_type, 'All visits' AS segment, * FROM sessions
  UNION ALL SELECT 'Visit type', visit_type, * FROM sessions
  UNION ALL SELECT 'Channel', channel, * FROM sessions
  UNION ALL SELECT 'Device', device, * FROM sessions
)

SELECT
  segment_type,
  segment,
  COUNT(*) AS sessions,
  COUNTIF(has_cart) AS cart_sessions,
  COUNTIF(has_checkout) AS checkout_sessions,
  COUNTIF(has_payment) AS payment_sessions,
  COUNTIF(has_purchase) AS purchase_sessions,
  COUNTIF(has_cart AND NOT has_checkout) AS stopped_at_cart,
  COUNTIF(has_checkout AND NOT has_payment) AS stopped_at_checkout,
  COUNTIF(has_payment AND NOT has_purchase) AS stopped_at_payment
FROM segments
GROUP BY segment_type, segment
