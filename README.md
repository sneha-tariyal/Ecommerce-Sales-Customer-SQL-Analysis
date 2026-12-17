# E-Commerce Sales & Customer Analysis (PostgreSQL)

## 📌 Project Overview
This project focuses on analyzing e-commerce sales performance, customer ordering behavior, product category revenue, payment trends, and delivery efficiency using **PostgreSQL**. The schema and analytical queries are written in SQL to answer practical business questions and support decision-making.

## 🛠 Tech Stack & Database Schema
- **Database:** PostgreSQL
- **Language:** SQL
- **Tables Created (`DDL`):**
  - `customers` — Customer IDs, location (`customer_city`, `customer_state`), and postal prefixes
  - `orders` — Order status and lifecycle timestamps (`order_purchase_timestamp`, `order_delivered_customer_date`, etc.)
  - `order_items` — Line-item product, seller, `price`, and `freight_value`
  - `products` — Product categories and physical attributes
  - `sellers` — Seller IDs and location details
  - `payments` — Payment methods (`payment_type`), `payment_installments`, and `payment_value`

## 📂 Project Structure
The `.sql` script includes table definitions followed by **16 SQL queries** grouped into four sections:
1. **Customer Analysis** — Top customers by spend and AOV, inactive customers, top revenue cities, installment orders, state-wise order volume, and payment methods
2. **Sales & Revenue Analysis** — Monthly order and revenue trends, second-highest payment value, and order value tiers (`Low`, `Medium`, `High`)
3. **Product & Seller Analysis** — Top 3 sellers per state (`DENSE_RANK()`), top 10 revenue-generating product categories, and average delivery days by state
4. **Order Analysis** — Order status percentage share, delivery speed classification (`Fast`, `Medium`, `Slow`), and item count per order

## 📊 Key Findings
- **Regional Performance:** **Sao Paulo** generated the highest city revenue (`2,203,373.09`), while **SP** led state-level order volume (`41,746` orders), followed by **RJ** (`12,852`) and **MG** (`11,635`).
- **Payment Trends:** **Credit card** was the most used payment method (`76,795` transactions), and **51,170** orders involved installment payments.
- **Top Categories:** **`beleza_saude`** led product category revenue (`1,258,681.34`), ahead of `relogios_presentes` (`1,205,005.68`) and `cama_mesa_banho` (`1,036,988.68`).
- **Order Fulfillment & Delivery:** **97.02%** of orders reached `delivered` status, while cancellations were **0.63%**. Average delivery time was fastest in **SP** (`8.7` days) compared to slower states like **RJ** and **RS** (`15.2` days).

## 💡 Business Recommendations
- **Targeted Growth:** Allocate marketing campaigns and inventory focus toward high-performing locations (`SP`, Sao Paulo) and top-earning categories (`beleza_saude`, `relogios_presentes`).
- **Checkout Optimization:** Keep credit card and installment options prominent at checkout to support higher-value purchases.
- **Logistics & Basket Size:** Work on faster delivery turnaround in states with higher average delivery days and promote multi-item bundles to increase items per order.

## 🚀 How to Use
1. Open **pgAdmin** or your PostgreSQL client and create a database.
2. Run the `CREATE TABLE` statements from the `.sql` file to set up the schema.
3. Load your data into the tables and execute the queries section by section.
