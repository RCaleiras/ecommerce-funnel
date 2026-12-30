-- One row per cost scenario and shipping payer. ASSUMPTION-BASED.
SELECT CONCAT(scenario, ' | ', shipping_paid_by) AS scenario_key, scenario, CASE scenario WHEN 'Pessimistic' THEN 1 WHEN 'Central' THEN 2 ELSE 3 END AS scenario_order,
  shipping_paid_by, ROUND(profit_per_order, 4) AS profit_per_order, ROUND(break_even_cost_per_click, 4) AS break_even_cost_per_click, assumed_cost_per_click
FROM `ecommerce_dev.mart_click_break_even` ORDER BY scenario_order, shipping_paid_by
