-- Products seen in 100 visits or more. The typical rate is the median of products with 300 visits and a sale: 5.3 orders per 100 visits.
SELECT product_name, IF(product_group = 'apparel', 'Clothing', 'Other products') AS product_group, sessions_viewed AS visits, orders, ROUND(revenue, 2) AS sales, last_sold_on,
  sessions_viewed_after_last_sale AS visits_after_last_sale,
  CASE WHEN last_sold_on IS NULL THEN 'No sale linked'
    WHEN last_sold_on < '2021-01-15' AND sessions_viewed_after_last_sale >= 150 THEN 'Stopped selling'
    WHEN sessions_viewed >= 300 AND orders / sessions_viewed <= 0.033 THEN 'Seen a lot, bought little'
    ELSE 'Other' END AS status
FROM `ecommerce_dev.fct_product_performance` WHERE sessions_viewed >= 100 ORDER BY visits DESC
