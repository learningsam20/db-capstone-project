DELIMITER $$

-- ============================================
-- Procedure: GetMaxQuantity
-- Purpose: Returns the maximum quantity of items in a given order
-- ============================================
CREATE PROCEDURE GetMaxQuantity(IN in_order_id INT)
BEGIN
    DECLARE max_qty INT;

    -- Check if order exists
    IF (SELECT COUNT(*) FROM orders WHERE order_id = in_order_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order does not exist';
    ELSE
        -- Get maximum quantity for the order
        SELECT MAX(quantity) INTO max_qty
        FROM order_item
        WHERE order_id = in_order_id;

        -- Return result
        SELECT max_qty AS max_quantity;
    END IF;
END$$


-- ============================================
-- Procedure: AddBooking
-- Purpose: Adds a new booking record
-- ============================================
CREATE PROCEDURE AddBooking(
    IN in_customer_id INT,
    IN in_booking_date DATETIME,
    IN in_table_number INT,
    IN in_staff_id INT
)
BEGIN
    -- Prevent double booking of same table at same time
    IF (SELECT COUNT(*) 
        FROM booking 
        WHERE booking_date = in_booking_date 
          AND table_number = in_table_number) > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Table already booked for this date/time';
    ELSE
        INSERT INTO booking (customer_id, booking_date, table_number, staff_id)
        VALUES (in_customer_id, in_booking_date, in_table_number, in_staff_id);
    END IF;
END$$


-- ============================================
-- Procedure: UpdateBooking
-- Purpose: Updates an existing booking record
-- ============================================
CREATE PROCEDURE UpdateBooking(
    IN  in_booking_id INT,
    IN in_customer_id INT,
    IN in_booking_date DATETIME,
    IN in_table_number INT,
    IN in_staff_id INT
)
BEGIN
    -- Check if booking exists
    IF (SELECT COUNT(*) FROM booking WHERE booking_id = in_booking_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Booking does not exist';
    ELSE
        -- Prevent double booking of same table at same time (excluding current booking)
        IF (SELECT COUNT(*) 
            FROM booking 
            WHERE booking_date = in_booking_date 
              AND table_number = in_table_number
              AND booking_id <> in_booking_id) > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Table already booked for this date/time';
        ELSE
            UPDATE booking
            SET customer_id = in_customer_id,
                booking_date = in_booking_date,
                table_number = in_table_number,
                staff_id = in_staff_id
            WHERE booking_id = in_booking_id;
        END IF;
    END IF;
END$$


-- ============================================
-- Procedure: CancelBooking
-- Purpose: Deletes an existing booking record
-- ============================================
CREATE PROCEDURE CancelBooking(IN in_booking_id INT)
BEGIN
    -- Check if booking exists
    IF (SELECT COUNT(*) FROM booking WHERE booking_id = in_booking_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Booking does not exist';
    ELSE
        DELETE FROM booking WHERE booking_id = in_booking_id;
    END IF;
END$$


-- ============================================
-- Procedure: ManageBooking
-- Purpose: Dispatcher procedure to manage bookings (ADD, UPDATE, CANCEL)
-- ============================================
CREATE PROCEDURE ManageBooking(
    IN in_action VARCHAR(20),
    IN in_booking_id INT,
    IN in_customer_id INT,
    IN in_booking_date DATETIME,
    IN in_table_number INT,
    IN in_staff_id INT
)
BEGIN
    CASE in_action
        WHEN 'ADD' THEN
            CALL AddBooking(in_customer_id, in_booking_date, in_table_number, in_staff_id);
        WHEN 'UPDATE' THEN
            CALL UpdateBooking(in_booking_id, in_customer_id, in_booking_date, in_table_number, in_staff_id);
        WHEN 'CANCEL' THEN
            CALL CancelBooking(in_booking_id);
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid action. Use ADD, UPDATE, or CANCEL.';
    END CASE;
END$$

DELIMITER ;
