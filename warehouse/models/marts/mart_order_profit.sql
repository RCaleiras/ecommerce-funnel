-- Question 4: what an average order leaves after the ASSUMED costs, before advertising. ASSUMPTION-BASED, not shop figures.
-- One row per scenario and per answer to "who pays for shipping?", which the data does not say.
-- Pessimistic = low margin with high costs. Optimistic = high margin with low costs.
WITH scenarios AS (
  SELECT 'Pessimistic' AS scenario, 'low' AS margin_level, 'high' AS cost_level
  UNION ALL SELECT 'Central', 'central', 'central'
  UNION ALL SELECT 'Optimistic', 'high', 'low'
),

shipping_payers AS (
  SELECT 'Customer' AS shipping_paid_by, 0 AS shop_share UNION ALL SELECT 'Shop', 1
),

average_order AS (
  SELECT AVG(revenue) AS order_value
  FROM {{ ref('fct_orders') }}
  WHERE has_value AND order_date >= DATE '{{ var("funnel_start_date") }}'
),

product_mix AS (
  SELECT SUM(IF(product_group = 'apparel', revenue, 0)) / SUM(revenue) AS apparel_share
  FROM {{ ref('fct_product_performance') }}
),

margins AS (
  SELECT
    value_level,
    MAX(IF(applies_to = 'apparel', value, NULL)) AS apparel_margin,
    MAX(IF(applies_to = 'other_products', value, NULL)) AS other_margin
  FROM {{ ref('assumptions') }}
  WHERE assumption = 'gross_margin_rate'
  GROUP BY value_level
),

-- The United States costs are used for every order: 99% of the orders with a delivery method chose a domestic one (problem 11).
costs AS (
  SELECT
    value_level,
    MAX(IF(assumption = 'shipping_cost' AND applies_to = 'united_states', value, NULL)) AS shipping_cost,
    MAX(IF(assumption = 'payment_fee_rate' AND applies_to = 'united_states', value, NULL)) AS payment_fee_rate,
    MAX(IF(assumption = 'payment_fee_fixed', value, NULL)) AS payment_fee_fixed,
    MAX(IF(assumption = 'return_rate', value, NULL)) AS return_rate,
    MAX(IF(assumption = 'paid_search_cost_per_click', value, NULL)) AS cost_per_click
  FROM {{ ref('assumptions') }}
  GROUP BY value_level
),

inputs AS (
  SELECT
    scenarios.scenario,
    shipping_payers.shipping_paid_by,
    average_order.order_value,
    CAST(margins.apparel_margin AS FLOAT64) * product_mix.apparel_share
      + CAST(margins.other_margin AS FLOAT64) * (1 - product_mix.apparel_share) AS margin_rate,
    CAST(costs.return_rate AS FLOAT64) AS return_rate,
    CAST(costs.shipping_cost AS FLOAT64) * shipping_payers.shop_share AS shipping_cost,
    CAST(costs.payment_fee_rate AS FLOAT64) AS payment_fee_rate,
    CAST(costs.payment_fee_fixed AS FLOAT64) AS payment_fee_fixed,
    CAST(costs.cost_per_click AS FLOAT64) AS cost_per_click
  FROM scenarios
  INNER JOIN margins ON scenarios.margin_level = margins.value_level
  INNER JOIN costs ON scenarios.cost_level = costs.value_level
  CROSS JOIN shipping_payers
  CROSS JOIN average_order
  CROSS JOIN product_mix
)

SELECT
  *,
  -- A return undoes the margin; shipping and the payment fee are spent anyway.
  order_value * margin_rate * (1 - return_rate) - shipping_cost - order_value * payment_fee_rate - payment_fee_fixed AS profit_per_order
FROM inputs
