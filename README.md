# Beauty Store — Database Final Project

**Author** · Kasiet Dokturbaeva

Beauty Store is a university project that connects a Flask storefront to PostgreSQL. Customers can compare cosmetics, choose a product variant and place an order. Administrators can update order statuses and explore sales and inventory through six SQL reports.

The demo includes **40 products, 60 variants and 15 brands**. Sizes, ingredients and reviews are illustrative. Checkout simulates payment and processes no real transactions.

## Run locally

These commands use macOS or Linux. Install Git, Python 3 with pip and venv, and PostgreSQL. Start PostgreSQL and make sure you have a database role that can create tables in your demo database.

### 1. Download the project and install dependencies

```bash
git clone https://github.com/dk14006-gif/beauty-store-final-project.git
cd beauty-store-final-project
python3 -m venv venv
source venv/bin/activate
python -m pip install -r requirements.txt
```

Run all subsequent terminal commands from this directory with the environment active. Flask uses Jinja2 for HTML templates, Werkzeug for password hashing, psycopg2 for SQL queries and python-dotenv for local settings.

### 2. Load the demo database once

In pgAdmin, create an **empty** database named `beauty_store_test`. Right-click it, open **Query Tool** and confirm the connection name. Open [database/beauty_store_demo.sql](database/beauty_store_demo.sql) and execute the entire file once. The final result should show 40 products, 60 variants and 15 brands.

If you prefer the command line, use the following instead of pgAdmin. Replace YOUR_ROLE with your PostgreSQL username.

```bash
createdb -h localhost -U YOUR_ROLE beauty_store_test
psql -h localhost -U YOUR_ROLE -d beauty_store_test -v ON_ERROR_STOP=1 -f database/beauty_store_demo.sql
```

The dump includes the catalog and descriptions. If you already imported it successfully, continue to step 3.

### 3. Configure Flask

Create a file named `.env` beside [app.py](app.py). Replace the example credentials with your own.

```dotenv
DB_HOST=localhost
DB_PORT=5432
DB_NAME=beauty_store_test
DB_USER=YOUR_ROLE
DB_PASSWORD=YOUR_LOCAL_PASSWORD
```

For a new setup, run this command **once** to append a random session key to the file.

```bash
python -c 'import secrets; print("SECRET_KEY=" + secrets.token_hex(32))' >> .env
```

If you already have a local configuration, keep your existing key and check the database name. Keep credentials and the key out of Git.

### 4. Check the reports and start the server

```bash
python -m reports.check
python app.py
```

The check runs six read-only queries, loads the report template, checks the route and verifies that anonymous requests are blocked. Expect `6 reports OK. Anonymous access blocked.` The report module is already connected. Skip the manual integration steps in the reports folder.

Open [the storefront](http://127.0.0.1:5000/). Use the development server locally only. Press Ctrl+C to stop it.

### 5. Create a local administrator

The imported accounts have disabled credentials. [Register](http://127.0.0.1:5000/register) a new account with a password of at least eight characters. To try the customer workflow first, visit [Shop](http://127.0.0.1:5000/shop), add a variant to the bag, check out and open **My orders**.

For administrator access, open Query Tool in the same demo database. Replace the example email with the lowercase email you just registered.

```sql
UPDATE public.users
SET role = 'admin'
WHERE email = 'your-demo-account@example.com'
RETURNING user_id, email, role;
```

Confirm that exactly one row shows your account. If no row appears, check the email and database name. Sign out and sign back in to refresh the navigation. Open [Admin dashboard](http://127.0.0.1:5000/admin) and select **Store reports**.

## Administrator reports

Each tab on [Store reports](http://127.0.0.1:5000/admin/reports) runs a query from [reports.sql](reports/reports.sql). Select **Download CSV** to export the current result with column headings.

| Report | Question answered |
| --- | --- |
| Best sellers | Which products rank highest by units sold in each category, excluding cancelled orders? |
| Category tree | How many active products belong to each category, including its subcategories? |
| Brand prices | How do product counts and prices vary by brand? |
| Order status | How many orders fall into each status by month? |
| Sales and reviews | Which products have sales, reviews, both or neither? |
| Stock audit | Which variants need restocking or a check of their inventory record or SKU? |

The reports use joins, aggregates, recursive common table expressions, window functions and set operations. Additional exercises are available in [practice.sql](reports/practice.sql) and [transfer.psql](reports/transfer.psql). Neither is required for startup.

## How the database works

The schema groups 17 tables by responsibility.

| Area | Tables |
| --- | --- |
| Catalog | `brands`, `categories`, `products`, `product_variants`, `inventory` |
| Ingredients | `ingredients`, `product_ingredients` |
| Skin profiles | `skin_types`, `skin_concerns`, `product_skin_types`, `product_skin_concerns` |
| Customers and feedback | `users`, `reviews` |
| Shopping and checkout | `cart`, `cart_items`, `orders`, `order_items` |

A product can have several variants with different prices and stock levels. Linking tables let products share ingredients, skin types and concerns. Primary and foreign keys connect the records.

During checkout the application checks availability, calculates the total, creates the order and its line items, updates inventory and clears the cart in a transaction. Order items retain the unit price used at checkout.

## Verification checklist

- **Search** — Enter `L'Oreal` in Shop. The demo catalog returns four products. The search passes values separately through psycopg2 parameters. The apostrophe checks ordinary text handling and does not establish application-wide security.
- **Customer access** — Use a separate customer account to open `/admin`. Expect an access denial. Check that the same account cannot download a report from `/admin/reports?report=0&csv=1`.
- **Checkout** — Order one item, check the order history and confirm the stock change for the selected variant. Submit a product rating and review.
- **Administration** — Change a demo order status, save and reload. Open Best sellers and compare the downloaded CSV with the displayed rows. Counts may change after new orders.
