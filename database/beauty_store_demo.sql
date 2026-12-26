-- Beauty Store. Run once in a NEW empty PostgreSQL database.
-- Demo accounts have disabled credentials. Register your own account in the app.
-- Catalog and descriptions included. Do not rerun the catalog migrations.
BEGIN;
SET LOCAL standard_conforming_strings = on;


CREATE TABLE public.brands (
    brand_id integer NOT NULL,
    name character varying(100) NOT NULL,
    country character varying(100),
    description text
);

CREATE SEQUENCE public.brands_brand_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.brands_brand_id_seq OWNED BY public.brands.brand_id;

CREATE TABLE public.cart (
    cart_id integer NOT NULL,
    user_id integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    CONSTRAINT cart_status_check CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'ordered'::character varying, 'abandoned'::character varying])::text[])))
);

CREATE SEQUENCE public.cart_cart_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cart_cart_id_seq OWNED BY public.cart.cart_id;

CREATE TABLE public.cart_items (
    cart_item_id integer NOT NULL,
    cart_id integer NOT NULL,
    variant_id integer NOT NULL,
    quantity integer NOT NULL,
    added_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT cart_items_quantity_check CHECK ((quantity > 0))
);

CREATE SEQUENCE public.cart_items_cart_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cart_items_cart_item_id_seq OWNED BY public.cart_items.cart_item_id;

CREATE TABLE public.categories (
    category_id integer NOT NULL,
    name character varying(100) NOT NULL,
    parent_id integer,
    description text
);

CREATE SEQUENCE public.categories_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.categories_category_id_seq OWNED BY public.categories.category_id;

CREATE TABLE public.ingredients (
    ingredient_id integer NOT NULL,
    name character varying(150) NOT NULL,
    description text
);

CREATE SEQUENCE public.ingredients_ingredient_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.ingredients_ingredient_id_seq OWNED BY public.ingredients.ingredient_id;

CREATE TABLE public.inventory (
    inventory_id integer NOT NULL,
    variant_id integer NOT NULL,
    quantity integer NOT NULL,
    location character varying(100),
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT inventory_quantity_check CHECK ((quantity >= 0))
);

CREATE SEQUENCE public.inventory_inventory_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.inventory_inventory_id_seq OWNED BY public.inventory.inventory_id;

CREATE TABLE public.order_items (
    order_item_id integer NOT NULL,
    order_id integer NOT NULL,
    variant_id integer NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT order_items_unit_price_check CHECK ((unit_price >= (0)::numeric))
);

CREATE SEQUENCE public.order_items_order_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.order_items_order_item_id_seq OWNED BY public.order_items.order_item_id;

CREATE TABLE public.orders (
    order_id integer NOT NULL,
    user_id integer NOT NULL,
    order_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    status character varying(30) DEFAULT 'pending'::character varying NOT NULL,
    payment_method character varying(30) NOT NULL,
    shipping_address text NOT NULL,
    total_amount numeric(10,2) NOT NULL,
    CONSTRAINT orders_payment_method_check CHECK (((payment_method)::text = ANY ((ARRAY['cash'::character varying, 'card'::character varying, 'online'::character varying])::text[]))),
    CONSTRAINT orders_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'processing'::character varying, 'shipped'::character varying, 'delivered'::character varying, 'cancelled'::character varying])::text[]))),
    CONSTRAINT orders_total_amount_check CHECK ((total_amount >= (0)::numeric))
);

CREATE SEQUENCE public.orders_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.orders_order_id_seq OWNED BY public.orders.order_id;

CREATE TABLE public.product_ingredients (
    product_id integer NOT NULL,
    ingredient_id integer NOT NULL
);

CREATE TABLE public.product_skin_concerns (
    product_id integer NOT NULL,
    concern_id integer NOT NULL
);

CREATE TABLE public.product_skin_types (
    product_id integer NOT NULL,
    skin_type_id integer NOT NULL
);

CREATE TABLE public.product_variants (
    variant_id integer NOT NULL,
    product_id integer NOT NULL,
    sku character varying(50) NOT NULL,
    volume_ml numeric(8,2),
    weight_g numeric(8,2),
    shade character varying(100),
    size character varying(50),
    price numeric(10,2) NOT NULL,
    CONSTRAINT product_variants_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT product_variants_volume_ml_check CHECK ((volume_ml > (0)::numeric)),
    CONSTRAINT product_variants_weight_g_check CHECK ((weight_g > (0)::numeric))
);

CREATE SEQUENCE public.product_variants_variant_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.product_variants_variant_id_seq OWNED BY public.product_variants.variant_id;

