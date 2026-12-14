# Running the Olist baseline

1. Download the Olist dataset from Kaggle ("Brazilian E-Commerce Public Dataset by Olist") and unzip it. Do not commit the data to GitHub.
2. In a terminal in that folder: `duckdb olist.db`
3. Load the two tables (end each line with `;`):
```
CREATE TABLE orders AS SELECT * FROM read_csv_auto('olist_orders_dataset.csv');
CREATE TABLE reviews AS SELECT * FROM read_csv_auto('olist_order_reviews_dataset.csv');
DESCRIBE orders;
DESCRIBE reviews;
```
4. Check the column names match the query (order_id, order_status, order_estimated_delivery_date, order_delivered_customer_date, review_score, review_answer_timestamp). Fix any that differ.
5. Run `.read olist_baseline.sql` (copy the file next to the data first). Write the numbers into docs/EXECUTION_PACKAGE.md under "Baseline".
