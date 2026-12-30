-- Question 4: which assumption moves the profit of an average order the most? One changes at a time, the rest stay central.
WITH base AS (
  SELECT order_value, margin_rate, return_rate, payment_fee_rate, payment_fee_fixed,
    shipping_cost AS shipping
  FROM `ecommerce_dev.mart_order_profit` WHERE scenario = 'Central' AND shipping_paid_by = 'Shop'
), extremes AS (
  SELECT MIN(margin_rate) AS margin_low, MAX(margin_rate) AS margin_high, MIN(return_rate) AS returns_low, MAX(return_rate) AS returns_high,
    MIN(IF(shipping_paid_by = 'Shop', shipping_cost, NULL)) AS shipping_low, MAX(shipping_cost) AS shipping_high FROM `ecommerce_dev.mart_order_profit`
), cases AS (
  SELECT 'margin' AS changed, 'low' AS level, order_value * margin_low * (1 - return_rate) - shipping AS p, b.* FROM base AS b, extremes
  UNION ALL SELECT 'margin', 'high', order_value * margin_high * (1 - return_rate) - shipping, b.* FROM base AS b, extremes
  UNION ALL SELECT 'returns', 'low', order_value * margin_rate * (1 - returns_low) - shipping, b.* FROM base AS b, extremes
  UNION ALL SELECT 'returns', 'high', order_value * margin_rate * (1 - returns_high) - shipping, b.* FROM base AS b, extremes
  UNION ALL SELECT 'shipping cost', 'low', order_value * margin_rate * (1 - return_rate) - shipping_low, b.* FROM base AS b, extremes
  UNION ALL SELECT 'shipping cost', 'high', order_value * margin_rate * (1 - return_rate) - shipping_high, b.* FROM base AS b, extremes
  UNION ALL SELECT 'who pays shipping', 'customer', order_value * margin_rate * (1 - return_rate), b.* FROM base AS b
  UNION ALL SELECT 'nothing (central)', '-', order_value * margin_rate * (1 - return_rate) - shipping, b.* FROM base AS b
)
SELECT changed, level, ROUND(p - order_value * payment_fee_rate - payment_fee_fixed, 2) AS profit_per_order FROM cases ORDER BY changed, profit_per_order;
