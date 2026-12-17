-- ============================================
-- Project: E-Commerce Sales & Customer Analysis
-- Objective: Analyze customer behavior, sales trends, and revenue performance

-- ============================================

CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10));

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id));

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price FLOAT,
    freight_value FLOAT,  
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id));

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT);

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10));

CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(20),
    payment_installments INT,
    payment_value FLOAT,
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders(order_id));

SELECT * FROM CUSTOMERS;
SELECT * FROM ORDERS;
SELECT * FROM ORDER_ITEMS;
SELECT * FROM PRODUCTS;
SELECT * FROM SELLERS;
SELECT * FROM PAYMENTS;


-- ============================================
-- SECTION 1: CUSTOMER ANALYSIS
-- ============================================

--1. Identify the top 5 customers based on total orders placed and total spending.
     SELECT c.customer_id, COUNT(DISTINCT o.order_id) AS total_orders,ROUND(SUM(p.payment_value)::numeric, 2) AS total_spent
     FROM customers c JOIN orders o ON c.customer_id = o.customer_id JOIN payments p 
     ON o.order_id = p.order_id GROUP BY c.customer_id ORDER BY total_spent DESC LIMIT 5;
	 
--2. Find the top 5 customers with the highest Average Order Value (AOV).
     WITH order_totals AS (
     SELECT o.customer_id, o.order_id, SUM(p.payment_value) AS order_value FROM orders o
     JOIN payments p ON o.order_id = p.order_id GROUP BY o.customer_id, o.order_id)
     SELECT customer_id, ROUND(AVG(order_value)::numeric, 2) AS avg_order_value FROM order_totals 
	 GROUP BY customer_id ORDER BY avg_order_value DESC LIMIT 5;
	 
--3. Identify registered customers who have never placed an order.
     SELECT c.customer_id, c.customer_city, c.customer_state FROM customers c LEFT JOIN orders o 
     ON c.customer_id = o.customer_id WHERE o.order_id IS NULL;
	 
--4. Find the top 5 cities generating the highest total revenue.
     SELECT c.customer_city, ROUND(SUM(p.payment_value)::numeric, 2) AS total_revenue FROM customers c JOIN orders o 
     ON c.customer_id = o.customer_id JOIN payments p ON o.order_id = p.order_id
     GROUP BY c.customer_city ORDER BY total_revenue DESC LIMIT 5;
	
-- 5. Count orders paid using installments.
      SELECT COUNT(DISTINCT order_id) AS installment_orders 
	  FROM payments WHERE payment_installments > 1;

--6. Find the total number of orders placed from each state.
     SELECT c.customer_state, COUNT(o.order_id) AS total_orders FROM customers c
     JOIN orders o ON c.customer_id = o.customer_id GROUP BY c.customer_state ORDER BY total_orders DESC;

-- 7. Find the most commonly used payment methods by total orders and amount.
      SELECT payment_type, COUNT(*) AS total_transactions, ROUND(SUM(payment_value)::numeric, 2) AS total_amount
	  FROM payments GROUP BY payment_type ORDER BY total_transactions DESC;

-- ============================================
-- SECTION 2: SALES & REVENUE ANALYSIS
-- ============================================

--8. Analyze the monthly revenue trend and total orders over time.
     SELECT DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month, COUNT(DISTINCT o.order_id) AS total_orders, 
	 ROUND(SUM(p.payment_value)::numeric, 2) AS monthly_revenue FROM orders o JOIN payments p ON o.order_id = p.order_id
     WHERE o.order_purchase_timestamp IS NOT NULL GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp) ORDER BY order_month;
	 
--9. Find the second highest payment value using a subquery.
     SELECT ROUND(MAX(payment_value)::numeric, 2) AS second_highest_payment FROM payments 
     WHERE payment_value < (SELECT MAX(payment_value) FROM payments );

