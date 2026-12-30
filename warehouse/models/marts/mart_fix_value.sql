-- Question 4: what it is worth to stop losing 1 in 10 of the visits lost at each step. ASSUMPTION-BASED.
-- "1 in 10" is the same yardstick for the three steps, to compare them. It is not a forecast of what a fix achieves.
{% set loss_reduction = 0.10 %}
WITH later AS (
  SELECT step_order, stopped_after, COUNTIF(ordered_later) / COUNT(*) AS ordered_later_rate
  FROM {{ ref('fct_abandonments') }}
  WHERE has_full_follow_up
  GROUP BY step_order, stopped_after
),

stops AS (
  SELECT step_order, COUNT(*) AS lost_sessions FROM {{ ref('fct_abandonments') }} GROUP BY step_order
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
    later.stopped_after,
    stops.lost_sessions,
    later.ordered_later_rate,
    onward.buys_after_next_step,
    stops.lost_sessions * (1 - later.ordered_later_rate) * {{ loss_reduction }} * onward.buys_after_next_step AS extra_orders
  FROM stops
  INNER JOIN later USING (step_order)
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
