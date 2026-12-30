-- Question 4: how much can the shop pay for a click that brings a new visitor? ASSUMPTION-BASED.
-- It uses every new visitor and not the "Paid search" label, because the channel cannot be trusted (problem 14).
-- It assumes that a visitor from an ad buys as often as any other new visitor.
WITH data_end AS (
  SELECT MAX(event_at) AS last_event_at FROM {{ ref('stg_events') }}
),

new_visitors AS (
  SELECT events.visitor_id, events.session_id, MIN(events.event_at) AS arrived_at
  FROM {{ ref('stg_events') }} AS events
  WHERE events.session_number = 1
  GROUP BY events.visitor_id, events.session_id
),

followed AS (
  SELECT new_visitors.*
  FROM new_visitors CROSS JOIN data_end
  WHERE TIMESTAMP_DIFF(data_end.last_event_at, new_visitors.arrived_at, HOUR) >= 24 * {{ var('cart_follow_up_days') }}
),

orders_per_visitor AS (
  SELECT
    COUNT(DISTINCT followed.visitor_id) AS new_visitors,
    COUNT(DISTINCT IF(orders.session_id = followed.session_id, orders.order_id, NULL)) AS orders_first_visit,
    COUNT(DISTINCT orders.order_id) AS orders_14_days
  FROM followed
  LEFT JOIN {{ ref('fct_orders') }} AS orders
    ON followed.visitor_id = orders.visitor_id
    AND orders.ordered_at >= followed.arrived_at
    AND TIMESTAMP_DIFF(orders.ordered_at, followed.arrived_at, HOUR) < 24 * {{ var('cart_follow_up_days') }}
)

SELECT
  profit.scenario,
  profit.shipping_paid_by,
  orders_per_visitor.*,
  profit.profit_per_order,
  orders_per_visitor.orders_14_days / orders_per_visitor.new_visitors * profit.profit_per_order AS break_even_cost_per_click,
  profit.cost_per_click AS assumed_cost_per_click
FROM orders_per_visitor
CROSS JOIN {{ ref('mart_order_profit') }} AS profit
