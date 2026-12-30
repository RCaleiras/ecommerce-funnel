-- One row per product: how often its page was seen and how much it sold. From the start of the funnel period to 2021-01-25.
-- Problem 15: from 26 January most orders lost the names of their products, so counting those visits would make every product look worse.
-- Problem 10: the page has no product code, so it is linked by a short list of known renames, then by title, then by address.
-- Problem 13: carts are not here, because "add_to_cart" carries the whole list of the page and not the product chosen.
WITH events AS (
  SELECT * FROM {{ ref('stg_events') }} 
  WHERE event_date BETWEEN DATE '{{ var("funnel_start_date") }}' AND DATE '{{ var("product_end_date") }}'
),

-- From 1 November, because the last sale can be before the funnel period.
order_lines AS (
  SELECT
    order_date,
    {{ product_key('item.item_name') }} AS product_key,
    item.item_name AS product_name,
    item.item_category AS category,
    order_id,
    item.quantity AS units,
    item.item_revenue_in_usd AS revenue
  FROM {{ ref('fct_orders') }}, UNNEST(items) AS item
  WHERE item.item_name != '(not set)' AND order_date <= DATE '{{ var("product_end_date") }}'
),

catalogue AS (
  SELECT
    product_key,
    APPROX_TOP_COUNT(product_name, 1)[OFFSET(0)].value AS product_name,
    -- The shop files the same product under several categories ("New", "Clearance"...), so one "Apparel" is enough.
    LOGICAL_OR(category = 'Apparel') AS is_apparel
  FROM order_lines
  WHERE product_key IS NOT NULL
  GROUP BY product_key
),

aliases AS (
  SELECT {{ product_key('page_name') }} AS page_key, {{ product_key('product_name') }} AS product_key
  FROM {{ ref('product_aliases') }}
),

page_views AS (
  SELECT
    session_id,
    event_date,
    page_title,
    {{ product_key('page_title') }} AS title_key,
    {{ product_key("REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_EXTRACT(page_path, r'([^/]+)/?$'), r'\\.axd', ''), r'%[0-9A-Fa-f]{2}', '')") }} AS address_key,
    page_path LIKE '%/Apparel/%' AS is_apparel_page
  FROM events
  WHERE is_product_page
),

linked_views AS (
  SELECT
    COALESCE(aliases.product_key, by_title.product_key, by_address.product_key, page_views.title_key, page_views.address_key, 'unknown') AS product_key,
    page_views.page_title,
    page_views.is_apparel_page,
    page_views.session_id,
    page_views.event_date
  FROM page_views
  LEFT JOIN aliases ON page_views.title_key = aliases.page_key
  LEFT JOIN catalogue AS by_title ON page_views.title_key = by_title.product_key
  LEFT JOIN catalogue AS by_address ON page_views.address_key = by_address.product_key
),

views AS (
  SELECT
    product_key, ANY_VALUE(page_title) AS page_title, LOGICAL_OR(is_apparel_page) AS is_apparel_page,
    COUNT(*) AS page_views, COUNT(DISTINCT session_id) AS sessions_viewed
  FROM linked_views GROUP BY product_key
),

sales AS (
  SELECT
    product_key,
    COUNT(DISTINCT IF(is_funnel_period, order_id, NULL)) AS orders,
    SUM(IF(is_funnel_period, units, 0)) AS units,
    SUM(IF(is_funnel_period, revenue, 0)) AS revenue,
    MAX(order_date) AS last_sold_on
  FROM (SELECT *, order_date >= DATE '{{ var("funnel_start_date") }}' AS is_funnel_period FROM order_lines)
  GROUP BY product_key
),

-- A product still being seen long after its last sale was probably out of stock.
views_after_last_sale AS (
  SELECT linked_views.product_key, COUNT(DISTINCT linked_views.session_id) AS sessions_viewed_after_last_sale
  FROM linked_views INNER JOIN sales USING (product_key)
  WHERE linked_views.event_date > sales.last_sold_on
  GROUP BY linked_views.product_key
)

SELECT
  product_key,
  COALESCE(catalogue.product_name, views.page_title, product_key) AS product_name,
  -- The category misses clothes filed elsewhere, so the name counts too.
  IF(
    IFNULL(catalogue.is_apparel, FALSE)
    OR IFNULL(views.is_apparel_page, FALSE)
    OR REGEXP_CONTAINS(
      LOWER(COALESCE(catalogue.product_name, views.page_title, product_key)),
      r'\b(tee|t-shirt|shirt|hoodie|sweatshirt|jacket|fleece|vest|hat|beanie|socks?|onesie|joggers?|longsleeve|scarf)\b'
    ),
    'apparel', 'other_products'
  ) AS product_group,
  IFNULL(views.page_views, 0) AS page_views,
  IFNULL(views.sessions_viewed, 0) AS sessions_viewed,
  IFNULL(sales.orders, 0) AS orders,
  IFNULL(sales.units, 0) AS units,
  IFNULL(sales.revenue, 0) AS revenue,
  sales.last_sold_on,
  IFNULL(views_after_last_sale.sessions_viewed_after_last_sale, 0) AS sessions_viewed_after_last_sale
FROM catalogue
FULL OUTER JOIN views USING (product_key)
LEFT JOIN sales USING (product_key)
LEFT JOIN views_after_last_sale USING (product_key)
