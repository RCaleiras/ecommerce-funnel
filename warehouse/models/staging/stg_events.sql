-- One row per event, all 92 days. Only cleans and names things: nothing is filtered out here.
-- A table and not a view, so that the models after it do not read the source again.
WITH source AS (
  SELECT * FROM {{ source('ga4', 'events') }}
),

renamed AS (
  SELECT
    PARSE_DATE('%Y%m%d', event_date) AS event_date,
    TIMESTAMP_MICROS(event_timestamp) AS event_at,
    event_name,
    user_pseudo_id AS visitor_id,
    CONCAT(user_pseudo_id, '-', CAST({{ event_param('ga_session_id', 'int_value') }} AS STRING)) AS session_id,
    {{ event_param('ga_session_number', 'int_value') }} AS session_number,
    device.category AS device,
    traffic_source.medium AS medium,
    traffic_source.source AS traffic_source,
    {{ event_param('page_title') }} AS page_title,
    REGEXP_EXTRACT({{ event_param('page_location') }}, r'^https?://[^/]+(/[^?#]*)') AS page_path,
    ecommerce.transaction_id AS transaction_id,
    ecommerce.purchase_revenue_in_usd AS revenue,
    TRIM({{ event_param('shipping_tier') }}) AS shipping_method,
    items
  FROM source
)

SELECT
  event_date,
  event_at,
  event_name,
  visitor_id,
  session_id,
  session_number,
  device,
  -- Problem 5: the channel is constant inside a session. Problem 14: even so, it cannot be trusted.
  CASE
    WHEN traffic_source = 'shop.googlemerchandisestore.com' THEN 'Own site (tracking fault)'
    WHEN medium = 'organic' THEN 'Organic search'
    WHEN medium = 'cpc' THEN 'Paid search'
    WHEN medium = 'referral' THEN 'Other sites'
    WHEN medium = '(none)' THEN 'Direct'
    WHEN medium = '(data deleted)' THEN 'Unknown (deleted)'
    ELSE 'Unknown (masked)'
  END AS channel,
  -- Problem 2: "view_item" also fires on category pages, always with a list of products.
  event_name = 'view_item' AND ARRAY_LENGTH(items) = 0 AS is_product_page,
  page_title,
  page_path,
  -- Problem 8: an order number can be missing or a placeholder.
  IF(event_name = 'purchase', NULLIF(NULLIF(transaction_id, ''), '(not set)'), NULL) AS order_number,
  IF(event_name = 'purchase', IFNULL(revenue, 0), NULL) AS revenue,
  IF(event_name = 'purchase', shipping_method, NULL) AS shipping_method,
  items
FROM renamed
