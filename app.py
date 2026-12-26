import os
from functools import wraps
from decimal import Decimal
from flask import Flask, render_template, request, redirect, url_for, session, flash, abort
import psycopg2
from psycopg2.extras import RealDictCursor
from werkzeug.security import generate_password_hash, check_password_hash
from dotenv import load_dotenv

load_dotenv()
app = Flask(__name__)
app.secret_key = os.environ["SECRET_KEY"]
def db():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME", "beauty_store"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        cursor_factory=RealDictCursor
    )

def query(sql, params=(), one=False):
    conn = db()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            if cur.description is not None:
                result = cur.fetchone() if one else cur.fetchall()
            else:
                result = None
        conn.commit()
        return result
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()
def login_required(fn):
    @wraps(fn)
    def wrapped(*args, **kwargs):
        if not session.get("user_id"):
            flash("Please sign in to continue.", "warning")
            return redirect(url_for("login", next=request.path))
        return fn(*args, **kwargs)
    return wrapped

def admin_required(fn):
    @wraps(fn)
    @login_required
    def wrapped(*args, **kwargs):
        user = query("SELECT role FROM users WHERE user_id=%s", (session["user_id"],), one=True)
        if not user or user["role"] != "admin":
            abort(403)
        return fn(*args, **kwargs)
    return wrapped

def current_cart(cur, user_id):
    cur.execute("""
        SELECT cart_id FROM cart
        WHERE user_id=%s AND status='active'
        ORDER BY cart_id DESC LIMIT 1
    """, (user_id,))
    row = cur.fetchone()
    if row:
        return row["cart_id"]
    cur.execute("""
        INSERT INTO cart (user_id, status) VALUES (%s, 'active')
        RETURNING cart_id
    """, (user_id,))
    return cur.fetchone()["cart_id"]

@app.context_processor
def inject_user():
    return {"logged_user": session.get("user_name"), "logged_role": session.get("role")}

@app.route("/")
def home():
    products = query("""
        SELECT p.product_id, p.name, p.description, p.image_url,
               b.name AS brand, MIN(pv.price) AS price,
               COALESCE(SUM(i.quantity),0)::int AS stock
        FROM products p
        LEFT JOIN brands b ON b.brand_id=p.brand_id
        LEFT JOIN product_variants pv ON pv.product_id=p.product_id
        LEFT JOIN inventory i ON i.variant_id=pv.variant_id
        WHERE p.is_active=TRUE
        GROUP BY p.product_id, b.name
        ORDER BY p.product_id DESC LIMIT 8
    """)
    categories = query("SELECT category_id,name FROM categories WHERE parent_id IS NULL ORDER BY name")
    return render_template("index.html", products=products, categories=categories)

@app.route("/shop")
def shop():
    search = request.args.get("search", "").strip()
    brand = request.args.get("brand", "").strip()
    category = request.args.get("category", "").strip()
    skin_type = request.args.get("skin_type", "").strip()
    sql = """
        SELECT p.product_id,p.name,p.description,p.image_url,b.name AS brand,
               MIN(pv.price) AS price, COALESCE(SUM(i.quantity),0)::int AS stock
        FROM products p
        LEFT JOIN brands b ON b.brand_id=p.brand_id
        LEFT JOIN product_variants pv ON pv.product_id=p.product_id
        LEFT JOIN inventory i ON i.variant_id=pv.variant_id
        WHERE p.is_active=TRUE
    """
    params=[]
    if search:
        sql += " AND (p.name ILIKE %s OR b.name ILIKE %s OR p.description ILIKE %s)"
        params += [f"%{search}%",f"%{search}%",f"%{search}%"]
    if brand.isdigit():
        sql += " AND p.brand_id=%s"; params.append(int(brand))
    if category.isdigit():
        sql += " AND p.category_id=%s"; params.append(int(category))
    if skin_type.isdigit():
        sql += """ AND EXISTS (SELECT 1 FROM product_skin_types pst
                    WHERE pst.product_id=p.product_id AND pst.skin_type_id=%s) """
        params.append(int(skin_type))
    sql += " GROUP BY p.product_id,b.name ORDER BY p.name"
    products=query(sql,tuple(params))
    brands=query("SELECT brand_id,name FROM brands ORDER BY name")
    categories=query("SELECT category_id,name FROM categories ORDER BY name")
    skin_types=query("SELECT skin_type_id,name FROM skin_types ORDER BY name")
    return render_template("shop.html",products=products,brands=brands,categories=categories,
                           skin_types=skin_types,search=search,selected_brand=brand,
                           selected_category=category,selected_skin_type=skin_type)

