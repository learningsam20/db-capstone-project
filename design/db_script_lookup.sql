use LittleLemonDB;
-- ============================================
-- Gender Lookup Data
-- ============================================
INSERT INTO gender (gender_name) VALUES
('Male'),
('Female'),
('Non-binary'),
('Prefer not to say');

-- ============================================
-- Contact Type Lookup Data
-- ============================================
INSERT INTO contact_type (type_name) VALUES
('Phone'),
('Email'),
('WhatsApp'),
('Address');

-- ============================================
-- Address Type Lookup Data
-- ============================================
INSERT INTO address_type (type_name) VALUES
('Home'),
('Work'),
('Billing'),
('Shipping');

-- ============================================
-- Country Lookup Data
-- ============================================
INSERT INTO country (country_name) VALUES
('India'),
('United States'),
('United Kingdom');

-- ============================================
-- State Lookup Data
-- Note: link states to countries by country_id
-- Assuming IDs: India=1, US=2, UK=3
-- ============================================
INSERT INTO state (country_id, state_name) VALUES
(1, 'Maharashtra'),
(1, 'Karnataka'),
(2, 'California'),
(2, 'New York'),
(3, 'England'),
(3, 'Scotland');

-- ============================================
-- City Lookup Data
-- Note: link cities to states by state_id
-- ============================================
INSERT INTO city (state_id, city_name) VALUES
(1, 'Pune'),
(1, 'Mumbai'),
(2, 'Bangalore'),
(3, 'Los Angeles'),
(4, 'New York City'),
(5, 'London'),
(6, 'Edinburgh');

-- ============================================
-- Pincode Lookup Data
-- Note: link pincodes to cities by city_id
-- ============================================
INSERT INTO pincode (city_id, pincode) VALUES
(1, '411001'), -- Pune
(2, '400001'), -- Mumbai
(3, '560001'), -- Bangalore
(4, '90001'),  -- Los Angeles
(5, '10001'),  -- New York City
(6, 'EC1A'),   -- London
(7, 'EH1');    -- Edinburgh

-- ============================================
-- Staff Role Lookup Data
-- ============================================
INSERT INTO staff_role (role_name) VALUES
('Manager'),
('Chef'),
('Waiter'),
('Host'),
('Cleaner');

-- ============================================
-- Menu Category Lookup Data
-- ============================================
INSERT INTO menu_category (category_name) VALUES
('Starter'),
('Main Course'),
('Dessert'),
('Drink');

-- ============================================
-- Delivery Status Lookup Data
-- ============================================
INSERT INTO delivery_status_lookup (status_name) VALUES
('Pending'),
('Preparing'),
('Dispatched'),
('Delivered'),
('Cancelled');
