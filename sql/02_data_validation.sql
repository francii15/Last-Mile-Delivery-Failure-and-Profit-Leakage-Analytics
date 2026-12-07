-- Last-Mile Delivery Analytics | MySQL 8.0+
-- Source: Last mile delivery.sql (project SQL script)
-- Run in numbered order after importing the Olist source tables.

-- Run after loading source CSV data into customers, orders, sellers, order_items.
USE last_mile_delivery;

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;

SELECT order_status, COUNT(*) AS orders FROM orders GROUP BY order_status ORDER BY orders DESC;

SELECT COUNT(*) AS delivered_orders_with_customer_date
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

SELECT
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_dates,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_dates,
    SUM(order_estimated_delivery_date IS NULL) AS missing_estimates
FROM orders WHERE order_status = 'delivered';

-- Raw table keys and duplicate checks (should be zero duplicates given primary keys).
SELECT COUNT(*) AS order_rows, COUNT(DISTINCT order_id) AS unique_order_ids FROM orders;
SELECT COUNT(*) AS item_rows, COUNT(DISTINCT order_id, order_item_id) AS unique_order_items FROM order_items;
