-- Every way of splitting the funnel must add up to the total.
SELECT segment_type, SUM(sessions) AS sessions, SUM(purchase_sessions) AS purchase_sessions
FROM {{ ref('mart_funnel') }}
GROUP BY segment_type
HAVING sessions != (SELECT sessions FROM {{ ref('mart_funnel') }} WHERE segment_type = 'All')
  OR purchase_sessions != (SELECT purchase_sessions FROM {{ ref('mart_funnel') }} WHERE segment_type = 'All')
