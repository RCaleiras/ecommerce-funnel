-- Purchases: which have no order number or no value, and what kind of repetition is it?
WITH p AS (
  SELECT event_date, event_timestamp, user_pseudo_id, ecommerce.transaction_id AS id,
    IFNULL(ecommerce.purchase_revenue_in_usd, 0) AS revenue,
    ecommerce.transaction_id IS NULL OR ecommerce.transaction_id IN ('', '(not set)') AS no_id
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name = 'purchase'
), ids AS (
  SELECT id, COUNT(*) AS n, COUNT(DISTINCT user_pseudo_id) AS n_users, COUNT(DISTINCT revenue) AS n_values,
    SUM(revenue) AS total, MAX(revenue) AS largest
  FROM p WHERE NOT no_id GROUP BY id
)
SELECT 'all' AS what, COUNT(*) AS n_events, COUNT(DISTINCT user_pseudo_id) AS n_visitors, ROUND(SUM(revenue)) AS revenue_usd FROM p
UNION ALL SELECT 'no order number', COUNT(*), COUNT(DISTINCT user_pseudo_id), ROUND(SUM(revenue)) FROM p WHERE no_id
UNION ALL SELECT 'no value', COUNT(*), COUNT(DISTINCT user_pseudo_id), ROUND(SUM(revenue)) FROM p WHERE revenue = 0
UNION ALL SELECT 'no number and no value', COUNT(*), COUNT(DISTINCT user_pseudo_id), 0 FROM p WHERE no_id AND revenue = 0
UNION ALL SELECT 'extra rows of a repeated number', SUM(n - 1), NULL, ROUND(SUM(total - largest)) FROM ids WHERE n > 1
UNION ALL SELECT 'numbers used by 2+ visitors', COUNT(*), SUM(n_users), ROUND(SUM(total)) FROM ids WHERE n_users > 1
UNION ALL SELECT 'repeated numbers with different values', COUNT(*), NULL, ROUND(SUM(total)) FROM ids WHERE n_values > 1;
