# Beauty Store — Database Final Project

## Author
Kasiet Dokturbaeva

## Project Description

Beauty Store is a web-based e-commerce application
designed for selling cosmetics and skincare products.

The main objective of this project is to demonstrate
relational database management and integration
with a functional web application using PostgreSQL
and Python Flask.

## Technologies Used

- Python
- Flask
- PostgreSQL
- Psycopg2
- HTML5
- CSS3
- Jinja2
- Werkzeug
- Python-dotenv

## Main Features

### Customer Features

- User registration and authentication
- Product catalog
- Product search
- Filtering by brand, category and skin type
- Product details and ingredients
- Shopping cart management
- Automatic price calculation
- Order placement
- Order history
- Product reviews and ratings
- Inventory availability tracking

### Administrator Features

- Admin dashboard
- Product statistics
- Customer statistics
- Order management
- Revenue statistics
- Order status updates

## Database Structure

The PostgreSQL database consists of 17 tables:

1. brands
2. cart
3. cart_items
4. categories
5. ingredients
6. inventory
7. order_items
8. orders
9. product_ingredients
10. product_skin_concerns
11. product_skin_types
12. product_variants
13. products
14. reviews
15. skin_concerns
16. skin_types
17. users

## Database Concepts

- Relational database design
- Primary and foreign keys
- One-to-many relationships
- Many-to-many relationships
- CRUD operations
- SQL JOIN operations
- Aggregate functions
- Filtering and sorting
- Database constraints
- Transaction management
- Data integrity

## Security

- Password hashing
- User authentication
- Role-based access control
- Parameterized SQL queries
- Environment variables for database credentials
- Restricted access to the administrator dashboard

## Installation and Setup

### 1. Prerequisites

- Python 3
- PostgreSQL
- pip

### 2. Create a virtual environment

```bash
python3 -m venv venv
source venv/bin/activate
```

### 3. Install dependencies

```bash
python3 -m pip install -r requirements.txt
```

### 4. Database setup

Create a PostgreSQL database named beauty_store.

Import the provided SQL database dump into
the newly created database.

### 5. Environment configuration

Create a .env file in the project root directory.

Configure the PostgreSQL connection credentials
and application secret key according to app.py.

### 6. Run the application

```bash
python3 app.py
```

Open the application in your browser:

http://127.0.0.1:5000

## Business Logic

When a customer places an order, the application:

1. Checks product availability.
2. Calculates the total amount.
3. Creates an order.
4. Stores order items.
5. Updates inventory quantities.
6. Clears the shopping cart.

## Testing

The following functionality has been manually tested:

- User registration and login
- Product search and filtering
- Shopping cart operations
- Order placement
- Inventory updates
- Product reviews
- Administrator dashboard
- Order status management
- Customer access restrictions

## Payment Information

Payment methods are implemented for educational
and demonstration purposes only.
No real financial transactions are processed.

## Project Purpose

This project was developed as a university
database management final project to demonstrate
the practical application of SQL, relational
database design and backend development.