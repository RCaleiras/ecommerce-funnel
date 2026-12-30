-- One row per visit (session), all 92 days. Funnel questions must keep only is_funnel_period (problem 1).
-- A step is TRUE if the visit recorded it, whatever the other steps (problem 3).
SELECT
  session_id,
  ANY_VALUE(visitor_id) AS visitor_id,
  MIN(event_date) AS session_date,
  MIN(event_date) >= DATE '{{ var("funnel_start_date") }}' AS is_funnel_period,
  ANY_VALUE(channel) AS channel,
  ANY_VALUE(device) AS device,
  IF(MIN(session_number) = 1, 'First visit', 'Returning') AS visit_type,
  LOGICAL_OR(is_product_page) AS has_product_page,
  LOGICAL_OR(event_name = 'add_to_cart') AS has_cart,
  -- Problem 4: shipping and checkout are recorded together, so they are one step.
  LOGICAL_OR(event_name = 'begin_checkout') AS has_checkout,
  LOGICAL_OR(event_name = 'add_payment_info') AS has_payment,
  LOGICAL_OR(event_name = 'purchase') AS has_purchase,
  MIN(IF(event_name = 'add_to_cart', event_at, NULL)) AS first_cart_at,
  MIN(IF(event_name = 'begin_checkout', event_at, NULL)) AS first_checkout_at,
  MIN(IF(event_name = 'add_payment_info', event_at, NULL)) AS first_payment_at
FROM {{ ref('stg_events') }}
GROUP BY session_id
