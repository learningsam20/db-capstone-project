use `LittleLemonDB`;
INSERT INTO menu_item (category_id, item_name, description, price) VALUES
(1, 'Bruschetta', 'Grilled bread with tomato and basil', 5.50),
(2, 'Margherita Pizza', 'Classic pizza with tomato, mozzarella, and basil', 12.00),
(2, 'Spaghetti Carbonara', 'Pasta with pancetta, egg, and parmesan', 14.00),
(3, 'Tiramisu', 'Coffee-flavored Italian dessert', 6.50),
(4, 'Red Wine', 'Glass of house red wine', 8.00);

-- Insert staff members referencing valid role_id and gender_id
-- Assume gender_id=1 (Male), gender_id=2 (Female)
INSERT INTO staff (first_name, last_name, gender_id, role_id, salary, hire_date)
VALUES
('Priya', 'Sharma', 2, 1, 50000, NOW()),  -- Manager
('Amit', 'Patel', 1, 2, 40000, NOW()),    -- Chef
('John', 'Doe', 1, 3, 30000, NOW());      -- Waiter



-- Insert a customer
INSERT INTO customer (first_name, last_name, gender_id)
VALUES ('Amit', 'Patel', 1);  -- gender_id=1 (Male)

-- Insert a staff member
INSERT INTO staff (first_name, last_name, gender_id, role_id, salary, hire_date)
VALUES ('Priya', 'Sharma', 2, 1, 50000, NOW());  -- gender_id=2 (Female), role_id=1 (Manager)

-- Insert an order for the customer
INSERT INTO orders (customer_id, staff_id, order_date, total_cost)
VALUES (1, 1, NOW(), 250.00);

-- Insert items into the order
-- Assume you already have some menu items created
INSERT INTO order_item (order_id, item_id, quantity)
VALUES (1, 1, 2),  -- 2 units of item_id=1
       (1, 2, 5);  -- 5 units of item_id=2
       
-- Assume customer_id=1 exists and staff_id=1 is valid
INSERT INTO booking (customer_id, booking_date, table_number, staff_id)
VALUES (1, '2026-01-24 19:00:00', 5, 1);
