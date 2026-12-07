-- Last-Mile Delivery Analytics | MySQL 8.0+
-- Source: Last mile delivery.sql (project SQL script)
-- Run in numbered order after importing the Olist source tables.

CREATE DATABASE IF NOT EXISTS last_mile_delivery;
USE last_mile_delivery;

CREATE TABLE IF NOT EXISTS customers (
customer_id VARCHAR(32) PRIMARY KEY,
customer_unique_id varchar(32) Not null,
customer_zip_code_prefix char(5),
customer_city varchar(100),
customer_state char(2));

CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

CREATE TABLE IF NOT EXISTS sellers (
    seller_id VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix CHAR(5),
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(32),
    seller_id VARCHAR(32) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (seller_id)
        REFERENCES sellers(seller_id)
);
