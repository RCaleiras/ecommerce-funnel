-- Alternative to traffic_source: the channel written inside the events of each session (event_params "medium").
WITH e AS (
  SELECT event_name, CONCAT(user_pseudo_id, '-', CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)) AS session,
    (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'medium') AS medium, traffic_source.medium AS first_medium
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
), s AS (
  SELECT session, COUNT(DISTINCT medium) AS n_param, COUNT(DISTINCT IFNULL(first_medium, 'null')) AS n_first, LOGICAL_OR(event_name = 'purchase') AS bought, MIN(medium) AS any_medium FROM e GROUP BY session
)
SELECT CASE WHEN n_param = 0 THEN 'none written' WHEN n_param > 1 THEN 'several' ELSE any_medium END AS session_medium, COUNT(*) AS n_sessions, COUNTIF(bought) AS n_bought, COUNTIF(n_first > 1) AS several_traffic_source
FROM s GROUP BY session_medium ORDER BY n_sessions DESC LIMIT 12;