@app.route("/product/<int:product_id>", methods=["GET","POST"])
def product_detail(product_id):
    product=query("""
        SELECT p.product_id,p.name,p.description,p.image_url,b.name AS brand,
               c.name AS category
        FROM products p LEFT JOIN brands b ON b.brand_id=p.brand_id
        LEFT JOIN categories c ON c.category_id=p.category_id
        WHERE p.product_id=%s AND p.is_active=TRUE
    """,(product_id,),one=True)
    if not product: abort(404)
    variants=query("""
        SELECT pv.variant_id,pv.sku,pv.volume_ml,pv.weight_g,pv.shade,pv.size,pv.price,
               COALESCE(SUM(i.quantity),0)::int AS stock
        FROM product_variants pv LEFT JOIN inventory i ON i.variant_id=pv.variant_id
        WHERE pv.product_id=%s GROUP BY pv.variant_id ORDER BY pv.variant_id
    """,(product_id,))
    ingredients=query("""
        SELECT ing.name FROM ingredients ing
        JOIN product_ingredients pi ON pi.ingredient_id=ing.ingredient_id
        WHERE pi.product_id=%s ORDER BY ing.name
    """,(product_id,))
    reviews=query("""
        SELECT r.rating,r.comment,r.review_date,u.first_name
        FROM reviews r JOIN users u ON u.user_id=r.user_id
        WHERE r.product_id=%s ORDER BY r.review_date DESC
    """,(product_id,))
    if request.method=="POST":
        if not session.get("user_id"):
            flash("Register or sign in before leaving a review.","warning")
            return redirect(url_for("login"))
        try:
            rating=int(request.form.get("rating",""))
            comment=request.form.get("comment","").strip()
            if rating not in range(1,6): raise ValueError
            query("INSERT INTO reviews(user_id,product_id,rating,comment) VALUES(%s,%s,%s,%s)",
                  (session["user_id"],product_id,rating,comment))
            flash("Your review has been published.","success")
        except ValueError:
            flash("Choose a rating from 1 to 5.","danger")
        return redirect(url_for("product_detail",product_id=product_id))
    return render_template("product_detail.html",product=product,variants=variants,
                           ingredients=ingredients,reviews=reviews)

@app.route("/register",methods=["GET","POST"])
def register():
    if request.method=="POST":
        first=request.form.get("first_name","").strip()
        last=request.form.get("last_name","").strip()
        email=request.form.get("email","").strip().lower()
        password=request.form.get("password","")
        phone=request.form.get("phone_number","").strip()
        address=request.form.get("adress","").strip()
        if not all([first,last,email,password]) or len(password)<8:
            flash("Complete all required fields. Password must contain at least 8 characters.","danger")
            return render_template("register.html")
        try:
            user=query("""
                INSERT INTO users(first_name,last_name,email,password_hash,phone_number,adress)
                VALUES(%s,%s,%s,%s,%s,%s)
                RETURNING user_id,first_name,role
            """,(first,last,email,generate_password_hash(password, method="pbkdf2:sha256:600000"),phone or None,address or None),one=True)
            session.update(user_id=user["user_id"],user_name=user["first_name"],role=user["role"])
            flash("Account created successfully.","success")
            return redirect(url_for("home"))
        except psycopg2.errors.UniqueViolation:
            flash("An account with this email already exists. Please sign in.","warning")
        except psycopg2.Error:
            flash("Could not create account. Check the form and database connection.","danger")
    return render_template("register.html")

@app.route("/login",methods=["GET","POST"])
def login():
    if request.method=="POST":
        email=request.form.get("email","").strip().lower()
        password=request.form.get("password","")
        user=query("SELECT user_id,first_name,password_hash,role FROM users WHERE email=%s",(email,),one=True)
        if user and check_password_hash(user["password_hash"],password):
            session.clear()
            session.update(user_id=user["user_id"],user_name=user["first_name"],role=user["role"])
            flash("Welcome back.","success")
            target=request.args.get("next")
            return redirect(target if target and target.startswith("/") else url_for("home"))
        flash("Invalid email or password.","danger")
    return render_template("login.html")

