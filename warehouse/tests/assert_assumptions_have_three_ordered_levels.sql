-- Each assumption and scope has exactly one low, one central and one high value, in one unit and in that order.
SELECT assumption, applies_to
FROM {{ ref('assumptions') }}
GROUP BY assumption, applies_to
HAVING COUNT(*) != 3
  OR COUNT(DISTINCT value_level) != 3
  OR COUNT(DISTINCT unit) != 1
  OR MAX(IF(value_level = 'low', value, NULL)) > MAX(IF(value_level = 'central', value, NULL))
  OR MAX(IF(value_level = 'central', value, NULL)) > MAX(IF(value_level = 'high', value, NULL))
