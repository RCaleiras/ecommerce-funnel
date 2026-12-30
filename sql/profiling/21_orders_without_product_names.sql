-- On which days do orders come without the names of their products? Those days cannot be used to compare products.
SELECT event_date, COUNT(*) AS purchases, COUNTIF(EXISTS (SELECT 1 FROM UNNEST(items) AS i WHERE i.item_name != '(not set)')) AS with_product_names
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` WHERE event_name = 'purchase' GROUP BY event_date ORDER BY event_date;
