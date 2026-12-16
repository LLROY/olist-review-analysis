-- Finding 1 / Chart 1: bad-review rate, late vs. on-time orders
-- Result: late 73.3% (n=6,381), on time 17.4% (n=89,443)

SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS status,
       COUNT(*) AS num_orders,
       ROUND(AVG(bad_review) * 100, 1) AS bad_review_pct
FROM order_facts
WHERE review_score IS NOT NULL
GROUP BY is_late
ORDER BY is_late;

-- Finding 2 / Chart 2: bad-review rate by delivery time, on-time orders only
-- Result: 13.8% (<7 days) rising to 28.8% (21+ days)
SELECT
    CASE
        WHEN days_to_deliver < 7  THEN '1: under 7 days'
        WHEN days_to_deliver < 14 THEN '2: 7-13 days'
        WHEN days_to_deliver < 21 THEN '3: 14-20 days'
        ELSE '4: 21+ days'
    END AS delivery_bucket,
    COUNT(*) AS num_orders,
    SUM(bad_review) AS bad_reviews,
    ROUND(AVG(bad_review) * 100, 1) AS bad_review_pct
FROM order_facts
WHERE is_late = 0
  AND review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- Finding 3 / Chart 3: share of all bad reviews, late vs. on-time
-- Result: on time 76.9% (15,553), late 23.1% (4,677)
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS status,
       SUM(bad_review) AS bad_reviews,
       ROUND(100.0 * SUM(bad_review) / SUM(SUM(bad_review)) OVER (), 1) AS share_pct
FROM order_facts
WHERE review_score IS NOT NULL
GROUP BY is_late
ORDER BY is_late;