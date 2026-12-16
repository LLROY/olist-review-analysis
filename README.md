# What drives bad reviews at Olist?

## Question
What drives bad customer reviews on Olist orders, and what should the company fix first?

## Answer
Late delivery is the strongest factor measured. Late orders received a bad review 73.3% of the time, compared with 17.4% for on-time orders, about four times as often. However, late orders are only about 7% of reviewed orders, so **76.9% of bad reviews come from orders delivered on time.** Reducing late deliveries would help, but most bad reviews would remain, and their causes have not yet been identified.

## Data and definitions
- **Source:** Olist Brazilian E-Commerce Public Dataset (Kaggle), orders placed September 2016 to August 2018.
- **Scope:** 99,441 orders in total. The analysis covers the 95,824 delivered orders that have a review (89,443 on time, 6,381 late).
- **Bad review:** a score of 3 or under on the 1–5 scale. A 3 was treated as negative because it falls short of a satisfied rating. The stricter definition (2 or under) was not tested.
- **Late:** delivered at least one calendar day after the estimated delivery date.
- **Grain:** one row per order. Item prices and reviews were aggregated to the order level before joining, to avoid double-counting.

### Findings

### 1. Late orders get bad reviews about 4x as often
73.3% of late orders received a bad review, compared with 17.4% of on-time orders.

![Late orders get bad reviews about 4x as often](chart1_late_vs_ontime.png)

### 2. Among on-time orders, slower delivery is associated with more bad reviews
The bad-review rate rises steadily from 13.8% for deliveries under 7 days to 28.8% for deliveries of 21 days or more. Speed appears to matter even when the promised date is met.

![Even when on time, slower deliveries get more bad reviews](chart2_delivery_time_ontime.png)

### 3. Most bad reviews come from on-time orders
15,553 of 20,230 bad reviews (76.9%) came from orders delivered on time. Eliminating late deliveries entirely would still leave more than three-quarters of bad reviews.

![Most bad reviews come from orders that arrived on time](chart3_share_of_bad_reviews.png)

### Caveats
- These are associations, not proven causes. Lateness and slow delivery may share underlying causes, such as distance or product size.
- The bad-review definition includes scores of 3. Results at 2 or under were not checked.
- 547 orders had multiple reviews; the lowest score was used.
- 789 reviews were each linked to several orders; each order received that review's score.
- Only delivered orders were analyzed.
- Price, product category, and region were not tested.

# Recommendations
1. **Find where late orders are delayed.** Use the date the seller handed each order to the carrier to separate seller dispatch delays from transit delays, then target the larger source.
2. **Treat speed as a goal, not just meeting the estimate.** Slower on-time orders still get noticeably more bad reviews.
3. **Investigate bad reviews on on-time orders,** since they make up most of the problem. Start with the review comments and compare product categories and sellers.

# Project files
- 01_profiling.sql, 02_order_facts_view.sql, 03_analysis_queries.sql: data profiling, the order_facts view (one row per order), and the analysis queries.
- `report.ipynb`: data loading and chart code

# How to reproduce (self-note)
1. Download the Olist Brazilian E-Commerce dataset from Kaggle.
2. Load the CSVs into SQLite (see `report.ipynb`).
3. Run the SQL files in numbered order.

# Tools
SQL (SQLite), Python (pandas, matplotlib), Git/GitHub