CREATE TABLE public.products (
    product_id integer NOT NULL,
    name character varying(200) NOT NULL,
    description text,
    brand_id integer,
    category_id integer,
    image_url text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

CREATE SEQUENCE public.products_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.products_product_id_seq OWNED BY public.products.product_id;

CREATE TABLE public.reviews (
    review_id integer NOT NULL,
    user_id integer NOT NULL,
    product_id integer NOT NULL,
    rating integer NOT NULL,
    comment text,
    review_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);

CREATE SEQUENCE public.reviews_review_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.reviews_review_id_seq OWNED BY public.reviews.review_id;

CREATE TABLE public.skin_concerns (
    concern_id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text
);

CREATE SEQUENCE public.skin_concerns_concern_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.skin_concerns_concern_id_seq OWNED BY public.skin_concerns.concern_id;

CREATE TABLE public.skin_types (
    skin_type_id integer NOT NULL,
    name character varying(50) NOT NULL,
    description text
);

CREATE SEQUENCE public.skin_types_skin_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.skin_types_skin_type_id_seq OWNED BY public.skin_types.skin_type_id;

CREATE TABLE public.users (
    user_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash text NOT NULL,
    phone_number character varying(20),
    adress text,
    role character varying(20) DEFAULT 'customer'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;

ALTER TABLE ONLY public.brands ALTER COLUMN brand_id SET DEFAULT nextval('public.brands_brand_id_seq'::regclass);

ALTER TABLE ONLY public.cart ALTER COLUMN cart_id SET DEFAULT nextval('public.cart_cart_id_seq'::regclass);

ALTER TABLE ONLY public.cart_items ALTER COLUMN cart_item_id SET DEFAULT nextval('public.cart_items_cart_item_id_seq'::regclass);

ALTER TABLE ONLY public.categories ALTER COLUMN category_id SET DEFAULT nextval('public.categories_category_id_seq'::regclass);

ALTER TABLE ONLY public.ingredients ALTER COLUMN ingredient_id SET DEFAULT nextval('public.ingredients_ingredient_id_seq'::regclass);

ALTER TABLE ONLY public.inventory ALTER COLUMN inventory_id SET DEFAULT nextval('public.inventory_inventory_id_seq'::regclass);

ALTER TABLE ONLY public.order_items ALTER COLUMN order_item_id SET DEFAULT nextval('public.order_items_order_item_id_seq'::regclass);

ALTER TABLE ONLY public.orders ALTER COLUMN order_id SET DEFAULT nextval('public.orders_order_id_seq'::regclass);

ALTER TABLE ONLY public.product_variants ALTER COLUMN variant_id SET DEFAULT nextval('public.product_variants_variant_id_seq'::regclass);

ALTER TABLE ONLY public.products ALTER COLUMN product_id SET DEFAULT nextval('public.products_product_id_seq'::regclass);

ALTER TABLE ONLY public.reviews ALTER COLUMN review_id SET DEFAULT nextval('public.reviews_review_id_seq'::regclass);

ALTER TABLE ONLY public.skin_concerns ALTER COLUMN concern_id SET DEFAULT nextval('public.skin_concerns_concern_id_seq'::regclass);

ALTER TABLE ONLY public.skin_types ALTER COLUMN skin_type_id SET DEFAULT nextval('public.skin_types_skin_type_id_seq'::regclass);

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);

INSERT INTO public.brands (brand_id, name, country, description) VALUES
('1','COSRX','South Korea','Korean skincare brand focused on skin concerns and gentle formulations'),
('2','Beauty of Joseon','South Korea','Skincare inspired by traditional Korean ingredients'),
('3','The Ordinary','Canada','Skincare brand focused on active ingredients and transparent formulations'),
('4','Anua','South Korea','Skincare brand focused on soothing and calming products'),
('5','SKIN1004','South Korea','Skincare brand known for Madagascar Centella Asiatica'),
('6','Round Lab','South Korea','Skincare brand inspired by natural ingredients'),
('7','Some By Mi','South Korea','Skincare brand focused on targeted skin solutions'),
('8','CeraVe','United States','Dermatological skincare brand focused on skin barrier care'),
('9','La Roche-Posay','France','Dermatological skincare brand'),
('10','Maybelline','United States','Decorative cosmetics and makeup brand'),
('11','L''Oreal Paris','France','Beauty brand offering skincare and decorative cosmetics'),
('12','Garnier','France','Beauty brand offering skincare and haircare products'),
('13','Real Techniques',NULL,NULL),
('14','Glossier',NULL,NULL),
('15','Joseph Joseph',NULL,NULL);

INSERT INTO public.cart (cart_id, user_id, created_at, updated_at, status) VALUES
('1','1','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','active'),
('2','2','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','active'),
('3','3','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','active'),
('4','4','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','ordered'),
('5','5','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','abandoned'),
('6','6','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','active'),
('7','7','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','active'),
('8','8','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','ordered'),
('9','9','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','active'),
('10','10','2026-12-11 20:16:57.142925','2026-12-11 20:16:57.142925','abandoned');

INSERT INTO public.cart_items (cart_item_id, cart_id, variant_id, quantity, added_at) VALUES
('1','1','1','2','2026-12-11 20:17:05.719393'),
('2','1','11','2','2026-12-11 20:17:05.719393'),
('3','2','2','3','2026-12-11 20:17:05.719393'),
('4','2','12','3','2026-12-11 20:17:05.719393'),
('5','3','3','1','2026-12-11 20:17:05.719393'),
('6','3','13','1','2026-12-11 20:17:05.719393'),
('7','4','4','2','2026-12-11 20:17:05.719393'),
('8','4','14','2','2026-12-11 20:17:05.719393'),
('9','5','5','3','2026-12-11 20:17:05.719393'),
('10','5','15','3','2026-12-11 20:17:05.719393'),
('11','6','6','1','2026-12-11 20:17:05.719393'),
('12','6','16','1','2026-12-11 20:17:05.719393'),
('13','7','7','2','2026-12-11 20:17:05.719393'),
('14','7','17','2','2026-12-11 20:17:05.719393'),
('15','8','8','3','2026-12-11 20:17:05.719393'),
('16','8','18','3','2026-12-11 20:17:05.719393'),
('17','9','9','1','2026-12-11 20:17:05.719393'),
('18','9','19','1','2026-12-11 20:17:05.719393'),
('19','10','10','2','2026-12-11 20:17:05.719393'),
('20','10','20','2','2026-12-11 20:17:05.719393');

INSERT INTO public.categories (category_id, name, parent_id, description) VALUES
('1','Skincare',NULL,'Products for facial and skin care.'),
('2','Makeup',NULL,'Decorative cosmetics.'),
('3','Tools',NULL,'Beauty accessories and cosmetic tools.'),
('4','Cleansers','1','Products for removing dirt and makeup.'),
('5','Toners','1','Toners and facial mists.'),
('6','Serums','1','Concentrated skincare products.'),
('7','Moisturizers','1','Creams and moisturizing products.'),
('8','Sunscreens','1','Products with UV protection.'),
('9','Exfoliants','1','Products for skin exfoliation.'),
('10','Masks','1','Facial masks and treatments.'),
('11','Foundation','2','Foundation and BB creams.'),
('12','Concealer','2','Products for concealing imperfections.'),
('13','Powder','2','Face setting and finishing powders.'),
('14','Blush','2','Products for adding color to cheeks.'),
('15','Lip Products','2','Lipsticks, glosses and lip tints.'),
('16','Eye Makeup','2','Products for eye makeup.'),
('17','Brushes','3','Makeup brushes.'),
('18','Sponges','3','Makeup sponges and cushions.'),
('19','Accessories','3','Cosmetic bags and beauty accessories.');

INSERT INTO public.ingredients (ingredient_id, name, description) VALUES
('1','Niacinamide','Helps regulate sebum and improve skin tone.'),
('2','Hyaluronic Acid','Helps retain moisture in the skin.'),
('3','Salicylic Acid','BHA exfoliant that helps unclog pores.'),
('4','Retinol','Vitamin A derivative used in anti-aging skincare.'),
('5','Vitamin C','Antioxidant that helps brighten skin.'),
('6','Centella Asiatica','Soothing botanical ingredient.'),
('7','Aloe Vera','Plant-derived ingredient known for its soothing properties.'),
('8','Ceramides','Lipids that support the skin barrier.'),
('9','Panthenol','Provitamin B5 that helps soothe and moisturize skin.'),
('10','Glycerin','Humectant that attracts moisture.'),
('11','Azelaic Acid','Ingredient used for uneven tone and blemish-prone skin.'),
('12','Glycolic Acid','AHA exfoliant.'),
('13','Lactic Acid','AHA that exfoliates and supports hydration.'),
('14','Peptides','Ingredients used in skin-conditioning formulations.'),
('15','Zinc','Ingredient used in products for oily skin.'),
('16','Squalane','Emollient that helps soften skin.'),
('17','Tea Tree Oil','Botanical oil used in blemish-focused products.'),
('18','Snail Mucin','Skin-conditioning ingredient.'),
('19','Green Tea Extract','Antioxidant botanical extract.'),
('20','Shea Butter','Rich emollient for dry skin.'),
('21','Tocopherol','Vitamin E antioxidant.'),
('22','Allantoin','Soothing and skin-conditioning ingredient.'),
('23','Kojic Acid','Ingredient used in products targeting uneven pigmentation.'),
('24','Urea','Moisturizing ingredient.'),
('25','Collagen','Skin-conditioning ingredient.');

INSERT INTO public.inventory (inventory_id, variant_id, quantity, location, updated_at) VALUES
('1','1','12','Bishkek Store','2026-12-11 20:16:49.209463'),
('2','2','19','Online Warehouse','2026-12-11 20:16:49.209463'),
('3','3','26','Main Warehouse','2026-12-11 20:16:49.209463'),
('4','4','33','Bishkek Store','2026-12-11 20:16:49.209463'),
('5','5','40','Online Warehouse','2026-12-11 20:16:49.209463'),
('6','6','47','Main Warehouse','2026-12-11 20:16:49.209463'),
('7','7','8','Bishkek Store','2026-12-11 20:16:49.209463'),
('8','8','15','Online Warehouse','2026-12-11 20:16:49.209463'),
('9','9','22','Main Warehouse','2026-12-11 20:16:49.209463'),
('10','10','29','Bishkek Store','2026-12-11 20:16:49.209463'),
('11','11','36','Online Warehouse','2026-12-11 20:16:49.209463'),
('12','12','43','Main Warehouse','2026-12-11 20:16:49.209463'),
('13','13','50','Bishkek Store','2026-12-11 20:16:49.209463'),
('14','14','11','Online Warehouse','2026-12-11 20:16:49.209463'),
('15','15','18','Main Warehouse','2026-12-11 20:16:49.209463'),
('16','16','25','Bishkek Store','2026-12-11 20:16:49.209463'),
('17','17','32','Online Warehouse','2026-12-11 20:16:49.209463'),
('18','18','39','Main Warehouse','2026-12-11 20:16:49.209463'),
('19','19','46','Bishkek Store','2026-12-11 20:16:49.209463'),
('20','20','7','Online Warehouse','2026-12-11 20:16:49.209463'),
('21','21','14','Main Warehouse','2026-12-11 20:16:49.209463'),
('22','22','21','Bishkek Store','2026-12-11 20:16:49.209463'),
('23','23','28','Online Warehouse','2026-12-11 20:16:49.209463'),
('24','24','35','Main Warehouse','2026-12-11 20:16:49.209463'),
('25','25','42','Bishkek Store','2026-12-11 20:16:49.209463'),
('26','26','49','Online Warehouse','2026-12-11 20:16:49.209463'),
('27','27','10','Main Warehouse','2026-12-11 20:16:49.209463'),
('28','28','17','Bishkek Store','2026-12-11 20:16:49.209463'),
('29','29','24','Online Warehouse','2026-12-11 20:16:49.209463'),
('30','30','31','Main Warehouse','2026-12-11 20:16:49.209463'),
('31','31','38','Bishkek Store','2026-12-11 20:16:49.209463'),
('32','32','45','Online Warehouse','2026-12-11 20:16:49.209463'),
('33','33','6','Main Warehouse','2026-12-11 20:16:49.209463'),
('34','34','13','Bishkek Store','2026-12-11 20:16:49.209463'),
('35','35','20','Online Warehouse','2026-12-11 20:16:49.209463'),
('36','36','27','Main Warehouse','2026-12-11 20:16:49.209463'),
('37','37','34','Bishkek Store','2026-12-11 20:16:49.209463'),
('38','38','41','Online Warehouse','2026-12-11 20:16:49.209463'),
('39','39','48','Main Warehouse','2026-12-11 20:16:49.209463'),
('40','40','9','Bishkek Store','2026-12-11 20:16:49.209463'),
('41','41','16','Online Warehouse','2026-12-11 20:16:49.209463'),
('42','42','23','Main Warehouse','2026-12-11 20:16:49.209463'),
('43','43','30','Bishkek Store','2026-12-11 20:16:49.209463'),
('44','44','37','Online Warehouse','2026-12-11 20:16:49.209463'),
('45','45','44','Main Warehouse','2026-12-11 20:16:49.209463'),
('46','46','5','Bishkek Store','2026-12-11 20:16:49.209463'),
('47','47','12','Online Warehouse','2026-12-11 20:16:49.209463'),
('48','48','19','Main Warehouse','2026-12-11 20:16:49.209463'),
('49','49','26','Bishkek Store','2026-12-11 20:16:49.209463'),
('50','50','33','Online Warehouse','2026-12-11 20:16:49.209463'),
('51','51','40','Main Warehouse','2026-12-11 20:16:49.209463'),
('52','52','47','Bishkek Store','2026-12-11 20:16:49.209463'),
('53','53','8','Online Warehouse','2026-12-11 20:16:49.209463'),
('54','54','15','Main Warehouse','2026-12-11 20:16:49.209463'),
('55','55','22','Bishkek Store','2026-12-11 20:16:49.209463'),
('56','56','29','Online Warehouse','2026-12-11 20:16:49.209463'),
('57','57','36','Main Warehouse','2026-12-11 20:16:49.209463'),
('58','58','43','Bishkek Store','2026-12-11 20:16:49.209463'),
('59','59','50','Online Warehouse','2026-12-11 20:16:49.209463'),
('60','60','11','Main Warehouse','2026-12-11 20:16:49.209463');

INSERT INTO public.order_items (order_item_id, order_id, variant_id, quantity, unit_price) VALUES
('1','1','2','2','635.00'),
('2','1','3','2','520.00'),
('3','2','4','1','670.00'),
('4','2','5','1','555.00'),
('5','3','6','2','705.00'),
('6','3','7','2','590.00'),
('7','4','8','1','740.00'),
('8','4','9','1','625.00'),
('9','5','10','2','775.00'),
('10','5','11','2','660.00'),
('11','6','12','1','810.00'),
('12','6','13','1','695.00'),
('13','7','14','2','845.00'),
('14','7','15','2','730.00'),
('15','8','16','1','880.00'),
('16','8','17','1','765.00'),
('17','9','18','2','915.00'),
('18','9','19','2','800.00'),
('19','10','20','1','950.00'),
('20','10','21','1','835.00'),
('21','11','22','2','985.00'),
('22','11','23','2','870.00'),
('23','12','24','1','1020.00'),
('24','12','25','1','905.00'),
('25','13','26','2','1055.00'),
('26','13','27','2','940.00'),
('27','14','28','1','1090.00'),
('28','14','29','1','975.00'),
('29','15','30','2','1125.00'),
('30','15','31','2','1010.00'),
('31','16','32','1','1160.00'),
('32','16','33','1','1045.00'),
('33','17','34','2','1195.00'),
('34','17','35','2','1080.00'),
('35','18','36','1','1230.00'),
('36','18','37','1','1115.00'),
('37','19','38','2','1265.00'),
('38','19','39','2','1150.00'),
('39','20','40','1','1300.00'),
('40','20','41','1','1340.00'),
('41','21','42','2','1380.00'),
('42','22','44','1','1460.00'),
('43','23','46','2','1540.00'),
('44','24','48','1','1620.00'),
('45','25','50','2','1700.00'),
('46','26','52','1','1780.00'),
('47','27','54','2','1860.00'),
('48','28','56','1','1940.00'),
('49','29','58','2','2020.00'),
('50','30','60','1','2100.00'),
('51','31','2','2','635.00'),
('52','32','4','1','670.00'),
('53','33','6','2','705.00'),
('54','34','8','1','740.00'),
('55','35','10','2','775.00'),
('56','36','12','1','810.00'),
('57','37','14','2','845.00'),
('58','38','16','1','880.00'),
('59','39','18','2','915.00'),
('60','40','20','1','950.00');

INSERT INTO public.orders (order_id, user_id, order_date, status, payment_method, shipping_address, total_amount) VALUES
('1','1','2026-12-10 20:17:15.091082','pending','cash','Demo address','2310.00'),
('2','2','2026-12-09 20:17:15.091082','processing','card','Demo address','1225.00'),
('3','3','2026-12-08 20:17:15.091082','shipped','online','Demo address','2590.00'),
('4','4','2026-12-07 20:17:15.091082','delivered','cash','Demo address','1365.00'),
('5','5','2026-12-06 20:17:15.091082','cancelled','card','Demo address','2870.00'),
('6','6','2026-12-05 20:17:15.091082','pending','online','Demo address','1505.00'),
('7','7','2026-12-04 20:17:15.091082','processing','cash','Demo address','3150.00'),
('8','8','2026-12-03 20:17:15.091082','shipped','card','Demo address','1645.00'),
('9','9','2026-12-02 20:17:15.091082','delivered','online','Demo address','3430.00'),
('10','10','2026-12-01 20:17:15.091082','cancelled','cash','Demo address','1785.00'),
('11','11','2026-11-30 20:17:15.091082','pending','card','Demo address','3710.00'),
('12','12','2026-11-29 20:17:15.091082','processing','online','Demo address','1925.00'),
('13','13','2026-11-28 20:17:15.091082','shipped','cash','Demo address','3990.00'),
('14','14','2026-11-27 20:17:15.091082','delivered','card','Demo address','2065.00'),
('15','15','2026-11-26 20:17:15.091082','cancelled','online','Demo address','4270.00'),
('16','16','2026-11-25 20:17:15.091082','pending','cash','Demo address','2205.00'),
('17','17','2026-11-24 20:17:15.091082','processing','card','Demo address','4550.00'),
('18','18','2026-11-23 20:17:15.091082','shipped','online','Demo address','2345.00'),
('19','19','2026-11-22 20:17:15.091082','delivered','cash','Demo address','4830.00'),
('20','20','2026-11-21 20:17:15.091082','cancelled','card','Demo address','2640.00'),
('21','21','2026-11-20 20:17:15.091082','pending','online','Demo address','2760.00'),
('22','22','2026-11-19 20:17:15.091082','processing','cash','Demo address','1460.00'),
('23','23','2026-11-18 20:17:15.091082','shipped','card','Demo address','3080.00'),
('24','24','2026-11-17 20:17:15.091082','delivered','online','Demo address','1620.00'),
('25','25','2026-11-16 20:17:15.091082','cancelled','cash','Demo address','3400.00'),
('26','26','2026-11-15 20:17:15.091082','pending','card','Demo address','1780.00'),
('27','27','2026-11-14 20:17:15.091082','processing','online','Demo address','3720.00'),
('28','28','2026-11-13 20:17:15.091082','shipped','cash','Demo address','1940.00'),
('29','29','2026-11-12 20:17:15.091082','delivered','card','Demo address','4040.00'),
('30','30','2026-11-11 20:17:15.091082','cancelled','online','Demo address','2100.00'),
('31','1','2026-11-10 20:17:15.091082','pending','cash','Demo address','1270.00'),
('32','2','2026-11-09 20:17:15.091082','processing','card','Demo address','670.00'),
('33','3','2026-11-08 20:17:15.091082','shipped','online','Demo address','1410.00'),
('34','4','2026-11-07 20:17:15.091082','delivered','cash','Demo address','740.00'),
('35','5','2026-11-06 20:17:15.091082','cancelled','card','Demo address','1550.00'),
('36','6','2026-11-05 20:17:15.091082','pending','online','Demo address','810.00'),
('37','7','2026-11-04 20:17:15.091082','processing','cash','Demo address','1690.00'),
('38','8','2026-11-03 20:17:15.091082','shipped','card','Demo address','880.00'),
('39','9','2026-11-02 20:17:15.091082','delivered','online','Demo address','1830.00'),
('40','10','2026-11-01 20:17:15.091082','cancelled','cash','Demo address','950.00');

INSERT INTO public.product_ingredients (product_id, ingredient_id) VALUES
('1','1'),
('1','2'),
('1','3'),
('2','2'),
('2','3'),
('2','4'),
('3','3'),
('3','4'),
('3','5'),
('4','4'),
('4','5'),
('4','6'),
('5','5'),
('5','6'),
('5','7'),
('6','6'),
('6','7'),
('6','8'),
('7','7'),
('7','8'),
('7','9'),
('8','8'),
('8','9'),
('8','10'),
('9','9'),
('9','10'),
('9','11'),
('10','10'),
('10','11'),
('10','12'),
('11','11'),
('11','12'),
('11','13'),
('12','12'),
('12','13'),
('12','14'),
('13','13'),
('13','14'),
('13','15'),
('14','14'),
('14','15'),
('14','16'),
('15','15'),
('15','16'),
('15','17'),
('16','16'),
('16','17'),
('16','18'),
('17','17'),
('17','18'),
('17','19'),
('18','18'),
('18','19'),
('18','20'),
('19','19'),
('19','20'),
('19','21'),
('20','20'),
('20','21'),
('20','22'),
('21','1'),
('21','2'),
('21','3'),
('22','2'),
('22','3'),
('22','4'),
('23','3'),
('23','4'),
('23','5'),
('24','4'),
('24','5'),
('24','6'),
('25','5'),
('25','6'),
('25','7'),
('26','6'),
('26','7'),
('26','8'),
('27','7'),
('27','8'),
('27','9'),
('28','8'),
('28','9'),
('28','10'),
('29','9'),
('29','10'),
('29','11'),
('30','10'),
('30','11'),
('30','12'),
('31','11'),
('31','12'),
('31','13'),
('32','12'),
('32','13'),
('32','14'),
('33','13'),
('33','14'),
('33','15'),
('34','14'),
('34','15'),
('34','16'),
('35','15'),
('35','16'),
('35','17'),
('36','16'),
('36','17'),
('36','18'),
('37','17'),
('37','18'),
('37','19'),
('38','18'),
('38','19'),
('38','20'),
('39','19'),
('39','20'),
('39','21'),
('40','20'),
('40','21'),
('40','22');

INSERT INTO public.product_skin_concerns (product_id, concern_id) VALUES
('1','1'),
('1','2'),
('2','2'),
('2','3'),
('3','3'),
('3','4'),
('4','4'),
('4','5'),
('5','5'),
('5','6'),
('6','6'),
('6','7'),
('7','7'),
('7','8'),
('8','1'),
('8','2'),
('9','2'),
('9','3'),
('10','3'),
('10','4'),
('11','4'),
('11','5'),
('12','5'),
('12','6'),
('13','6'),
('13','7'),
('14','7'),
('14','8'),
('15','1'),
('15','2'),
('16','2'),
('16','3'),
('17','3'),
('17','4'),
('18','4'),
('18','5'),
('19','5'),
('19','6'),
('20','6'),
('20','7'),
('21','7'),
('21','8'),
('22','1'),
('22','2'),
('23','2'),
('23','3'),
('24','3'),
('24','4'),
('25','4'),
('25','5'),
('26','5'),
('26','6'),
('27','6'),
('27','7'),
('28','7'),
('28','8'),
('29','1'),
('29','2'),
('30','2'),
('30','3'),
('31','3'),
('31','4'),
('32','4'),
('32','5'),
('33','5'),
('33','6'),
('34','6'),
('34','7'),
('35','7'),
('35','8'),
('36','1'),
('36','2'),
('37','2'),
('37','3'),
('38','3'),
('38','4'),
('39','4'),
('39','5'),
('40','5'),
('40','6');

INSERT INTO public.product_skin_types (product_id, skin_type_id) VALUES
('1','1'),
('1','2'),
('2','2'),
('2','3'),
('3','3'),
('3','4'),
('4','1'),
('4','2'),
('5','2'),
('5','3'),
('6','3'),
('6','4'),
('7','1'),
('7','2'),
('8','2'),
('8','3'),
('9','3'),
('9','4'),
('10','1'),
('10','2'),
('11','2'),
('11','3'),
('12','3'),
('12','4'),
('13','1'),
('13','2'),
('14','2'),
('14','3'),
('15','3'),
('15','4'),
('16','1'),
('16','2'),
('17','2'),
('17','3'),
('18','3'),
('18','4'),
('19','1'),
('19','2'),
('20','2'),
('20','3'),
('21','3'),
('21','4'),
('22','1'),
('22','2'),
('23','2'),
('23','3'),
('24','3'),
('24','4'),
('25','1'),
('25','2'),
('26','2'),
('26','3'),
('27','3'),
('27','4'),
('28','1'),
('28','2'),
('29','2'),
('29','3'),
('30','3'),
('30','4'),
('31','1'),
('31','2'),
('32','2'),
('32','3'),
('33','3'),
('33','4'),
('34','1'),
('34','2'),
('35','2'),
('35','3'),
('36','3'),
('36','4'),
('37','1'),
('37','2'),
('38','2'),
('38','3'),
('39','3'),
('39','4'),
('40','1'),
('40','2');

INSERT INTO public.product_variants (variant_id, product_id, sku, volume_ml, weight_g, shade, size, price) VALUES
('1','1','BS-0001-1','30.00',NULL,NULL,'Standard','485.00'),
('2','1','BS-0001-2','50.00',NULL,NULL,'Large','635.00'),
('3','2','BS-0002-1','30.00',NULL,NULL,'Standard','520.00'),
('4','2','BS-0002-2','50.00',NULL,NULL,'Large','670.00'),
('5','3','BS-0003-1','30.00',NULL,NULL,'Standard','555.00'),
('6','3','BS-0003-2','50.00',NULL,NULL,'Large','705.00'),
('7','4','BS-0004-1','30.00',NULL,NULL,'Standard','590.00'),
('8','4','BS-0004-2','50.00',NULL,NULL,'Large','740.00'),
('9','5','BS-0005-1','30.00',NULL,NULL,'Standard','625.00'),
('10','5','BS-0005-2','50.00',NULL,NULL,'Large','775.00'),
('11','6','BS-0006-1','30.00',NULL,NULL,'Standard','660.00'),
('12','6','BS-0006-2','50.00',NULL,NULL,'Large','810.00'),
('13','7','BS-0007-1','30.00',NULL,NULL,'Standard','695.00'),
('14','7','BS-0007-2','50.00',NULL,NULL,'Large','845.00'),
('15','8','BS-0008-1','30.00',NULL,NULL,'Standard','730.00'),
('16','8','BS-0008-2','50.00',NULL,NULL,'Large','880.00'),
('17','9','BS-0009-1','30.00',NULL,NULL,'Standard','765.00'),
('18','9','BS-0009-2','50.00',NULL,NULL,'Large','915.00'),
('19','10','BS-0010-1','30.00',NULL,NULL,'Standard','800.00'),
('20','10','BS-0010-2','50.00',NULL,NULL,'Large','950.00'),
('21','11','BS-0011-1','30.00',NULL,NULL,'Standard','835.00'),
('22','11','BS-0011-2','50.00',NULL,NULL,'Large','985.00'),
('23','12','BS-0012-1','30.00',NULL,NULL,'Standard','870.00'),
('24','12','BS-0012-2','50.00',NULL,NULL,'Large','1020.00'),
('25','13','BS-0013-1','30.00',NULL,NULL,'Standard','905.00'),
('26','13','BS-0013-2','50.00',NULL,NULL,'Large','1055.00'),
('27','14','BS-0014-1','30.00',NULL,NULL,'Standard','940.00'),
('28','14','BS-0014-2','50.00',NULL,NULL,'Large','1090.00'),
('29','15','BS-0015-1','30.00',NULL,NULL,'Standard','975.00'),
('30','15','BS-0015-2','50.00',NULL,NULL,'Large','1125.00'),
('31','16','BS-0016-1','30.00',NULL,NULL,'Standard','1010.00'),
('32','16','BS-0016-2','50.00',NULL,NULL,'Large','1160.00'),
('33','17','BS-0017-1','30.00',NULL,NULL,'Standard','1045.00'),
('34','17','BS-0017-2','50.00',NULL,NULL,'Large','1195.00'),
('35','18','BS-0018-1','30.00',NULL,NULL,'Standard','1080.00'),
('36','18','BS-0018-2','50.00',NULL,NULL,'Large','1230.00'),
('37','19','BS-0019-1','30.00',NULL,NULL,'Standard','1115.00'),
('38','19','BS-0019-2','50.00',NULL,NULL,'Large','1265.00'),
('39','20','BS-0020-1','30.00',NULL,NULL,'Standard','1150.00'),
('40','20','BS-0020-2','50.00',NULL,NULL,'Large','1300.00'),
('41','21','BS-0021-1','30.00',NULL,NULL,'Standard','1340.00'),
('42','22','BS-0022-1','30.00',NULL,'Natural','Standard','1380.00'),
('43','23','BS-0023-1','30.00',NULL,'Natural','Standard','1420.00'),
('44','24','BS-0024-1','30.00',NULL,'Natural','Standard','1460.00'),
('45','25','BS-0025-1','30.00',NULL,'Natural','Standard','1500.00'),
('46','26','BS-0026-1','30.00',NULL,'Natural','Standard','1540.00'),
('47','27','BS-0027-1','30.00',NULL,'Natural','Standard','1580.00'),
('48','28','BS-0028-1','30.00',NULL,'Natural','Standard','1620.00'),
('49','29','BS-0029-1','30.00',NULL,'Natural','Standard','1660.00'),
('50','30','BS-0030-1','30.00',NULL,'Natural','Standard','1700.00'),
('51','31','BS-0031-1','30.00',NULL,'Natural','Standard','1740.00'),
('52','32','BS-0032-1','30.00',NULL,'Natural','Standard','1780.00'),
('53','33','BS-0033-1','30.00',NULL,'Natural','Standard','1820.00'),
('54','34','BS-0034-1','30.00',NULL,'Natural','Standard','1860.00'),
('55','35','BS-0035-1','30.00',NULL,'Natural','Standard','1900.00'),
('56','36','BS-0036-1','30.00',NULL,'Natural','Standard','1940.00'),
('57','37','BS-0037-1','30.00',NULL,NULL,'Standard','1980.00'),
('58','38','BS-0038-1','30.00',NULL,NULL,'Standard','2020.00'),
('59','39','BS-0039-1','30.00',NULL,NULL,'Standard','2060.00'),
('60','40','BS-0040-1','30.00',NULL,NULL,'Standard','2100.00');

INSERT INTO public.products (product_id, name, description, brand_id, category_id, image_url, is_active, created_at) VALUES
('1','Low pH Good Morning Gel Cleanser','Start the morning with a low-pH gel cleanser that works into a light lather and rinses away easily. (Demo sizes, ingredients and reviews.)','1','4','/static/images/products/1.webp','t','2026-12-11 20:15:52.358771'),
('2','Micellar Cleansing Water Pink','A simple first step for taking off makeup. Sweep this micellar water across the face with a soft cotton pad. (Demo sizes, ingredients and reviews.)','12','4','/static/images/products/2.webp','t','2026-12-11 20:15:52.358771'),
('3','Foaming Cleanser','A gel cleanser that foams as you massage it into damp skin. The pump makes it easy to dispense at the sink. (Demo sizes, ingredients and reviews.)','8','4','/static/images/products/3.webp','t','2026-12-11 20:15:52.358771'),
('4','Heartleaf Pore Control Cleansing Oil','An oil cleanser for lifting makeup and sunscreen. Add a little water to turn the oil milky before rinsing. (Demo sizes, ingredients and reviews.)','4','4','/static/images/products/4.webp','t','2026-12-11 20:15:52.358771'),
('5','Heartleaf 77% Soothing Toner','A light, watery heartleaf toner to pat into freshly cleansed skin before your serum. (Demo sizes, ingredients and reviews.)','4','5','/static/images/products/5.webp','t','2026-12-11 20:15:52.358771'),
('6','1025 Dokdo Toner','A water-light toner that slips easily into a layered routine. Pat it onto clean skin before adding serum or moisturizer. (Demo sizes, ingredients and reviews.)','6','5','/static/images/products/6.webp','t','2026-12-11 20:15:52.358771'),
('7','Retinol 0.5% in Squalane','A 0.5% retinol formula in a squalane base for an oil-based step in your evening routine. (Demo sizes, ingredients and reviews.)','3','6','/static/images/products/7.webp','t','2026-12-11 20:15:52.358771'),
('8','Hyalu B5 Serum','A hydrating serum with hyaluronic acid and vitamin B5. The dropper makes it easy to dispense a few drops at a time. (Demo sizes, ingredients and reviews.)','9','6','/static/images/products/8.webp','t','2026-12-11 20:15:52.358771'),
('9','Niacinamide 10% + Zinc 1%','A water-based serum pairing 10% niacinamide with 1% zinc. Its light texture layers easily under moisturizer. (Demo sizes, ingredients and reviews.)','3','6','/static/images/products/9.webp','t','2026-12-11 20:15:52.358771'),
('10','The Vitamin C 23 Serum','A concentrated 23% vitamin C serum in a compact dropper bottle for a brightening step in your routine. (Demo sizes, ingredients and reviews.)','1','6','/static/images/products/10.webp','t','2026-12-11 20:15:52.358771'),
('11','Dynasty Cream','A rich face cream with a soft, dewy finish. Smooth it over your serum as the last moisturizing step. (Demo sizes, ingredients and reviews.)','2','7','/static/images/products/11.webp','t','2026-12-11 20:15:52.358771'),
('12','Hydrium Green Tea Aqua Soothing Gel Cream','A green tea gel cream with a light, cooling texture for days when you prefer a fresh finish. (Demo sizes, ingredients and reviews.)','1','7','/static/images/products/12.webp','t','2026-12-11 20:15:52.358771'),
('13','Moisturizing Cream','A rich moisturizer for face and body. The thick cream spreads easily over dry areas such as elbows and knees. (Demo sizes, ingredients and reviews.)','8','7','/static/images/products/13.webp','t','2026-12-11 20:15:52.358771'),
('14','Madagascar Centella Soothing Cream','A lightweight centella gel cream that adds a layer of moisture without a heavy finish. (Demo sizes, ingredients and reviews.)','5','7','/static/images/products/14.webp','t','2026-12-11 20:15:52.358771'),
('15','Birch Juice Moisturizing Sunscreen SPF50+','A moisturizing SPF50+ sunscreen with a creamy texture for the last step of your morning skincare routine. (Demo sizes, ingredients and reviews.)','6','8','/static/images/products/15.webp','t','2026-12-11 20:15:52.358771'),
('16','Relief Sun Rice + Probiotics SPF50+','Rice and probiotics feature in this creamy SPF50+ sunscreen. Its light texture makes it easy to layer under makeup. (Demo sizes, ingredients and reviews.)','2','8','/static/images/products/16.webp','t','2026-12-11 20:15:52.358771'),
('17','Lactic Acid 10% + HA','A liquid exfoliating serum that pairs 10% lactic acid with hyaluronic acid in a dropper bottle. (Demo sizes, ingredients and reviews.)','3','9','/static/images/products/17.webp','t','2026-12-11 20:15:52.358771'),
('18','Glycolic Acid 7% Exfoliating Toner','A 7% glycolic acid exfoliating toner with a narrow dispensing tip for applying the liquid to a cotton pad. (Demo sizes, ingredients and reviews.)','3','9','/static/images/products/18.webp','t','2026-12-11 20:15:52.358771'),
('19','AHA BHA PHA 30 Days Miracle Toner','A liquid exfoliating toner that brings AHA, BHA and PHA together in one step. (Demo sizes, ingredients and reviews.)','7','9','/static/images/products/19.webp','t','2026-12-11 20:15:52.358771'),
('20','Advanced Snail Mucin Power Sheet Mask','A single sheet mask soaked in snail mucin essence. Unfold it and smooth the sheet over the contours of your face. (Demo sizes, ingredients and reviews.)','1','10','/static/images/products/20.webp','t','2026-12-11 20:15:52.358771'),
('21','Centella Asiatica Calming Mask','A centella sheet mask for a quiet pause between cleansing and moisturizing. (Demo sizes, ingredients and reviews.)','2','10','/static/images/products/21.webp','t','2026-12-11 20:15:52.358771'),
('22','True Match Nude Tinted Serum','A fluid tinted serum for a sheer wash of color. Blend a few drops over the face for a natural, luminous finish. (Demo sizes, ingredients and reviews.)','11','11','/static/images/products/22.webp','t','2026-12-11 20:15:52.358771'),
('23','Fit Me Matte + Poreless Foundation','A liquid foundation with a matte finish. Start with a thin layer and build coverage where you want it. (Demo sizes, ingredients and reviews.)','10','11','/static/images/products/23.webp','t','2026-12-11 20:15:52.358771'),
('24','Dream Fresh BB Cream','A lightweight BB cream for a sheer, fresh finish. Blend with fingertips for a quick everyday base. (Demo sizes, ingredients and reviews.)','10','11','/static/images/products/24.webp','t','2026-12-11 20:15:52.358771'),
('25','Instant Age Rewind Eraser Concealer','The rounded sponge applicator lets you place concealer under the eyes or around the nose before blending. (Demo sizes, ingredients and reviews.)','10','12','/static/images/products/25.webp','t','2026-12-11 20:15:52.358771'),
('26','Infallible Full Wear Concealer','A full-coverage liquid concealer with a wide wand. Dot it onto small areas and soften the edges with a sponge. (Demo sizes, ingredients and reviews.)','11','12','/static/images/products/26.webp','t','2026-12-11 20:15:52.358771'),
('27','Fit Me Matte + Poreless Powder','A pressed powder compact for setting foundation and touching up shine while you are out. (Demo sizes, ingredients and reviews.)','10','13','/static/images/products/27.webp','t','2026-12-11 20:15:52.358771'),
('28','Fit Me Loose Finishing Powder','A loose finishing powder to dust over makeup with a fluffy brush for a soft, even finish. (Demo sizes, ingredients and reviews.)','10','13','/static/images/products/28.webp','t','2026-12-11 20:15:52.358771'),
('29','Fit Me Blush Rose','A rose-toned powder blush for a subtle flush. Sweep it over the cheeks and build the color in light layers. (Demo sizes, ingredients and reviews.)','10','14','/static/images/products/29.webp','t','2026-12-11 20:15:52.358771'),
('30','True Match Blush','A powder blush that blends across the cheeks for a soft wash of color. (Demo sizes, ingredients and reviews.)','11','14','/static/images/products/30.webp','t','2026-12-11 20:15:52.358771'),
('31','Color Sensational Creamy Mattes Lipstick','A classic lipstick bullet with a creamy glide and a matte finish. Use the angled tip to trace the lip line. (Demo sizes, ingredients and reviews.)','10','15','/static/images/products/31.webp','t','2026-12-11 20:15:52.358771'),
('32','Lifter Gloss','A glossy lip color with a wide applicator. Wear it alone or layer it over lipstick for extra shine. (Demo sizes, ingredients and reviews.)','10','15','/static/images/products/32.webp','t','2026-12-11 20:15:52.358771'),
('33','Rouge Signature Matte Lip Stain','A fluid lip tint that leaves a thin veil of matte color. The pointed applicator helps define the edges. (Demo sizes, ingredients and reviews.)','11','15','/static/images/products/33.webp','t','2026-12-11 20:15:52.358771'),
('34','TattooStudio Gel Pencil','A gel eyeliner pencil for tracing the lash line. Keep the line crisp or soften it for a smoky look. (Demo sizes, ingredients and reviews.)','10','16','/static/images/products/34.webp','t','2026-12-11 20:15:52.358771'),
('35','Voluminous Lash Paradise Mascara','A black mascara with a full brush for a bold, voluminous lash look. (Demo sizes, ingredients and reviews.)','11','16','/static/images/products/35.webp','t','2026-12-11 20:15:52.358771'),
('36','Brow Fast Sculpt','A compact brow gel with a small spoolie for brushing hairs into place and shaping the arch. (Demo sizes, ingredients and reviews.)','10','16','/static/images/products/36.webp','t','2026-12-11 20:15:52.358771'),
('37','Expert Face Brush','A rounded, densely packed brush for buffing liquid or cream foundation into the skin. (Demo sizes, ingredients and reviews.)','13','17','/static/images/products/37.webp','t','2026-12-11 20:15:52.358771'),
('38','Miracle Complexion Sponge','A makeup sponge with a flat edge for broad areas and a pointed tip for blending around the nose and eyes. (Demo sizes, ingredients and reviews.)','13','18','/static/images/products/38.webp','t','2026-12-11 20:15:52.358771'),
('39','The Beauty Bag','A zippered pink pouch that keeps makeup, brushes and daily essentials together in your bag. (Demo sizes, ingredients and reviews.)','14','19','/static/images/products/39.webp','t','2026-12-11 20:15:52.358771'),
('40','Viva Cosmetic Organiser','A countertop organizer with open compartments for upright products and a drawer for smaller accessories. (Demo sizes, ingredients and reviews.)','15','19','/static/images/products/40.webp','t','2026-12-11 20:15:52.358771');

INSERT INTO public.reviews (review_id, user_id, product_id, rating, comment, review_date) VALUES
('1','1','1','4','Sample review for the store demo.','2026-12-09 20:17:40.97271'),
('2','2','2','5','Sample review for the store demo.','2026-12-07 20:17:40.97271'),
('3','3','3','3','Sample review for the store demo.','2026-12-05 20:17:40.97271'),
('4','4','4','4','Sample review for the store demo.','2026-12-03 20:17:40.97271'),
('5','5','5','5','Sample review for the store demo.','2026-12-01 20:17:40.97271'),
('6','6','6','3','Sample review for the store demo.','2026-11-29 20:17:40.97271'),
('7','7','7','4','Sample review for the store demo.','2026-11-27 20:17:40.97271'),
('8','8','8','5','Sample review for the store demo.','2026-11-25 20:17:40.97271'),
('9','9','9','3','Sample review for the store demo.','2026-11-23 20:17:40.97271'),
('10','10','10','4','Sample review for the store demo.','2026-11-21 20:17:40.97271'),
('11','11','11','5','Sample review for the store demo.','2026-11-19 20:17:40.97271'),
('12','12','12','3','Sample review for the store demo.','2026-11-17 20:17:40.97271'),
('13','13','13','4','Sample review for the store demo.','2026-11-15 20:17:40.97271'),
('14','14','14','5','Sample review for the store demo.','2026-11-13 20:17:40.97271'),
('15','15','15','3','Sample review for the store demo.','2026-11-11 20:17:40.97271'),
('16','16','16','4','Sample review for the store demo.','2026-11-09 20:17:40.97271'),
('17','17','17','5','Sample review for the store demo.','2026-11-07 20:17:40.97271'),
('18','18','18','3','Sample review for the store demo.','2026-11-05 20:17:40.97271'),
('19','19','19','4','Sample review for the store demo.','2026-11-03 20:17:40.97271'),
('20','20','20','5','Sample review for the store demo.','2026-11-01 20:17:40.97271'),
('21','21','21','3','Sample review for the store demo.','2026-10-30 20:17:40.97271'),
('22','22','22','4','Sample review for the store demo.','2026-10-28 20:17:40.97271'),
('23','23','23','5','Sample review for the store demo.','2026-10-26 20:17:40.97271'),
('24','24','24','3','Sample review for the store demo.','2026-10-24 20:17:40.97271'),
('25','25','25','4','Sample review for the store demo.','2026-10-22 20:17:40.97271'),
('26','26','26','5','Sample review for the store demo.','2026-10-20 20:17:40.97271'),
('27','27','27','3','Sample review for the store demo.','2026-10-18 20:17:40.97271'),
('28','28','28','4','Sample review for the store demo.','2026-10-16 20:17:40.97271'),
('29','29','29','5','Sample review for the store demo.','2026-10-14 20:17:40.97271'),
('30','30','30','3','Sample review for the store demo.','2026-10-12 20:17:40.97271');

INSERT INTO public.skin_concerns (concern_id, name, description) VALUES
('1','Acne','Pimples and inflammatory skin breakouts.'),
('2','Comedones','Clogged pores, including open and closed comedones.'),
('3','Post-acne','Dark marks and scars left after acne.'),
('4','Redness','Visible redness and skin irritation.'),
('5','Dryness','Lack of moisture in the skin.'),
('6','Blackheads','Dark clogged pores, usually on the nose and chin.'),
('7','Sensitivity','Skin that reacts easily to external factors.'),
('8','Uneven texture','Rough or uneven skin surface.');

INSERT INTO public.skin_types (skin_type_id, name, description) VALUES
('1','Dry','Skin that often feels tight and may have flaky areas.'),
('2','Oily','Skin that produces excess sebum and may look shiny.'),
('3','Combination','Skin with both oily and dry areas.'),
('4','Normal','Balanced skin without excessive oiliness or dryness.');

INSERT INTO public.users (user_id, first_name, last_name, email, password_hash, phone_number, adress, role, created_at) VALUES
('1','Demo','Customer 1','demo1@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('2','Demo','Customer 2','demo2@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('3','Demo','Customer 3','demo3@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('4','Demo','Customer 4','demo4@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('5','Demo','Customer 5','demo5@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('6','Demo','Customer 6','demo6@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('7','Demo','Customer 7','demo7@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('8','Demo','Customer 8','demo8@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('9','Demo','Customer 9','demo9@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('10','Demo','Customer 10','demo10@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('11','Demo','Customer 11','demo11@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('12','Demo','Customer 12','demo12@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('13','Demo','Customer 13','demo13@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('14','Demo','Customer 14','demo14@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('15','Demo','Customer 15','demo15@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('16','Demo','Customer 16','demo16@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('17','Demo','Customer 17','demo17@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('18','Demo','Customer 18','demo18@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('19','Demo','Customer 19','demo19@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('20','Demo','Customer 20','demo20@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('21','Demo','Customer 21','demo21@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('22','Demo','Customer 22','demo22@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('23','Demo','Customer 23','demo23@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('24','Demo','Customer 24','demo24@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('25','Demo','Customer 25','demo25@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('26','Demo','Customer 26','demo26@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('27','Demo','Customer 27','demo27@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('28','Demo','Customer 28','demo28@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('29','Demo','Customer 29','demo29@example.invalid','!',NULL,NULL,'customer','2026-01-01'),
('30','Demo','Customer 30','demo30@example.invalid','!',NULL,NULL,'customer','2026-01-01');

SELECT pg_catalog.setval('public.brands_brand_id_seq', 15, true);

SELECT pg_catalog.setval('public.cart_cart_id_seq', 10, true);

SELECT pg_catalog.setval('public.cart_items_cart_item_id_seq', 20, true);

SELECT pg_catalog.setval('public.categories_category_id_seq', 19, true);

SELECT pg_catalog.setval('public.ingredients_ingredient_id_seq', 25, true);

SELECT pg_catalog.setval('public.inventory_inventory_id_seq', 60, true);

SELECT pg_catalog.setval('public.order_items_order_item_id_seq', 60, true);

SELECT pg_catalog.setval('public.orders_order_id_seq', 40, true);

SELECT pg_catalog.setval('public.product_variants_variant_id_seq', 60, true);

SELECT pg_catalog.setval('public.products_product_id_seq', 40, true);

SELECT pg_catalog.setval('public.reviews_review_id_seq', 30, true);

SELECT pg_catalog.setval('public.skin_concerns_concern_id_seq', 8, true);

SELECT pg_catalog.setval('public.skin_types_skin_type_id_seq', 4, true);

SELECT pg_catalog.setval('public.users_user_id_seq', 30, true);

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_name_key UNIQUE (name);

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_pkey PRIMARY KEY (brand_id);

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (cart_item_id);

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_pkey PRIMARY KEY (cart_id);

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);

ALTER TABLE ONLY public.ingredients
    ADD CONSTRAINT ingredients_name_key UNIQUE (name);

ALTER TABLE ONLY public.ingredients
    ADD CONSTRAINT ingredients_pkey PRIMARY KEY (ingredient_id);

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_pkey PRIMARY KEY (inventory_id);

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_item_id);

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (order_id);

ALTER TABLE ONLY public.product_ingredients
    ADD CONSTRAINT product_ingredients_pkey PRIMARY KEY (product_id, ingredient_id);

ALTER TABLE ONLY public.product_skin_concerns
    ADD CONSTRAINT product_skin_concerns_pkey PRIMARY KEY (product_id, concern_id);

ALTER TABLE ONLY public.product_skin_types
    ADD CONSTRAINT product_skin_types_pkey PRIMARY KEY (product_id, skin_type_id);

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_pkey PRIMARY KEY (variant_id);

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_sku_key UNIQUE (sku);

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (review_id);

ALTER TABLE ONLY public.skin_concerns
    ADD CONSTRAINT skin_concerns_name_key UNIQUE (name);

ALTER TABLE ONLY public.skin_concerns
    ADD CONSTRAINT skin_concerns_pkey PRIMARY KEY (concern_id);

ALTER TABLE ONLY public.skin_types
    ADD CONSTRAINT skin_types_name_key UNIQUE (name);

ALTER TABLE ONLY public.skin_types
    ADD CONSTRAINT skin_types_pkey PRIMARY KEY (skin_type_id);

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT unique_user_product_review UNIQUE (user_id, product_id);

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_fkey FOREIGN KEY (cart_id) REFERENCES public.cart(cart_id) ON DELETE RESTRICT;

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_variant_id_fkey FOREIGN KEY (variant_id) REFERENCES public.product_variants(variant_id);

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE RESTRICT;

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.categories(category_id);

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT fk_product_variants_product FOREIGN KEY (product_id) REFERENCES public.products(product_id) ON DELETE RESTRICT;

ALTER TABLE ONLY public.inventory
    ADD CONSTRAINT inventory_variant_id_fkey FOREIGN KEY (variant_id) REFERENCES public.product_variants(variant_id) ON DELETE RESTRICT;

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(order_id);

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_variant_id_fkey FOREIGN KEY (variant_id) REFERENCES public.product_variants(variant_id);

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE RESTRICT;

ALTER TABLE ONLY public.product_ingredients
    ADD CONSTRAINT product_ingredients_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.ingredients(ingredient_id);

ALTER TABLE ONLY public.product_ingredients
    ADD CONSTRAINT product_ingredients_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);

ALTER TABLE ONLY public.product_skin_concerns
    ADD CONSTRAINT product_skin_concerns_concern_id_fkey FOREIGN KEY (concern_id) REFERENCES public.skin_concerns(concern_id);

ALTER TABLE ONLY public.product_skin_concerns
    ADD CONSTRAINT product_skin_concerns_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);

ALTER TABLE ONLY public.product_skin_types
    ADD CONSTRAINT product_skin_types_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);

ALTER TABLE ONLY public.product_skin_types
    ADD CONSTRAINT product_skin_types_skin_type_id_fkey FOREIGN KEY (skin_type_id) REFERENCES public.skin_types(skin_type_id);

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_brand_id_fkey FOREIGN KEY (brand_id) REFERENCES public.brands(brand_id) ON DELETE RESTRICT;

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(category_id) ON DELETE RESTRICT;

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


COMMIT;
SELECT (SELECT count(*) FROM public.products) AS products,
       (SELECT count(*) FROM public.product_variants) AS variants,
       (SELECT count(*) FROM public.brands) AS brands;
