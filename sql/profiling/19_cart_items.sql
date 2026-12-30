-- How many products does one "add to cart" carry? One would be the product chosen; twelve is the list of the page.
SELECT ARRAY_LENGTH(items) AS n_products, COUNT(*) AS n_events, ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name = 'add_to_cart' AND _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
GROUP BY n_products ORDER BY n_events DESC;
