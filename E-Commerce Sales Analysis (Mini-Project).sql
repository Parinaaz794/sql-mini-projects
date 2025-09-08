-- ==========================================================
-- Project: E-commerce Sales Analysis (SQL Mini Project)
-- Created: 2025-09-04
-- Purpose: Practice JOINs, aggregation & reporting
-- ==========================================================

-- 1. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- 2. CREATE TABLES
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(50),
    email VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT,
    payment_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 3. INSERT SAMPLE DATA
INSERT INTO customers VALUES
(1, 'Misha Khan', 'misha.khan@email.com', 'Delhi'),
(2, 'Rohan Sen', 'rohan.sen@email.com', 'Mumbai'),
(3, 'Sanaya Verma', 'sanaya.verma@email.com', 'Bangalore'),
(4, 'Vivan Patel', 'vivan.patel@email.com', 'Delhi'),
(5, 'Meera Singh', 'meera.singh@email.com', 'Pune');

INSERT INTO products VALUES
(101, 'Smartphone', 'Electronics', 15000.00),
(102, 'Laptop', 'Electronics', 55000.00),
(103, 'Headphones', 'Accessories', 2000.00),
(104, 'Shoes', 'Fashion', 3000.00),
(105, 'Backpack', 'Fashion', 1500.00);

INSERT INTO orders VALUES
(1001, 1, 101, '2025-08-01', 1),
(1002, 1, 103, '2025-08-05', 2),
(1003, 2, 102, '2025-08-06', 1),
(1004, 3, 104, '2025-08-10', 1),
(1005, 4, 105, '2025-08-12', 3);

INSERT INTO payments VALUES
(5001, 1001, '2025-08-01', 15000.00),
(5002, 1002, '2025-08-06', 4000.00),
(5003, 1003, '2025-08-07', 55000.00),
-- No payment for order 1004 (Pending)
(5004, 1005, '2025-08-13', 4500.00);

-- 4. TASKS

-- Q1: Find total revenue per customer (JOIN customers, orders, payments)
select customers.customer_id,
       customers.name as customer_name,
       SUM(payments.amount) as total_revenue
from customers 
join orders  
on customers.customer_id = orders.customer_id
join payments 
 on orders.order_id = payments.order_id
group by customers.customer_id, customers.name;
-- My Answer:
customer_id         customer_name       total_revenue
1	                 Misha Khan	         19000.00
2	                 Rohan Sen	         55000.00
4                  	 Vivan Patel	     4500.00

-- Q2: List products with no orders (LEFT JOIN)
select products.product_id,products.product_name
from products
left join orders
on products.product_id=orders.product_id
where orders.product_id is null;
---My Answer: Every product has at least one order.

-- Q3: Find customers who placed orders but made no payment (LEFT JOIN + NULL) 
select customers.customer_id,customers.name as customer_name,orders.order_id
from customers
left join orders
on customers.customer_id=orders.customer_id
left join payments
on orders.order_id=payments.order_id
where payments.amount is null;
---My Answer: Sanaya Verma with order_id 1004 has not made her payment yet.

-- Q4: Find total orders per city (JOIN + GROUP BY)
select customers.city,sum(orders.quantity) as total_orders
from customers
join orders
on customers.customer_id = orders.customer_id
group by city;
---My Answer:
city       total_orders
Delhi	        6
Mumbai	        1
Bangalore	    1

-- Q5: Find top 3 customers by spending (JOIN + ORDER BY + LIMIT)
select customers.customer_id,
       customers.name as customer_name,
       SUM(payments.amount) as total_spent
from customers 
join orders 
 on customers.customer_id = orders.customer_id
join payments 
 on orders.order_id = payments.order_id
group by customers.customer_id, customers.name
order by total_spent DESC
limit 3;
---My Answer:
2	Rohan Sen	 55000.00
1	Misha Khan	 19000.00
4	Vivan Patel	 4500.00

-- Q6: Find products that generated revenue above 10,000.
select products.product_name,
       sum(payments.amount) as total_revenue
from products 
join orders on products.product_id = orders.product_id
join payments on orders.order_id = payments.order_id
group by products.product_name
having total_revenue > 10000;
---My Answer:    
product_name     total_revenue
 Smartphone	     15000.00
 Laptop        	 55000.00
 
-- Q7: Show all customers with their total number of products ordered (JOIN + SUM(quantity))
select customers.name as customer_name,sum(quantity) as total_products
from customers
join orders
on customers.customer_id=orders.customer_id
group by customers.name;
---My Answer:
customer_name        total_products
Misha Khan	             3
Rohan Sen	             1
Sanaya Verma	         1
Vivan Patel	             3

-- Summary:
-- Practiced JOINs, GROUP BY, HAVING, and NULL filtering.
-- Dataset: 5 customers, 5 products, 5 orders, 4 payments.
-- Insights: Identified unpaid orders, revenue per customer, and high-value products.