-- Olist baseline: late-delivery rate and link to review scores.
-- Dataset: "Brazilian E-Commerce Public Dataset by Olist" (Kaggle), two files used:
--   olist_orders_dataset.csv, olist_order_reviews_dataset.csv
-- Column names below are from memory of the public schema. Run DESCRIBE orders; DESCRIBE reviews; first and fix any name that differs.
-- Run in DuckDB:  duckdb olist.db < sql/olist_baseline.sql   (after load step in sql/README.md)

-- 0. One review score per order (some orders have several reviews: keep the latest).
CREATE OR REPLACE VIEW review_one AS
SELECT order_id, review_score
FROM (
  SELECT order_id, review_score,
         ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_answer_timestamp DESC) AS rn
  FROM reviews
) WHERE rn = 1;

-- 1. Delivered orders with a late flag (delivered after the estimated date).
CREATE OR REPLACE VIEW delivered AS
SELECT o.order_id,
       o.order_purchase_timestamp,
       o.order_estimated_delivery_date,
       o.order_delivered_customer_date,
       date_diff('day', o.order_estimated_delivery_date, o.order_delivered_customer_date) AS days_late,
       (o.order_delivered_customer_date > o.order_estimated_delivery_date) AS is_late
FROM orders o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL;

-- 2. Baseline late-delivery rate.
SELECT COUNT(*) AS delivered_orders,
       SUM(CASE WHEN is_late THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * AVG(CASE WHEN is_late THEN 1 ELSE 0 END), 2) AS late_rate_pct
FROM delivered;

-- 3. Review score, late vs on time.
SELECT d.is_late,
       COUNT(*) AS orders_with_review,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       ROUND(100.0 * AVG(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_1_or_2_star
FROM delivered d
JOIN review_one r USING (order_id)
GROUP BY d.is_late
ORDER BY d.is_late;

-- 4. Dose-response: how bad does it get the later the order is?
SELECT CASE WHEN days_late <= 0 THEN '0 on time or early'
            WHEN days_late <= 3 THEN '1 to 3 days late'
            WHEN days_late <= 7 THEN '4 to 7 days late'
            ELSE '8+ days late' END AS lateness_bucket,
       COUNT(*) AS orders_with_review,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       ROUND(100.0 * AVG(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_1_or_2_star
FROM delivered d
JOIN review_one r USING (order_id)
GROUP BY 1
ORDER BY 1;

-- 5. Data checks: orders without a review, and delivered rows excluded for missing dates.
SELECT (SELECT COUNT(*) FROM orders WHERE order_status = 'delivered') AS delivered_status_rows,
       (SELECT COUNT(*) FROM delivered) AS delivered_with_dates,
       (SELECT COUNT(*) FROM delivered d LEFT JOIN review_one r USING (order_id) WHERE r.order_id IS NULL) AS delivered_without_review;
