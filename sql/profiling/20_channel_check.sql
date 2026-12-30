-- Does the channel match other traces of where the visit came from? An ad click leaves a "gclid", and a search leaves google.* as the previous page.
-- Also: are the differences between channels only a matter of how many returning visitors each one has?
WITH e AS (
  SELECT traffic_source.medium AS medium, traffic_source.source AS source, event_name,
    CONCAT(user_pseudo_id, '-', CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)) AS session,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_number') AS session_number,
    EXISTS (SELECT 1 FROM UNNEST(event_params) WHERE key = 'gclid') AS has_gclid,
    (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'medium') AS event_medium,
    REGEXP_EXTRACT((SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'page_referrer'), r'https?://([^/]+)') AS previous_site
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
), s AS (
  SELECT session, ANY_VALUE(IF(source = 'shop.googlemerchandisestore.com', 'own site', medium)) AS channel, MIN(session_number) = 1 AS is_first, LOGICAL_OR(has_gclid) AS ad_click,
    LOGICAL_OR(event_medium = 'cpc') AS event_cpc, LOGICAL_OR(event_medium = 'organic') AS event_organic, LOGICAL_OR(event_medium = 'referral') AS event_referral,
    LOGICAL_OR(REGEXP_CONTAINS(previous_site, r'(^|\.)google\.')) AS from_google, LOGICAL_OR(event_name = 'purchase') AS bought
  FROM e GROUP BY session
)
SELECT channel, COUNT(*) AS n_sessions, ROUND(100 * COUNTIF(ad_click) / COUNT(*), 1) AS pct_ad_click, ROUND(100 * COUNTIF(event_cpc) / COUNT(*), 1) AS pct_event_cpc,
  ROUND(100 * COUNTIF(event_organic) / COUNT(*), 1) AS pct_event_organic, ROUND(100 * COUNTIF(from_google) / COUNT(*), 1) AS pct_from_google, ROUND(100 * COUNTIF(NOT is_first) / COUNT(*), 1) AS pct_returning,
  ROUND(100 * COUNTIF(is_first AND bought) / COUNTIF(is_first), 2) AS pct_buy_first_visit, ROUND(100 * COUNTIF(NOT is_first AND bought) / COUNTIF(NOT is_first), 2) AS pct_buy_returning
FROM s GROUP BY channel ORDER BY n_sessions DESC;
