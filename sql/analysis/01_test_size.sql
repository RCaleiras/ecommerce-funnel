-- Question 5: how many visitors and days would an A/B test of a cart fix need?
-- Visitor level (a visitor always sees the same version). Outcome: ordered within 14 days of the first cart.
-- Two-sided 5% significance, 80% power: n per group = 7.85 * (p1*(1-p1) + p2*(1-p2)) / (p2-p1)^2
WITH carts AS (
  SELECT visitor_id, MIN(first_cart_at) AS first_cart_at
  FROM `ecommerce_dev.fct_sessions` WHERE is_funnel_period AND has_cart GROUP BY visitor_id
), outcome AS (
  SELECT c.visitor_id, LOGICAL_OR(IFNULL(o.ordered_at >= c.first_cart_at AND TIMESTAMP_DIFF(o.ordered_at, c.first_cart_at, HOUR) < 336, FALSE)) AS bought
  FROM carts AS c LEFT JOIN `ecommerce_dev.fct_orders` AS o USING (visitor_id)
  WHERE c.first_cart_at < TIMESTAMP '2021-01-17' GROUP BY c.visitor_id
), base AS (
  SELECT (SELECT COUNTIF(bought) / COUNT(*) FROM outcome) AS p1, (SELECT COUNT(*) / 67 FROM carts) AS new_cart_visitors_per_day
)
SELECT lift AS relative_lift, ROUND(p1, 4) AS buys_today, ROUND(p1 * (1 + lift), 4) AS buys_with_fix,
  CAST(CEIL(7.85 * (p1 * (1 - p1) + p1 * (1 + lift) * (1 - p1 * (1 + lift))) / POW(p1 * lift, 2)) AS INT64) AS visitors_per_group,
  ROUND(new_cart_visitors_per_day) AS cart_visitors_per_day,
  CAST(CEIL(2 * 7.85 * (p1 * (1 - p1) + p1 * (1 + lift) * (1 - p1 * (1 + lift))) / POW(p1 * lift, 2) / new_cart_visitors_per_day) AS INT64) AS days_to_fill
FROM base, UNNEST([0.05, 0.10, 0.15, 0.20]) AS lift ORDER BY lift;
