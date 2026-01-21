-- On Windows, this will create lower case/case insensitive database object names i.e. lowercase by default
DROP DATABASE IF EXISTS `LittleLemonDB`;
CREATE DATABASE `LittleLemonDB`;
USE `LittleLemonDB`;
-- =========================
-- Gender Lookup: stores gender categories
-- =========================
CREATE TABLE gender (
    gender_id INT AUTO_INCREMENT PRIMARY KEY,
    gender_name VARCHAR(50) UNIQUE NOT NULL -- e.g. 'Male', 'Female', 'Non-binary', 'Prefer not to say'
);

-- =========================
-- Customer: stores basic customer identity
-- =========================
CREATE TABLE customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    gender_id INT, -- FK to gender lookup
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (gender_id) REFERENCES gender(gender_id)
);

-- =========================
-- Contact Type: lookup for contact methods (phone, email, whatsapp, etc.)
-- =========================
CREATE TABLE contact_type (
    contact_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) UNIQUE NOT NULL
);

-- =========================
-- Customer Contact: stores multiple contact values per customer
-- =========================
CREATE TABLE customer_contact (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    contact_type_id INT NOT NULL,
    contact_value VARCHAR(255) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (contact_type_id) REFERENCES contact_type(contact_type_id),
    INDEX idx_customer_contact (customer_id, contact_type_id),
    UNIQUE (customer_id, contact_type_id, contact_value)
);

-- =========================
-- Country: lookup for countries
-- =========================
CREATE TABLE country (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(100) UNIQUE NOT NULL
);

-- =========================
-- State: lookup for states linked to country
-- =========================
CREATE TABLE state (
    state_id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    state_name VARCHAR(100) NOT NULL,
    FOREIGN KEY (country_id) REFERENCES country(country_id),
    UNIQUE (country_id, state_name)
);

-- =========================
-- City: lookup for cities linked to state
-- =========================
CREATE TABLE city (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    state_id INT NOT NULL,
    city_name VARCHAR(100) NOT NULL,
    FOREIGN KEY (state_id) REFERENCES state(state_id),
    UNIQUE (state_id, city_name)
);

-- =========================
-- Pincode: lookup for postal codes linked to city
-- =========================
CREATE TABLE pincode (
    pincode_id INT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    pincode VARCHAR(20) NOT NULL,
    FOREIGN KEY (city_id) REFERENCES city(city_id),
    UNIQUE (city_id, pincode)
);

-- =========================
-- Address Type: lookup for address categories
-- =========================
CREATE TABLE address_type (
    address_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) UNIQUE NOT NULL
);

-- =========================
-- Customer Address: stores physical addresses for customers
-- =========================
CREATE TABLE customer_address (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_type_id INT NOT NULL,
    address_line1 VARCHAR(150),
    address_line2 VARCHAR(150),
    pincode_id INT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (address_type_id) REFERENCES address_type(address_type_id),
    FOREIGN KEY (pincode_id) REFERENCES pincode(pincode_id),
    INDEX idx_customer_address (customer_id),
    UNIQUE (customer_id, address_type_id, address_line1, address_line2, pincode_id)
);

-- =========================
-- Staff Role: lookup for staff roles
-- =========================
CREATE TABLE staff_role (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL
);

-- =========================
-- Staff: stores staff details
-- =========================
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    gender_id INT,
    role_id INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    hire_date DATETIME,
    FOREIGN KEY (role_id) REFERENCES staff_role(role_id),
    FOREIGN KEY (gender_id) REFERENCES gender(gender_id),
    INDEX idx_staff_role (role_id)
);

-- =========================
-- Booking: stores table reservations
-- =========================
CREATE TABLE booking (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    booking_date DATETIME NOT NULL,
    table_number INT NOT NULL,
    staff_id INT,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
    INDEX idx_booking_date (booking_date),
    UNIQUE (booking_date, table_number)
);

-- =========================
-- Menu Category: lookup for menu categories
-- =========================
CREATE TABLE menu_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL
);

-- =========================
-- Menu Item: stores menu items
-- =========================
CREATE TABLE menu_item (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    item_name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (category_id) REFERENCES menu_category(category_id),
    INDEX idx_menu_category (category_id),
    UNIQUE (category_id, item_name)
);

-- =========================
-- Orders: stores customer orders
-- =========================
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    staff_id INT,
    order_date DATETIME NOT NULL,
    total_cost DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
    INDEX idx_order_date (order_date)
);

-- =========================
-- Order Item: stores items within an order
-- =========================
CREATE TABLE order_item (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id) REFERENCES menu_item(item_id),
    INDEX idx_order_item (order_id, item_id),
    UNIQUE (order_id, item_id)
);

-- =========================
-- Delivery Status Lookup: lookup for delivery statuses
-- =========================
CREATE TABLE delivery_status_lookup (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) UNIQUE NOT NULL
);

-- =========================
-- Order Delivery: stores delivery info for orders
-- =========================
CREATE TABLE order_delivery (
    delivery_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    delivery_date DATETIME,
    status_id INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (status_id) REFERENCES delivery_status_lookup(status_id),
    INDEX idx_delivery_status (status_id),
    UNIQUE (order_id)
);

-- =========================
-- VIEWS (renamed to *_detail_view)
-- =========================

-- Customer Address Detail View
CREATE VIEW customer_address_detail_view AS
SELECT ca.address_id,
       ca.customer_id,
       at.type_name AS address_type,
       ca.address_line1,
       ca.address_line2,
       p.pincode,
       c.city_name,
       s.state_name,
       co.country_name
FROM customer_address ca
JOIN address_type at ON ca.address_type_id = at.address_type_id
JOIN pincode p ON ca.pincode_id = p.pincode_id
JOIN city c ON p.city_id = c.city_id
JOIN state s ON c.state_id = s.state_id
JOIN country co ON s.country_id = co.country_id;

-- Customer Contact Detail View
CREATE VIEW customer_contact_detail_view AS
SELECT cc.contact_id,
       cc.customer_id,
       ct.type_name AS contact_type,
       cc.contact_value
FROM customer_contact cc
JOIN contact_type ct ON cc.contact_type_id = ct.contact_type_id;

-- Order Detail View
CREATE VIEW order_detail_view AS
SELECT o.order_id,
       o.order_date,
       o.total_cost,
       c.first_name AS customer_first_name,
       c.last_name AS customer_last_name,
       g.gender_name AS customer_gender,
       s.first_name AS staff_first_name,
       s.last_name AS staff_last_name,
       gs.gender_name AS staff_gender
FROM orders o
JOIN customer c ON o.customer_id = c.customer_id
LEFT JOIN gender g ON c.gender_id = g.gender_id
LEFT JOIN staff s ON o.staff_id = s.staff_id
LEFT JOIN gender gs ON s.gender_id = gs.gender_id;

-- Booking Detail View
CREATE VIEW booking_detail_view AS
SELECT b.booking_id,
       b.booking_date,
       b.table_number,
       c.first_name AS customer_first_name,
       c.last_name AS customer_last_name,
       g.gender_name AS customer_gender,
       s.first_name AS staff_first_name,
       s.last_name AS staff_last_name,
       gs.gender_name AS staff_gender
FROM booking b
JOIN customer c ON b.customer_id = c.customer_id
LEFT JOIN gender g ON c.gender_id = g.gender_id
LEFT JOIN staff s ON b.staff_id = s.staff_id
LEFT JOIN gender gs ON s.gender_id = gs.gender_id;