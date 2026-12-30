-- Every value is positive, and a share of sales is below 1 (catches 33.4 typed instead of 0.334).
SELECT assumption, applies_to, value_level, value
FROM {{ ref('assumptions') }}
WHERE value <= 0
  OR (unit = 'share_of_sales' AND value >= 1)