@app.route("/logout")
def logout():
    session.clear()
    flash("You have signed out.","success")
    return redirect(url_for("home"))

@app.route("/cart")
@login_required
def cart():
    conn=db()
    try:
        with conn.cursor() as cur:
            cart_id=current_cart(cur,session["user_id"])
            cur.execute("""
                SELECT ci.cart_item_id,ci.quantity,pv.variant_id,pv.price,pv.sku,
                       p.name,p.image_url,pv.shade,pv.size,pv.volume_ml,
                       COALESCE(SUM(i.quantity),0)::int AS stock
                FROM cart_items ci
                JOIN product_variants pv ON pv.variant_id=ci.variant_id
                JOIN products p ON p.product_id=pv.product_id
                LEFT JOIN inventory i ON i.variant_id=pv.variant_id
                WHERE ci.cart_id=%s
                GROUP BY ci.cart_item_id,pv.variant_id,p.product_id
                ORDER BY ci.cart_item_id
            """,(cart_id,))
            items=cur.fetchall()
        conn.commit()
    finally: conn.close()
    total=sum((x["price"]*x["quantity"] for x in items),Decimal("0.00"))
    return render_template("cart.html",items=items,total=total)

@app.route("/cart/add/<int:variant_id>",methods=["POST"])
@login_required
def add_to_cart(variant_id):
    quantity=max(1,min(int(request.form.get("quantity",1)),20))
    conn=db()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT variant_id FROM product_variants WHERE variant_id=%s",(variant_id,))
            if not cur.fetchone(): abort(404)
            cart_id=current_cart(cur,session["user_id"])
            cur.execute("""
                SELECT cart_item_id FROM cart_items WHERE cart_id=%s AND variant_id=%s
            """,(cart_id,variant_id))
            row=cur.fetchone()
            if row:
                cur.execute("UPDATE cart_items SET quantity=quantity+%s WHERE cart_item_id=%s",
                            (quantity,row["cart_item_id"]))
            else:
                cur.execute("INSERT INTO cart_items(cart_id,variant_id,quantity) VALUES(%s,%s,%s)",
                            (cart_id,variant_id,quantity))
            cur.execute("UPDATE cart SET updated_at=CURRENT_TIMESTAMP WHERE cart_id=%s",(cart_id,))
        conn.commit()
        flash("Product added to your bag.","success")
    except Exception:
        conn.rollback()
        flash("Could not add this product to the bag.","danger")
    finally: conn.close()
    return redirect(request.referrer or url_for("shop"))

@app.route("/cart/update/<int:item_id>",methods=["POST"])
@login_required
def update_cart(item_id):
    try: qty=int(request.form.get("quantity",1))
    except ValueError: qty=1
    conn=db()
    try:
        with conn.cursor() as cur:
            cart_id=current_cart(cur,session["user_id"])
            if qty<=0:
                cur.execute("DELETE FROM cart_items WHERE cart_item_id=%s AND cart_id=%s",(item_id,cart_id))
            else:
                cur.execute("UPDATE cart_items SET quantity=%s WHERE cart_item_id=%s AND cart_id=%s",
                            (min(qty,50),item_id,cart_id))
        conn.commit()
    finally: conn.close()
    return redirect(url_for("cart"))

