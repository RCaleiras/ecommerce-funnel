-- Value of losing 10% fewer visitors at each step, by cost scenario. ASSUMPTION-BASED.
SELECT CONCAT(scenario, ' | ', shipping_paid_by) AS scenario_key, step_order, stopped_after AS fix, ROUND(extra_orders, 2) AS extra_orders,
  ROUND(extra_sales, 2) AS extra_sales, ROUND(extra_profit, 2) AS extra_profit
FROM `ecommerce_dev.mart_fix_value` ORDER BY scenario_key, step_order
