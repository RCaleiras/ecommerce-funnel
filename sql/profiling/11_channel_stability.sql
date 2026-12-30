-- traffic_source should hold the first channel of a visitor, so one value each. Does it?
WITH u AS (
  SELECT user_pseudo_id, COUNT(DISTINCT IFNULL(traffic_source.medium, 'null')) AS n_mediums, STRING_AGG(DISTINCT IFNULL(traffic_source.medium, 'null'), ' + ' ORDER BY IFNULL(traffic_source.medium, 'null')) AS mediums,
    LOGICAL_OR(event_name = 'purchase') AS bought
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` GROUP BY user_pseudo_id
)
SELECT IF(n_mediums = 1, 'one channel', mediums) AS channels, COUNT(*) AS n_visitors, COUNTIF(bought) AS n_buyers FROM u GROUP BY channels ORDER BY n_visitors DESC LIMIT 12;
