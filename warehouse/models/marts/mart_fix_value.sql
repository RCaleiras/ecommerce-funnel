-- Question 4: what it is worth to stop losing 1 in 10 of the visitors lost at each step. ASSUMPTION-BASED.
-- "1 in 10" is the same yardstick for the three steps, to compare them. It is not a forecast of what a fix achieves.
{% set loss_reduction = 0.10 %}
-- It counts people and not visits: someone who leaves three carts is one lost customer, not three.
WITH lost_visitors AS (
  SELECT
    step_order,
    stopped_after,
    visitor_id,
    -- One stop with 14 days after it, or one stop followed by an order, is enough for the person.
    LOGICAL_OR(has_full_follow_up) AS has_full_follow_up,
    LOGICAL_OR(ordered_later) AS ordered_later
  FROM {{ ref('fct_abandonments') }}
  GROUP BY step_order, stopped_after, visitor_id
),

stops AS (
  SELECT
    step_order,
    stopped_after,
    COUNT(*) AS lost_visitors,
    COUNTIF(ordered_later AND has_full_follow_up) / COUNTIF(has_full_follow_up) AS ordered_later_rate
  FROM lost_visitors
  GROUP BY step_order, stopped_after
),

-- A visit saved at one step can still be lost at the next ones.
onward AS (
  SELECT 1 AS step_order, COUNTIF(has_checkout AND has_purchase) / COUNTIF(has_checkout) AS buys_after_next_step
  FROM {{ ref('fct_sessions') }} WHERE is_funnel_period
  UNION ALL
  SELECT 2, COUNTIF(has_payment AND has_purchase) / COUNTIF(has_payment)
  FROM {{ ref('fct_sessions') }} WHERE is_funnel_period
  UNION ALL
  SELECT 3, 1.0
),

extra_orders AS (
  SELECT
    stops.step_order,
    stops.stopped_after,
    stops.lost_visitors,
    stops.ordered_later_rate,
    onward.buys_after_next_step,
    stops.lost_visitors * (1 - stops.ordered_later_rate) * {{ loss_reduction }} * onward.buys_after_next_step AS extra_orders
  FROM stops
  INNER JOIN onward USING (step_order)
)

SELECT
  extra_orders.*,
  profit.scenario,
  profit.shipping_paid_by,
  extra_orders.extra_orders * profit.order_value AS extra_sales,
  extra_orders.extra_orders * profit.profit_per_order AS extra_profit
FROM extra_orders
CROSS JOIN {{ ref('mart_order_profit') }} AS profit
