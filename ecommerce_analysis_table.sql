-- Customers table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    email VARCHAR(100) UNIQUE,
    first_name TEXT,
    last_name TEXT,
    country VARCHAR(50),
    acquisition_date DATE,  -- First purchase date
    signup_date DATE
);

-- Orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE,
    order_total DECIMAL(10, 2),
    status VARCHAR(20)  -- completed, cancelled, returned
);

-- Order items (line items)
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10, 2),
    line_total DECIMAL(10, 2)
);

-- Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2),
    cost DECIMAL(10, 2)
);


-- Insert products
INSERT INTO products VALUES
(1, 'Wireless Headphones', 'Electronics', 79.99, 25.00),
(2, 'Phone Case', 'Accessories', 19.99, 3.00),
(3, 'USB-C Cable', 'Accessories', 14.99, 2.00),
(4, 'Laptop Stand', 'Office', 49.99, 12.00),
(5, 'Keyboard', 'Electronics', 89.99, 30.00),
(6, 'Mouse', 'Electronics', 39.99, 10.00),
(7, 'Monitor', 'Electronics', 299.99, 100.00),
(8, 'Desk Lamp', 'Office', 44.99, 10.00),
(9, 'Phone Screen Protector', 'Accessories', 9.99, 1.00),
(10, 'Portable Charger', 'Electronics', 59.99, 18.00);

-- Insert customers with acquisition dates spread over time
INSERT INTO customers VALUES
(1, 'alice@email.com', 'Alice', 'Johnson', 'USA', '2025-01-15', '2025-01-15'),
(2, 'bob@email.com', 'Bob', 'Smith', 'USA', '2025-02-20', '2025-02-20'),
(3, 'carol@email.com', 'Carol', 'Williams', 'USA', '2025-03-10', '2025-03-10'),
(4, 'david@email.com', 'David', 'Brown', 'USA', '2025-04-05', '2025-04-05'),
(5, 'eve@email.com', 'Eve', 'Davis', 'USA', '2025-05-12', '2025-05-12'),
(6, 'frank@email.com', 'Frank', 'Miller', 'USA', '2025-06-18', '2025-06-18'),
(7, 'grace@email.com', 'Grace', 'Wilson', 'USA', '2025-07-22', '2025-07-22'),
(8, 'henry@email.com', 'Henry', 'Moore', 'USA', '2025-08-30', '2025-08-30'),
(9, 'iris@email.com', 'Iris', 'Taylor', 'USA', '2025-09-14', '2025-09-14'),
(10, 'jack@email.com', 'Jack', 'Anderson', 'USA', '2025-10-25', '2025-10-25'),
(11, 'kate@email.com', 'Kate', 'Thomas', 'USA', '2025-11-05', '2025-11-05'),
(12, 'leo@email.com', 'Leo', 'Jackson', 'USA', '2025-12-20', '2025-12-20');

-- Insert realistic orders (some customers buy multiple times, some once, some never)
INSERT INTO orders VALUES
(1, 1, '2025-01-15', 89.98, 'completed'),
(2, 1, '2025-02-10', 129.98, 'completed'),
(3, 1, '2025-04-05', 79.99, 'completed'),
(4, 2, '2025-02-20', 199.99, 'completed'),
(5, 2, '2025-05-15', 69.98, 'completed'),
(6, 3, '2025-03-10', 349.97, 'completed'),
(7, 3, '2025-06-20', 99.98, 'completed'),
(8, 4, '2025-04-05', 44.99, 'completed'),
(9, 5, '2025-05-12', 159.98, 'completed'),
(10, 5, '2025-08-10', 79.99, 'completed'),
(11, 5, '2025-11-20', 299.99, 'completed'),
(12, 6, '2025-06-18', 69.98, 'completed'),
(13, 7, '2025-07-22', 39.99, 'completed'),
(14, 8, '2025-08-30', 189.98, 'completed'),
(15, 8, '2026-02-14', 79.99, 'completed'),  -- Active customer
(16, 9, '2025-09-14', 29.98, 'completed'),
(17, 10, '2025-10-25', 99.99, 'completed'),
(18, 11, '2025-11-05', 159.98, 'completed'),
(19, 12, '2025-12-20', 49.99, 'completed');
-- Note: Customer 12 (Leo) only 1 order, Customer 11 only 1 order, Customers 4 & 9 only 1 order

-- Insert order items
INSERT INTO order_items VALUES
(1, 1, 1, 1, 79.99, 79.99),
(2, 1, 3, 1, 9.99, 9.99),
(3, 2, 5, 1, 89.99, 89.99),
(4, 2, 6, 1, 39.99, 39.99),
(5, 3, 10, 1, 79.99, 79.99),
(6, 4, 7, 1, 299.99, 299.99),
(7, 5, 1, 1, 79.99, 79.99),
(8, 5, 2, 1, 19.99, 19.99),
(9, 6, 4, 1, 49.99, 49.99),
(10, 6, 8, 1, 44.99, 44.99),
(11, 6, 5, 1, 89.99, 89.99),
(12, 7, 1, 1, 79.99, 79.99),
(13, 7, 3, 1, 9.99, 9.99),
(14, 8, 1, 1, 79.99, 79.99),
(15, 9, 5, 1, 89.99, 89.99),
(16, 9, 6, 1, 39.99, 39.99),
(17, 9, 10, 1, 29.99, 29.99),
(18, 10, 7, 1, 299.99, 299.99),
(19, 11, 1, 1, 79.99, 79.99),
(20, 12, 1, 1, 79.99, 79.99),
(21, 12, 2, 1, 19.99, 19.99),
(22, 13, 6, 1, 39.99, 39.99),
(23, 14, 5, 1, 89.99, 89.99),
(24, 14, 4, 1, 49.99, 49.99),
(25, 14, 10, 1, 59.99, 59.99),
(26, 15, 2, 1, 19.99, 19.99),
(27, 15, 3, 1, 9.99, 9.99),
(28, 15, 9, 1, 9.99, 9.99),
(29, 15, 10, 1, 59.99, 59.99),
(30, 16, 1, 1, 79.99, 79.99),
(31, 16, 9, 1, 9.99, 9.99),
(32, 17, 6, 1, 39.99, 39.99),
(33, 17, 3, 1, 9.99, 9.99),
(34, 17, 2, 1, 19.99, 19.99),
(35, 18, 5, 1, 89.99, 89.99),
(36, 18, 1, 1, 79.99, 79.99),
(37, 19, 4, 1, 49.99, 49.99);