-- ============================================
-- Project: E-Commerce Sales & Customer Analysis
-- Objective: Analyze customer behavior, sales trends, and revenue performance
-- Tools Used: SQL (PostgreSQL)
-- Dataset: Olist E-commerce Dataset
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

--1. Find top customers based on total orders and spending.
     SELECT C.CUSTOMER_ID,COUNT(O.ORDER_ID) AS TOTAL_ORDERS,
	 SUM(P.PAYMENT_VALUE) AS TOTAL_SPENT FROM CUSTOMERS C
	 JOIN ORDERS O ON C.CUSTOMER_ID=O.CUSTOMER_ID
	 JOIN PAYMENTS P ON O.ORDER_ID=P.ORDER_ID
	 GROUP BY C.CUSTOMER_ID 
	 ORDER BY TOTAL_SPENT DESC LIMIT 5;

--2. Find customers with highest average order value.
     SELECT O.CUSTOMER_ID,AVG(P.PAYMENT_VALUE) AS AVG_ORDER_VALUE
	 FROM ORDERS O JOIN PAYMENTS P ON O.ORDER_ID=P.ORDER_ID
	 GROUP BY O.CUSTOMER_ID 
	 ORDER BY AVG_ORDER_VALUE DESC LIMIT 5;
	 
--3. Find customers who never placed orders.
     SELECT C.CUSTOMER_ID FROM CUSTOMERS C LEFT JOIN ORDERS O 
	 ON C.CUSTOMER_ID=O.CUSTOMER_ID WHERE O.ORDER_ID IS NULL;

--4. Find top cities contributing highest revenue.
     SELECT C.CUSTOMER_CITY,SUM(P.PAYMENT_VALUE) AS HIGHEST_REVENUE
	 FROM CUSTOMERS C JOIN ORDERS O ON C.CUSTOMER_ID=O.CUSTOMER_ID
	 JOIN PAYMENTS P ON O.ORDER_ID=P.ORDER_ID 
	 GROUP BY C.CUSTOMER_CITY 
	 ORDER BY HIGHEST_REVENUE DESC LIMIT 5;
	
--5. Find average order value per customer using CTE.
     WITH ORDER_VALUE AS (
     SELECT O.CUSTOMER_ID,SUM(P.PAYMENT_VALUE) AS TOTAL_SPENT,
	 COUNT(O.ORDER_ID) AS TOTAL_ORDER FROM ORDERS O JOIN
	 PAYMENTS P ON O.ORDER_ID=P.ORDER_ID
	 GROUP BY O.CUSTOMER_ID) 
	 SELECT CUSTOMER_ID,TOTAL_SPENT/ TOTAL_ORDER AS AVG_ORDER_VALUE
	 FROM ORDER_VALUE;

--6. Find gap between consecutive orders using LAG().
     SELECT CUSTOMER_ID, ORDER_PURCHASE_TIMESTAMP,
	 LAG(ORDER_PURCHASE_TIMESTAMP) OVER(PARTITION BY CUSTOMER_ID
	 ORDER BY ORDER_PURCHASE_TIMESTAMP) AS PREV_ORDER,
	 ORDER_PURCHASE_TIMESTAMP - LAG(ORDER_PURCHASE_TIMESTAMP) 
     OVER(PARTITION BY CUSTOMER_ID
	 ORDER BY ORDER_PURCHASE_TIMESTAMP) AS GAP FROM ORDERS;

--7. Find first order of each customer.
     SELECT CUSTOMER_ID,ORDER_ID,ORDER_PURCHASE_TIMESTAMP 
	 FROM (SELECT CUSTOMER_ID,ORDER_ID,ORDER_PURCHASE_TIMESTAMP ,
	 ROW_NUMBER() OVER(PARTITION BY CUSTOMER_ID 
	 ORDER BY ORDER_PURCHASE_TIMESTAMP) AS RN FROM ORDERS) AS T
	 WHERE RN =1;
 
-- ============================================
-- SECTION 2: SALES & REVENUE ANALYSIS
-- ============================================

