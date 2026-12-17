-- PART 1


PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS Delivery;
DROP TABLE IF EXISTS Reviews;
DROP TABLE IF EXISTS Basket;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Workers;
DROP TABLE IF EXISTS Suppliers;
DROP TABLE IF EXISTS Clients;

CREATE TABLE Clients (
    client_id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone TEXT,
    registration_date TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Suppliers (
    supplier_id INTEGER PRIMARY KEY AUTOINCREMENT,
    company_name TEXT NOT NULL UNIQUE,
    contact_name TEXT,
    phone TEXT,
    country TEXT DEFAULT 'Unknown'
);

CREATE TABLE Workers (
    worker_id INTEGER PRIMARY KEY AUTOINCREMENT,
    personal_number TEXT NOT NULL UNIQUE,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    base_salary REAL NOT NULL CHECK (base_salary >= 0),
    orders_processed INTEGER DEFAULT 0 CHECK (orders_processed >= 0),
    hire_date TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Products (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT,
    supplier_id INTEGER,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    price REAL NOT NULL CHECK (price > 0),
    stock_quantity INTEGER DEFAULT 0 CHECK (stock_quantity >= 0),
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id) 
        ON UPDATE CASCADE 
        ON DELETE SET NULL
);

CREATE TABLE Orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER,
    product_id INTEGER,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    order_status TEXT DEFAULT 'Pending' CHECK (order_status IN ('Pending', 'Shipped', 'Delivered', 'Cancelled')),
    order_date TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES Clients(client_id) 
        ON UPDATE CASCADE 
        ON DELETE RESTRICT,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) 
        ON UPDATE CASCADE 
        ON DELETE RESTRICT
);

CREATE TABLE Basket (
    client_id INTEGER,
    product_id INTEGER,
    quantity INTEGER DEFAULT 1 CHECK (quantity > 0),
    PRIMARY KEY (client_id, product_id),
    FOREIGN KEY (client_id) REFERENCES Clients(client_id) 
        ON UPDATE CASCADE 
        ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) 
        ON UPDATE CASCADE 
        ON DELETE CASCADE
);

CREATE TABLE Reviews (
    review_id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER,
    product_id INTEGER,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    review_date TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES Clients(client_id) 
        ON UPDATE CASCADE 
        ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) 
        ON UPDATE CASCADE 
        ON DELETE CASCADE
);

CREATE TABLE Delivery (
    delivery_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER UNIQUE,
    worker_id INTEGER,
    delivery_status TEXT DEFAULT 'In Transit' CHECK (delivery_status IN ('In Transit', 'Out for Delivery', 'Delivered', 'Failed')),
    shipping_date TEXT,
    delivery_date TEXT,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) 
        ON UPDATE CASCADE 
        ON DELETE CASCADE,
    FOREIGN KEY (worker_id) REFERENCES Workers(worker_id) 
        ON UPDATE CASCADE 
        ON DELETE SET NULL
);


-- PART 2


INSERT INTO Clients (first_name, last_name, email, phone, registration_date) VALUES
('John', 'Doe', 'john.doe@example.com', '+123456789', '2026-01-10 10:00:00'),
('Anna', 'Smith', 'anna.smith@example.com', '+198765432', '2026-01-12 11:30:00'),
('David', 'Brown', 'david.b@example.com', '+155544433', '2026-01-15 09:15:00'),
('Elena', 'Petrova', 'elena.p@example.com', '+799911122', '2026-01-20 14:00:00'),
('Michael', 'Green', 'michael.g@example.com', '+44207123', '2026-01-22 16:45:00'),
('Sarah', 'Connor', 'sarah.c@example.com', '+177788899', '2026-02-01 08:00:00'),
('Alex', 'Mercer', 'alex.m@example.com', '+35840123', '2026-02-05 12:20:00'),
('Linda', 'Hamilton', 'linda.h@example.com', '+133322211', '2026-02-10 17:10:00'),
('Tom', 'Hardy', 'tom.h@example.com', '+44208999', '2026-02-14 10:05:00'),
('Emma', 'Watson', 'emma.w@example.com', '+44207777', '2026-02-18 15:30:00');

INSERT INTO Suppliers (company_name, contact_name, phone, country) VALUES
('TechSupply Corp', 'Robert Fox', '+111222333', 'USA'),
('Global Trade Ltd', 'Chao Ming', '+86219988', 'China'),
('EuroGoods SpA', 'Mario Rossi', '+39024455', 'Italy'),
('Nordic Log Co', 'Sven Lund', '+46811223', 'Sweden'),
('Asiantek Industries', 'Kenji Sato', '+8133555', 'Japan'),
('Alibaba Trading', 'Jack Ma', '+86571888', 'China'),
('UK Electronics', 'Arthur Dent', '+4412144', 'UK'),
('Deutscher Markt', 'Hans Müller', '+4930888', 'Germany'),
('Aussie Delivery', 'Steve Irwin', '+6129999', 'Australia'),
('Americas Wholesale', 'Jane Doe', '+1800555', 'USA');

