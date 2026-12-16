-- 02: order_facts view
-- One row per delivered order, with the review outcome,
-- delivery measures, and order totals.
-- Items and reviews are aggregated to the order level
-- BEFORE joining, to avoid double-counting.

-- Decisions:
--   * Bad review = any review on the order scored 3 or under
--   * review_score = lowest score when an order has several reviews
--   * Late = delivered at least 1 calendar day after the estimate
--   * Delivered orders only (status 'delivered' with a delivery date)

DROP VIEW IF EXISTS order_facts;

CREATE VIEW order_facts AS
WITH reviews_per_order AS (
    SELECT order_id,
           MIN(review_score) AS review_score,
           MAX(CASE WHEN review_score <= 3 THEN 1 ELSE 0 END) AS bad_review
    FROM order_reviews
    GROUP BY order_id
),
items_per_order AS (
    SELECT order_id,
           SUM(price)         AS order_total,
           SUM(freight_value) AS freight_total,
           COUNT(*)           AS item_count
    FROM order_items
    GROUP BY order_id
)
SELECT o.order_id,
       o.customer_id,
       o.order_purchase_timestamp,
       julianday(o.order_delivered_customer_date)
         - julianday(o.order_purchase_timestamp) AS days_to_deliver,
       julianday(date(o.order_delivered_customer_date))
         - julianday(date(o.order_estimated_delivery_date)) AS days_late,
       CASE WHEN julianday(date(o.order_delivered_customer_date))
                 - julianday(date(o.order_estimated_delivery_date)) >= 1
            THEN 1 ELSE 0 END AS is_late,
       r.review_score,
       r.bad_review,
       i.order_total,
       i.freight_total,
       i.item_count
FROM orders o
LEFT JOIN reviews_per_order r ON o.order_id = r.order_id
LEFT JOIN items_per_order  i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- Verification: both counts should be equal (no fan-out)
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS distinct_orders
FROM order_facts;