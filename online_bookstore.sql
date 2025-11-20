-- ==========================================
-- Online Bookstore – SQL Mini Project (MySQL)
-- ==========================================
-- Author: Rishi Singh
-- Purpose: Demonstrates hands-on SQL skills: schema design, inserts, joins,
-- aggregates, subqueries, and a window function.
-- Instructions: Run this script in MySQL (or compatible) to create the sample DB.
-- ==========================================

-- 1. Create and use database
CREATE DATABASE IF NOT EXISTS online_bookstore;
USE online_bookstore;

-- 2. Drop tables if they already exist (to re-run script easily)
DROP TABLE IF EXISTS OrderItems;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Books;
DROP TABLE IF EXISTS Customers;

-- 3. Create tables

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    city        VARCHAR(50),
    created_at  DATE NOT NULL
);

CREATE TABLE Books (
    book_id     INT PRIMARY KEY AUTO_INCREMENT,
    title       VARCHAR(150) NOT NULL,
    author      VARCHAR(100),
    category    VARCHAR(50),
    price       DECIMAL(8,2) NOT NULL,
    stock_qty   INT NOT NULL DEFAULT 0
);

CREATE TABLE Orders (
    order_id     INT PRIMARY KEY AUTO_INCREMENT,
    customer_id  INT NOT NULL,
    order_date   DATE NOT NULL,
    status       VARCHAR(20) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE OrderItems (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id      INT NOT NULL,
    book_id       INT NOT NULL,
    quantity      INT NOT NULL,
    unit_price    DECIMAL(8,2) NOT NULL,
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_items_book
        FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

-- 4. Insert sample data

INSERT INTO Customers (full_name, email, city, created_at) VALUES
('Aman Verma',      'aman@example.com',   'Delhi',      '2024-01-10'),
('Priya Sharma',    'priya@example.com',  'Mumbai',     '2024-02-05'),
('Rohan Gupta',     'rohan@example.com',  'Bengaluru',  '2024-03-12'),
('Sneha Kulkarni',  'sneha@example.com',  'Pune',       '2024-03-20'),
('Karan Singh',     'karan@example.com',  'Kolkata',    '2024-04-01');

INSERT INTO Books (title, author, category, price, stock_qty) VALUES
('SQL for Beginners',          'John Adams',      'Database',   499.00, 50),
('Advanced SQL Queries',       'Maria Gomez',     'Database',   799.00, 30),
('Introduction to Python',     'Eric Brown',      'Programming',599.00, 40),
('Data Structures in C++',     'Alex White',      'Programming',699.00, 25),
('Machine Learning Basics',    'Sara Kim',        'AI/ML',      999.00, 15),
('Clean Code',                 'Robert C. Martin','Programming',850.00, 20);

INSERT INTO Orders (customer_id, order_date, status) VALUES
(1, '2024-04-10', 'Completed'),
(2, '2024-04-11', 'Completed'),
(3, '2024-04-12', 'Completed'),
(1, '2024-04-15', 'Completed'),
(4, '2024-04-18', 'Pending');

INSERT INTO OrderItems (order_id, book_id, quantity, unit_price) VALUES
(1, 1, 1, 499.00),   -- Aman buys SQL for Beginners
(1, 3, 1, 599.00),   -- Aman buys Intro to Python
(2, 2, 1, 799.00),   -- Priya buys Advanced SQL
(2, 6, 1, 850.00),   -- Priya buys Clean Code
(3, 5, 1, 999.00),   -- Rohan buys ML Basics
(4, 1, 2, 499.00),   -- Aman second order: 2 x SQL for Beginners
(5, 4, 1, 699.00);   -- Sneha: Data Structures in C++

-- 5. Useful queries (examples you ran)

-- Q1. List all books with category and price (ordered by price descending)
SELECT 
    book_id,
    title,
    category,
    price
FROM Books
ORDER BY price DESC;

-- Q2. Find total number of completed orders and total revenue
SELECT 
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM Orders o
JOIN OrderItems oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed';

-- Q3. Show top 3 customers by total amount spent
SELECT 
    c.customer_id,
    c.full_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderItems oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC
LIMIT 3;

-- Q4. List books that have never been ordered
SELECT 
    b.book_id,
    b.title
FROM Books b
LEFT JOIN OrderItems oi ON b.book_id = oi.book_id
WHERE oi.book_id IS NULL;

-- Q5. Monthly revenue summary (year 2024)
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS year_month,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM Orders o
JOIN OrderItems oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY year_month;

-- Q6. Customers who spent more than the average customer spend
SELECT 
    c.customer_id,
    c.full_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderItems oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.full_name
HAVING total_spent > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS customer_total
        FROM Customers c2
        JOIN Orders o2 ON c2.customer_id = o2.customer_id
        JOIN OrderItems oi2 ON o2.order_id = oi2.order_id
        WHERE o2.status = 'Completed'
        GROUP BY c2.customer_id
    ) AS t
);

-- Q7. Example window function: rank books by price within each category
SELECT
    title,
    category,
    price,
    RANK() OVER (PARTITION BY category ORDER BY price DESC) AS price_rank_in_category
FROM Books;