INSERT INTO Workers (personal_number, first_name, last_name, base_salary, orders_processed, hire_date) VALUES
('W001', 'James', 'Wilson', 2500.0, 0, '2025-05-01'),
('W002', 'Mary', 'Johnson', 2700.0, 0, '2025-06-15'),
('W003', 'Robert', 'Miller', 2400.0, 0, '2025-08-10'),
('W004', 'Patricia', 'Davis', 2600.0, 0, '2025-09-01'),
('W005', 'Michael', 'Rodriguez', 2800.0, 0, '2025-11-20'),
('W006', 'Elizabeth', 'Martinez', 2450.0, 0, '2026-01-05'),
('W007', 'William', 'Anderson', 2550.0, 0, '2026-01-15'),
('W008', 'Barbara', 'Taylor', 2650.0, 0, '2026-02-01'),
('W009', 'David', 'Thomas', 2300.0, 0, '2026-02-10'),
('W010', 'Susan', 'Jackson', 2900.0, 0, '2026-03-01');

INSERT INTO Products (supplier_id, product_name, category, price, stock_quantity) VALUES
(1, 'Laptop Pro 15', 'Electronics', 1200.0, 15),
(1, 'Smartphone X', 'Electronics', 800.0, 5), 
(2, 'Wireless Mouse', 'Accessories', 25.0, 150),
(2, 'Mechanical Keyboard', 'Accessories', 75.0, 8), 
(3, 'Coffee Maker', 'Appliances', 150.0, 20),
(4, 'Ergonomic Chair', 'Furniture', 300.0, 12),
(5, 'Noise Cancelling Headphones', 'Electronics', 250.0, 30),
(7, 'USB-C Hub', 'Accessories', 40.0, 60),
(8, 'Electric Kettle', 'Appliances', 60.0, 25),
(10, 'Gaming Desk', 'Furniture', 450.0, 3);

INSERT INTO Orders (client_id, product_id, quantity, order_status, order_date) VALUES
(1, 1, 1, 'Delivered', '2026-03-05 10:00:00'),
(2, 3, 2, 'Delivered', '2026-03-06 11:15:00'),
(3, 5, 1, 'Delivered', '2026-03-08 14:20:00'),
(4, 2, 1, 'Shipped', '2026-03-10 09:00:00'),
(5, 7, 2, 'Pending', '2026-03-12 16:30:00'),
(6, 4, 1, 'Delivered', '2026-03-14 10:45:00'),
(7, 9, 1, 'Cancelled', '2026-03-15 11:00:00'),
(8, 6, 1, 'Delivered', '2026-03-16 13:00:00'),
(9, 8, 3, 'Delivered', '2026-03-17 15:00:00'),
(10, 10, 1, 'Pending', '2026-03-18 12:00:00');

INSERT INTO Basket (client_id, product_id, quantity) VALUES
(1, 3, 1),
(1, 8, 2),
(3, 2, 1),
(4, 7, 1),
(5, 1, 1),
(5, 3, 4),
(7, 4, 2),
(8, 9, 1),
(9, 5, 1),
(10, 2, 2);

INSERT INTO Reviews (client_id, product_id, rating, comment, review_date) VALUES
(1, 1, 5, 'Excellent laptop, very fast!', '2026-03-10'),
(2, 3, 4, 'Good mouse but a bit small.', '2026-03-11'),
(3, 5, 5, 'Great coffee machine, highly recommend.', '2026-03-12'),
(6, 4, 5, 'Very comfortable mechanical keyboard.', '2026-03-16'),
(8, 6, 2, 'The chair is okay, but assembly was difficult.', '2026-03-20'),
(9, 8, 4, 'Handy USB Hub, works perfectly.', '2026-03-22'),
(1, 5, 5, 'Bought this coffee maker too, delicious espresso.', '2026-03-25'),
(4, 2, 1, 'Smartphone arrived with a cracked screen!', '2026-03-26'),
(2, 1, 5, 'Stunning laptop performance.', '2026-03-27'),
(5, 7, 4, 'Good sound quality for headphones.', '2026-03-28');

INSERT INTO Delivery (order_id, worker_id, delivery_status, shipping_date, delivery_date) VALUES
(1, 1, 'Delivered', '2026-03-05 12:00:00', '2026-03-06 14:00:00'),
(2, 2, 'Delivered', '2026-03-06 13:00:00', '2026-03-07 16:30:00'),
(3, 3, 'Delivered', '2026-03-08 16:00:00', '2026-03-09 11:00:00'),
(4, 4, 'In Transit', '2026-03-10 11:00:00', NULL),
(6, 1, 'Delivered', '2026-03-14 13:00:00', '2026-03-15 15:45:00'),
(7, 5, 'Failed', '2026-03-15 12:00:00', '2026-03-15 14:00:00'), 
(8, 2, 'Delivered', '2026-03-16 15:00:00', '2026-03-18 10:00:00'), 
(9, 3, 'Delivered', '2026-03-17 17:00:00', '2026-03-18 12:00:00'),
(5, 6, 'In Transit', '2026-03-13 09:00:00', NULL),
(10, 7, 'Out for Delivery', '2026-03-18 13:00:00', NULL);