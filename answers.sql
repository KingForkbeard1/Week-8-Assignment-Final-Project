DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS addresses;
DROP TABLE IF EXISTS customer_profiles;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(30),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE customer_profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL UNIQUE,
    preferred_language VARCHAR(10) DEFAULT 'en',
    birth_date DATE,
    loyalty_points INT DEFAULT 0,
    bio TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    label VARCHAR(40) DEFAULT 'home',
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100) NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_addresses_customer_primary ON addresses(customer_id, is_primary);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INT NOT NULL DEFAULT 0,
    category_id INT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending','processing','shipped','delivered','cancelled') NOT NULL DEFAULT 'pending',
    shipping_address_id INT NULL,
    billing_address_id INT NULL,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (total_amount >= 0),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE,
    FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE,
    FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    total_price DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE,
    UNIQUE KEY uniq_order_product (order_id, product_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    payment_method ENUM('card','mpesa','paypal','bank_transfer') NOT NULL,
    paid_amount DECIMAL(12,2) NOT NULL CHECK (paid_amount >= 0),
    paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    transaction_reference VARCHAR(255),
    status ENUM('pending','completed','failed','refunded') NOT NULL DEFAULT 'pending',
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO customers (email, password_hash, first_name, last_name, phone)
VALUES
('john.doe@example.com', 'hashed_pw_1', 'John', 'Doe', '+254700000001'),
('jane.smith@example.com', 'hashed_pw_2', 'Jane', 'Smith', '+254700000002');

INSERT INTO customer_profiles (customer_id, preferred_language, loyalty_points)
VALUES
(1, 'en', 120),
(2, 'en', 0);

INSERT INTO addresses (customer_id, label, street, city, postal_code, country, is_primary)
VALUES
(1, 'home', '1 Main St', 'Nairobi', '00100', 'Kenya', TRUE),
(1, 'work', '2 Office Rd', 'Nairobi', '00101', 'Kenya', FALSE),
(2, 'home', '45 High St', 'Mombasa', '80100', 'Kenya', TRUE);

INSERT INTO categories (name, description)
VALUES
('Laptops', 'Portable computers'),
('Accessories', 'Computer accessories'),
('Phones', 'Mobile phones');

INSERT INTO products (sku, name, description, price, stock_quantity, category_id)
VALUES
('SKU-1001', 'UltraBook 14', 'Lightweight laptop', 1200.00, 10, 1),
('SKU-2001', 'Wireless Mouse', 'Ergonomic mouse', 25.50, 100, 2),
('SKU-3001', 'Smartphone X', 'Latest smartphone', 699.99, 25, 3);

INSERT INTO orders (customer_id, status, shipping_address_id, billing_address_id, total_amount)
VALUES
(1, 'processing', 1, 1, 1250.50),
(2, 'pending', 3, 3, 699.99);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 1200.00),
(1, 2, 2, 25.25),
(2, 3, 1, 699.99);

INSERT INTO payments (order_id, payment_method, paid_amount, transaction_reference, status)
VALUES
(1, 'card', 1250.50, 'TXN12345', 'completed'),
(2, 'mpesa', 0.00, 'PENDING_REF', 'pending');
