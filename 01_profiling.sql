-- 01: Data profiling
-- Purpose: understand each table's grain, date range,
-- nulls, and duplicates before any analysis.

-- Columns and types
PRAGMA table_info(orders);
PRAGMA table_info(order_items);
PRAGMA table_info(order_reviews);

-- Orders: is order_id unique? (one row = one order)
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS distinct_orders
FROM orders;

-- Orders: date range
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- Orders: missing delivery dates
SELECT SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END)
       AS missing_delivery_date
FROM orders;

-- Orders: status distribution
SELECT order_status, COUNT(*) AS num_orders
FROM orders
GROUP BY order_status
ORDER BY 2 DESC;

-- Order items: one row = one item within an order
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS distinct_orders
FROM order_items;

-- Reviews: how many orders have more than one review? (result: 547)
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
    SELECT order_id
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS dup_orders;

-- Reviews: are review_ids shared across several orders
-- identical in every column? (result: 789 reviews, all identical)
WITH review_check AS (
    SELECT review_id,
           COUNT(DISTINCT order_id) AS num_orders,
           COUNT(DISTINCT review_score) AS distinct_scores,
           COUNT(DISTINCT COALESCE(review_comment_message, '')) AS distinct_messages,
           COUNT(DISTINCT COALESCE(review_comment_title, '')) AS distinct_titles,
           COUNT(DISTINCT COALESCE(review_creation_date, '')) AS distinct_date,
           COUNT(DISTINCT COALESCE(review_answer_timestamp, '')) AS distinct_timestamp
    FROM order_reviews
    GROUP BY review_id
    HAVING COUNT(DISTINCT order_id) > 1
)
SELECT
    CASE
        WHEN distinct_scores = 1
         AND distinct_messages = 1
         AND distinct_titles = 1
         AND distinct_date = 1
         AND distinct_timestamp = 1
        THEN 'identical'
        ELSE 'different'
    END AS status,
    COUNT(*) AS num_reviews
FROM review_check
GROUP BY 1;