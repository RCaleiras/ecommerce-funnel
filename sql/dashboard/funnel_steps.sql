-- One row per visit type and step. "followed" are the lost visits with 14 days of data after them.
WITH funnel AS (
  SELECT segment AS visit_type, step.* FROM `ecommerce_dev.mart_funnel`, UNNEST([
    STRUCT(1 AS step_order, 'Cart' AS step, cart_sessions AS visits, stopped_at_cart AS lost),
    (2, 'Checkout', checkout_sessions, stopped_at_checkout),
    (3, 'Payment details', payment_sessions, stopped_at_payment),
    (4, 'Purchase', purchase_sessions, NULL)]) AS step
  WHERE segment_type = 'Visit type'
), later AS (
  SELECT visit_type, step_order, COUNT(*) AS followed, COUNTIF(ordered_later) AS ordered_later
  FROM `ecommerce_dev.fct_abandonments` WHERE has_full_follow_up GROUP BY visit_type, step_order
)
SELECT funnel.*, followed, ordered_later FROM funnel LEFT JOIN later USING (visit_type, step_order) ORDER BY visit_type, step_order
