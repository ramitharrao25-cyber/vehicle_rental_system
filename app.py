import streamlit as st
import mysql.connector
import pandas as pd


# 1. Database Connection Setup
def get_db_connection():
    try:
        conn = mysql.connector.connect(
            host="localhost",
            user="root",  # Change to your database username
            password="Rammi@1968",  # Change to your database password
            database="vehicle_rental_system"  # Change to your DB name
        )
        return conn
    except mysql.connector.Error as err:
        st.error(f"Error connecting to database: {err}")
        return None


# 2. App Styling & Header
st.set_page_config(page_title="Vehicle Rental System", layout="wide")
st.title("🚗 Vehicle Rental System Dashboard")
st.write("Manage Customers, Vehicles, Bookings, Rentals, Payments, and Maintenance.")

# 3. Sidebar Navigation
menu = ["View Customers", "Add Booking", "Vehicle Status", "Payments & Rentals"]
choice = st.sidebar.selectbox("Navigate Menu", menu)

# --- FEATURE 1: VIEW CUSTOMERS ---
if choice == "View Customers":
    st.subheader("👥 Registered Customers")

    conn = get_db_connection()
    if conn:
        cursor = conn.cursor()
        # Query to fetch customer data
        cursor.execute("SELECT customer_id, name, phone, license_number FROM Customer")
        data = cursor.fetchall()

        # Convert to Pandas DataFrame for a clean web table display
        df = pd.DataFrame(data, columns=["Customer ID", "Name", "Phone", "License Number"])
        st.dataframe(df, use_container_width=True)

        cursor.close()
        conn.close()

# --- FEATURE 2: ADD A NEW BOOKING ---
elif choice == "Add Booking":
    st.subheader("📅 Create a New Booking")

    # Form elements for User Input
    with st.form(key="booking_form"):
        booking_id = st.text_input("Booking ID")
        customer_id = st.text_input("Customer ID")
        vehicle_id = st.text_input("Vehicle ID")
        booking_date = st.date_input("Booking Date")

        submit_button = st.form_submit_button(label="Confirm Booking")

    if submit_button:
        if booking_id and customer_id and vehicle_id:
            conn = get_db_connection()
            if conn:
                try:
                    cursor = conn.cursor()
                    # SQL Query to insert frontend data into the DB
                    sql = "INSERT INTO Booking (booking_id, customer_id, vehicle_id, booking_date) VALUES (%s, %s, %s, %s)"
                    values = (booking_id, customer_id, vehicle_id, booking_date)

                    cursor.execute(sql, values)
                    conn.commit()  # Save changes to DB

                    st.success(f"🎉 Booking {booking_id} successfully created!")
                except mysql.connector.Error as err:
                    st.error(f"Failed to insert record: {err}")
                finally:
                    cursor.close()
                    conn.close()
        else:
            st.warning("Please fill out all fields before submitting.")

# --- PLACEHOLDERS FOR OTHER TABLES ---
elif choice == "Vehicle Status":
    st.subheader("🏎‍🟀 Vehicle Fleet Management")
    st.info("You can add similar display/insert functions here for the 'Vehicle' and 'Maintenance' tables.")

elif choice == "Payments & Rentals":
    st.subheader("💰 Financials & Active Rentals")
    st.info("You can add functions here to track data from the 'Rental' and 'Payment' tables.")