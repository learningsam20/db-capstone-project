"""
Little Lemon Database Client
----------------------------
It provides functions to:
- Add, update, cancel bookings
- Manage bookings via dispatcher procedure
- Get maximum quantity in an order
- Query detail views (customer, booking, order)
"""

import mysql.connector
from mysql.connector import pooling

# ==============================
# Connection Pool Setup
# ==============================
# Create a connection pool with size 2
dbconfig = {
    "user": "meta_assign_user",       # MySQL username
    "password": "Test@123",           # MySQL password
    "host": "localhost",              # DB host
    "database": "LittleLemonDB"       # DB name
}

connection_pool = pooling.MySQLConnectionPool(pool_name="mypool",
                                              pool_size=2,
                                              **dbconfig)


# ==============================
# Utility function to get connection
# ==============================
def get_connection():
    """Fetch a connection from the pool."""
    return connection_pool.get_connection()


# ==============================
# Stored Procedure Calls
# ==============================
def get_max_quantity(order_id):
    """Call GetMaxQuantity stored procedure for a given order."""
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc("GetMaxQuantity", [order_id])
        # Stored procedure returns a result set
        for result in cursor.stored_results():
            print("Max quantity:", result.fetchall())
    finally:
        cursor.close()
        conn.close()


def add_booking(customer_id, booking_date, table_number, staff_id):
    """Call AddBooking stored procedure to add a booking."""
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc("AddBooking", [customer_id, booking_date, table_number, staff_id])
        conn.commit()
        print("Booking added successfully.")
    except mysql.connector.Error as err:
        print("Error:", err.msg)
    finally:
        cursor.close()
        conn.close()


def update_booking(booking_id, customer_id, booking_date, table_number, staff_id):
    """Call UpdateBooking stored procedure to update a booking."""
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc("UpdateBooking", [booking_id, customer_id, booking_date, table_number, staff_id])
        conn.commit()
        print("Booking updated successfully.")
    except mysql.connector.Error as err:
        print("Error:", err.msg)
    finally:
        cursor.close()
        conn.close()


def cancel_booking(booking_id):
    """Call CancelBooking stored procedure to delete a booking."""
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc("CancelBooking", [booking_id])
        conn.commit()
        print("Booking cancelled successfully.")
    except mysql.connector.Error as err:
        print("Error:", err.msg)
    finally:
        cursor.close()
        conn.close()


def manage_booking(action, booking_id=None, customer_id=None, booking_date=None, table_number=None, staff_id=None):
    """Call ManageBooking dispatcher procedure."""
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc("ManageBooking", [action, booking_id, customer_id, booking_date, table_number, staff_id])
        conn.commit()
        print(f"ManageBooking executed with action={action}.")
    except mysql.connector.Error as err:
        print("Error:", err.msg)
    finally:
        cursor.close()
        conn.close()


# ==============================
# Query Views
# ==============================
def show_customer_address_details(customer_id=None):
    """
    Query customer_address_detail_view to show addresses with hierarchy.
    If customer_id is provided, fetch only that customer's addresses.
    Otherwise, fetch all addresses.
    """
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        if customer_id:
            cursor.execute(
                "SELECT * FROM customer_address_detail_view WHERE customer_id = %s",
                (customer_id,)
            )
        else:
            cursor.execute("SELECT * FROM customer_address_detail_view")

        for row in cursor.fetchall():
            print(row)
    finally:
        cursor.close()
        conn.close()


def show_booking_details(booking_id=None):
    """
    Query booking_detail_view to show booking info with customer/staff names.
    If booking_id is provided, fetch only that booking.
    Otherwise, fetch all bookings.
    """
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        if booking_id:
            cursor.execute(
                "SELECT * FROM booking_detail_view WHERE booking_id = %s",
                (booking_id,)
            )
        else:
            cursor.execute("SELECT * FROM booking_detail_view")

        for row in cursor.fetchall():
            print(row)
    finally:
        cursor.close()
        conn.close()


def show_order_details(order_id=None):
    """
    Query order_detail_view to show order info with customer/staff names.
    If order_id is provided, fetch only that order.
    Otherwise, fetch all orders.
    """
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        if order_id:
            cursor.execute(
                "SELECT * FROM order_detail_view WHERE order_id = %s",
                (order_id,)
            )
        else:
            cursor.execute("SELECT * FROM order_detail_view")

        for row in cursor.fetchall():
            print(row)
    finally:
        cursor.close()
        conn.close()



# ==============================
# Main Program
# ==============================
def main():
    """Demonstrate usage of stored procedures and views."""
    print("=== Little Lemon DB Client ===")

    # Example: Add a booking
    add_booking(customer_id=1,
                booking_date="2026-01-25 19:00:00",
                table_number=5,
                staff_id=2)

    # Example: Update a booking
    update_booking(booking_id=5,
                   customer_id=1,
                   booking_date="2026-01-25 20:00:00",
                   table_number=6,
                   staff_id=2)

    # Example: Cancel a booking
    cancel_booking(booking_id=1)

    # Example: Manage booking via dispatcher
    manage_booking("ADD", None, 2, "2026-01-26 19:00:00", 7, 3)

    # Example: Get max quantity for an order
    get_max_quantity(order_id=1)

    # Example: Show views
    print("\n-- Customer Address Details --")
    
    # Fetch all customers' addresses
    show_customer_address_details()

    # Fetch addresses for customer_id = 5
    show_customer_address_details(customer_id=5)

    print("\n-- Booking Details --")
    # Fetch all bookings
    show_booking_details()

    # Fetch booking with ID = 10
    show_booking_details(booking_id=10)

    print("\n-- Order Details --")
    # Fetch all orders
    show_order_details()

    # Fetch order with ID = 3
    show_order_details(order_id=3)

if __name__ == "__main__":
    main()
