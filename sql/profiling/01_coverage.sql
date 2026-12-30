-- Is every day there, and are visitor, session and time always filled? Are there repeated events?
WITH e AS (
  SELECT event_date, event_name, event_timestamp, user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS session_id
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
), g AS (
  SELECT COUNT(*) AS n FROM e GROUP BY user_pseudo_id, event_timestamp, event_name
)
SELECT COUNT(*) AS n_events, COUNT(DISTINCT event_date) AS n_days, COUNT(DISTINCT user_pseudo_id) AS n_visitors,
  COUNT(DISTINCT CONCAT(user_pseudo_id, '-', CAST(session_id AS STRING))) AS n_sessions,
  COUNTIF(user_pseudo_id IS NULL) AS no_visitor, COUNTIF(session_id IS NULL) AS no_session,
  (SELECT IFNULL(SUM(n - 1), 0) FROM g WHERE n > 1) AS repeated_same_visitor_time_name
FROM e;
