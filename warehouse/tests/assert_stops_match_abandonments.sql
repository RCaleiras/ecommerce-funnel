-- The funnel and the follow-up table count the visits lost at each step separately, so they must agree.
WITH funnel AS (
  SELECT step.*
  FROM {{ ref('mart_funnel') }}, UNNEST([
    STRUCT(1 AS step_order, stopped_at_cart AS stops),
    (2, stopped_at_checkout),
    (3, stopped_at_payment)
  ]) AS step
  WHERE segment_type = 'All'
),

followed AS (
  SELECT step_order, COUNT(*) AS stops FROM {{ ref('fct_abandonments') }} GROUP BY step_order
)

SELECT step_order, funnel.stops AS in_funnel, followed.stops AS in_abandonments
FROM funnel
FULL OUTER JOIN followed USING (step_order)
WHERE IFNULL(funnel.stops, -1) != IFNULL(followed.stops, -1)