--10. Categorize orders into Low, Medium, and High value tiers based on total payment.
      SELECT o.order_id, ROUND(SUM(p.payment_value)::numeric, 2) AS total_order_value, CASE WHEN SUM(p.payment_value) < 1000 THEN 'Low'
      WHEN SUM(p.payment_value) BETWEEN 1000 AND 5000 THEN 'Medium'
      ELSE 'High' END AS order_category FROM orders o JOIN payments p ON o.order_id = p.order_id
      GROUP BY o.order_id ORDER BY total_order_value DESC;

-- ============================================
-- SECTION 3: PRODUCT & SELLER ANALYSIS
-- ============================================
	  
--11. Identify the top 3 sellers in each state based on total sales using DENSE_RANK().
      SELECT * FROM (SELECT S.SELLER_STATE,S.SELLER_ID,SUM(OI.PRICE) AS TOTAL_SALES,
	  DENSE_RANK() OVER(PARTITION BY S.SELLER_STATE ORDER BY SUM(OI.PRICE) DESC) 
	  AS RNK
	  FROM ORDER_ITEMS OI JOIN SELLERS S ON OI.SELLER_ID=S.SELLER_ID
	  GROUP BY S.SELLER_STATE,S.SELLER_ID) AS ranked_sellers
	  WHERE RNK <=3;

-- 12. Find the top 10 product categories generating the highest revenue.
       SELECT p.product_category_name, ROUND(SUM(oi.price)::numeric, 2) AS total_revenue 
       FROM order_items oi JOIN products p ON oi.product_id = p.product_id WHERE p.product_category_name IS NOT NULL
       GROUP BY p.product_category_name ORDER BY total_revenue DESC LIMIT 10;

-- 13. Find average delivery days per state.
       SELECT c.customer_state, ROUND(AVG(o.order_delivered_customer_date::date - o.order_purchase_timestamp::date), 1) AS avg_days
	   FROM orders o JOIN customers c ON o.customer_id = c.customer_id WHERE o.order_delivered_customer_date IS NOT NULL
       GROUP BY c.customer_state ORDER BY avg_days;

-- ============================================
-- SECTION 4: ORDER ANALYSIS
-- ============================================

--14. Calculate the percentage distribution of orders by order status.
      SELECT order_status, COUNT(*) AS total_orders, ROUND((COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ())::numeric, 2) AS percentage
      FROM orders GROUP BY order_status ORDER BY total_orders DESC;
	  
--15. Classify delivered orders into Fast, Medium, or Slow based on delivery time.
      SELECT order_id, order_status, 
	  CASE 
	    WHEN order_delivered_customer_date IS NULL THEN 'Not Delivered'
	    WHEN order_delivered_customer_date - order_purchase_timestamp <= INTERVAL '3 days' THEN 'Fast'
        WHEN order_delivered_customer_date - order_purchase_timestamp <= INTERVAL '7 days' THEN 'Medium'
        ELSE 'Slow'
      END AS delivery_speed FROM orders;
	  
--16. Count the total number of items included in each order.
      SELECT o.order_id, COUNT(oi.order_item_id) AS total_items  FROM order_items oi
      JOIN orders o ON oi.order_id = o.order_id GROUP BY o.order_id
      ORDER BY total_items DESC;

-- ============================================
-- KEY FINDINGS
-- ============================================
-- 1. Sao Paulo led city revenue (2,203,373.09) and SP led state orders (41,746).
-- 2. Credit card was the top payment mode (76,795 txns), with 51,170 installment orders.
-- 3. beleza_saude topped category revenue (1,258,681.34), and 97.02% of orders were delivered.
-- 4. SP had the fastest average delivery (8.7 days) compared to slower states like RJ/RS (15.2 days).

-- ============================================
-- BUSINESS RECOMMENDATIONS
-- ============================================
-- 1. Focus marketing and stock on top regions (SP, Sao Paulo) and top categories (beleza_saude).
-- 2. Highlight credit card and installment options at checkout to boost conversions.
-- 3. Improve logistics speed in slower-delivery states and promote multi-item bundles.