@app.route("/checkout",methods=["GET","POST"])
@login_required
def checkout():
    if request.method=="POST":
        address=request.form.get("shipping_address","").strip()
        payment=request.form.get("payment_method","")
        if not address or payment not in ("cash","card","online"):
            flash("Enter a delivery address and choose a payment method.","danger")
            return redirect(url_for("checkout"))
        conn=db()
        try:
            with conn.cursor() as cur:
                cart_id=current_cart(cur,session["user_id"])
                cur.execute("""
                    SELECT ci.variant_id,ci.quantity,pv.price,
                           COALESCE(SUM(i.quantity),0)::int AS stock
                    FROM cart_items ci JOIN product_variants pv ON pv.variant_id=ci.variant_id
                    LEFT JOIN inventory i ON i.variant_id=pv.variant_id
                    WHERE ci.cart_id=%s
                    GROUP BY ci.variant_id,ci.quantity,pv.price

                """,(cart_id,))
                rows=cur.fetchall()
                if not rows: raise ValueError("Your bag is empty.")
                for row in rows:
                    if row["stock"] < row["quantity"]:
                        raise ValueError("One or more products do not have enough stock.")
                total=sum((r["price"]*r["quantity"] for r in rows),Decimal("0.00"))
                cur.execute("""
                    INSERT INTO orders(user_id,payment_method,shipping_address,total_amount)
                    VALUES(%s,%s,%s,%s) RETURNING order_id
                """,(session["user_id"],payment,address,total))
                order_id=cur.fetchone()["order_id"]
                for row in rows:
                    cur.execute("""
                        INSERT INTO order_items(order_id,variant_id,quantity,unit_price)
                        VALUES(%s,%s,%s,%s)
                    """,(order_id,row["variant_id"],row["quantity"],row["price"]))
                    cur.execute("""
                        UPDATE inventory SET quantity=quantity-%s,updated_at=CURRENT_TIMESTAMP
                        WHERE variant_id=%s AND quantity >= %s
                    """,(row["quantity"],row["variant_id"],row["quantity"]))
                    if cur.rowcount != 1: raise ValueError("Stock changed. Please try again.")
                cur.execute("DELETE FROM cart_items WHERE cart_id=%s",(cart_id,))
                cur.execute("UPDATE cart SET status='ordered',updated_at=CURRENT_TIMESTAMP WHERE cart_id=%s",(cart_id,))
            conn.commit()
            flash(f"Order #{order_id} placed successfully.","success")
            return redirect(url_for("my_orders"))
        except ValueError as e:
            conn.rollback()
            flash(str(e),"warning")
        except Exception:
            conn.rollback()
            flash("Order could not be placed. Please try again.","danger")
        finally: conn.close()
    user=query("SELECT adress FROM users WHERE user_id=%s",(session["user_id"],),one=True)
    return render_template("checkout.html",saved_address=(user or {}).get("adress") or "")

@app.route("/account")
@login_required
def account():
    user=query("""
        SELECT user_id,first_name,last_name,email,phone_number,adress,created_at
        FROM users WHERE user_id=%s
    """,(session["user_id"],),one=True)
    return render_template("account.html",user=user)

@app.route("/orders")
@login_required
def my_orders():
    orders=query("""
        SELECT order_id,order_date,status,payment_method,shipping_address,total_amount
        FROM orders WHERE user_id=%s ORDER BY order_date DESC
    """,(session["user_id"],))
    return render_template("orders.html",orders=orders)

@app.route("/admin")
@admin_required
def admin():
    stats=query("""
        SELECT (SELECT COUNT(*) FROM products) AS products,
               (SELECT COUNT(*) FROM users WHERE role='customer') AS customers,
               (SELECT COUNT(*) FROM orders) AS orders,
               (SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE status <> 'cancelled') AS revenue
    """,one=True)
    recent=query("""
        SELECT o.order_id,o.order_date,o.status,o.total_amount,u.first_name,u.last_name
        FROM orders o JOIN users u ON u.user_id=o.user_id
        ORDER BY o.order_date DESC LIMIT 12
    """)
    inventory=query("""
        SELECT p.name,pv.sku,COALESCE(SUM(i.quantity),0)::int AS stock
        FROM product_variants pv JOIN products p ON p.product_id=pv.product_id
        LEFT JOIN inventory i ON i.variant_id=pv.variant_id
        GROUP BY p.name,pv.variant_id ORDER BY stock ASC LIMIT 12
    """)
    return render_template("admin.html",stats=stats,recent=recent,inventory=inventory)

@app.route("/admin/orders/<int:order_id>",methods=["POST"])
@admin_required
def update_order_status(order_id):
    status=request.form.get("status")
    allowed={"pending","processing","shipped","delivered","cancelled"}
    if status not in allowed: abort(400)
    query("UPDATE orders SET status=%s WHERE order_id=%s",(status,order_id))
    flash("Order status updated.","success")
    return redirect(url_for("admin"))

@app.route("/about")
def about(): return render_template("about.html")

@app.route("/contact")
def contact(): return render_template("contact.html")

@app.errorhandler(403)
def forbidden(e): return render_template("message.html",title="Access denied",message="You do not have permission to view this page."),403

@app.errorhandler(404)
def not_found(e): return render_template("message.html",title="Page not found",message="The page you are looking for does not exist."),404
from reports import register_reports
register_reports(app, db, admin_required)
if __name__=="__main__":
    app.run(debug=True)