--8. Find monthly revenue trend.
     SELECT DATE_TRUNC('MONTH',O.ORDER_PURCHASE_TIMESTAMP) AS MONTH,
	 SUM(P.PAYMENT_VALUE) AS REVENUE FROM ORDERS O JOIN
	 PAYMENTS P ON O.ORDER_ID=P.ORDER_ID 
	 GROUP BY MONTH
	 ORDER BY MONTH;
	 
--9. Find second highest payment using subquery.
     SELECT DISTINCT PAYMENT_VALUE FROM PAYMENTS
	 ORDER BY PAYMENT_VALUE DESC LIMIT 1 OFFSET 1;

--10. Categorize orders based on total order value.
      SELECT O.ORDER_ID,SUM(P.PAYMENT_VALUE) AS TOTAL_VALUE,
	   CASE
	      WHEN SUM(P.PAYMENT_VALUE) < 1000 THEN 'LOW'
	      WHEN SUM(P.PAYMENT_VALUE) BETWEEN 1000 AND 5000 THEN 'MEDIUM'
	      ELSE 'HIGH'
	  END AS ORDER_CATEGORY FROM ORDERS O JOIN PAYMENTS P
	  ON O.ORDER_ID=P.ORDER_ID
	  GROUP BY O.ORDER_ID;

-- ============================================
-- SECTION 3: PRODUCT & SELLER ANALYSIS
-- ============================================
	  
--11. Find top 3 sellers per state using DENSE_RANK().
      SELECT * FROM (SELECT S.SELLER_STATE,S.SELLER_ID,SUM(OI.PRICE) AS TOTAL_SALES,
	  DENSE_RANK() OVER(PARTITION BY S.SELLER_STATE ORDER BY SUM(OI.PRICE) DESC) 
	  AS RNK FROM ORDER_ITEMS OI JOIN SELLERS S ON OI.SELLER_ID=S.SELLER_ID
	  GROUP BY S.SELLER_STATE,S.SELLER_ID) 
	  WHERE RNK <=3;

--12. Find product categories with revenue greater than average revenue.
      WITH CATEGORY_REVENUE AS(
	  SELECT P.PRODUCT_CATEGORY_NAME, SUM(OI.PRICE) AS TOTAL_REVENUE
	  FROM ORDER_ITEMS OI JOIN PRODUCTS P ON OI.PRODUCT_ID=P.PRODUCT_ID
	  GROUP BY P.PRODUCT_CATEGORY_NAME)
	  SELECT * FROM CATEGORY_REVENUE WHERE TOTAL_REVENUE > 
	  (SELECT AVG(TOTAL_REVENUE) FROM CATEGORY_REVENUE);

--13. Find top 10 best-selling products.
      SELECT PRODUCT_ID,COUNT(ORDER_ID) AS TOTAL_SOLD
	  FROM ORDER_ITEMS GROUP BY PRODUCT_ID
	  ORDER BY TOTAL_SOLD DESC LIMIT 10;

-- ============================================
-- SECTION 4: ORDER ANALYSIS
-- ============================================

--14. Find percentage of each order status.
      SELECT ORDER_STATUS,COUNT(*) * 100.0/
	  SUM(COUNT(*)) OVER() AS PERCENTAGE FROM ORDERS
	  GROUP BY ORDER_STATUS;
	  
--15. Classify orders into Fast, Medium, or Slow based on delivery time.
      SELECT ORDER_ID,CASE
	  WHEN ORDER_DELIVERED_CUSTOMER_DATE - ORDER_PURCHASE_TIMESTAMP <= INTERVAL '3 DAYS' THEN 'FAST'
	  WHEN ORDER_DELIVERED_CUSTOMER_DATE - ORDER_PURCHASE_TIMESTAMP <= INTERVAL '7 DAYS' THEN 'MEDIUM'
	  ELSE 'SLOW' END AS DELIVERY_SPEED FROM ORDERS;
	  
--16. Find number of items in each order.
      SELECT O.ORDER_ID, COUNT(OI.ORDER_ITEM_ID) AS TOTAL_ITEMS FROM ORDER_ITEMS OI
	  JOIN ORDERS O ON OI.ORDER_ID=O.ORDER_ID 
	  GROUP BY O.ORDER_ID;





