-- Olist Brazilian E-Commerce, loaded as published (Kaggle olistbr/brazilian-ecommerce, v2).
-- Table names drop the "olist_" prefix and "_dataset" suffix; column names are kept
-- exactly as published, typos included (product_name_lenght). Every table, column and row
-- of the published dataset is kept. The olist schema is never modified after loading:
-- changed versions of the data are built from it in a schema of their own.
--
-- The schema is "olist", not "public": Supabase's Data API exposes "public" by default.

DROP SCHEMA IF EXISTS olist CASCADE;
CREATE SCHEMA olist;

CREATE TABLE olist.customers (
    customer_id              text PRIMARY KEY,
    customer_unique_id       text NOT NULL,
    customer_zip_code_prefix text NOT NULL,
    customer_city            text NOT NULL,
    customer_state           text NOT NULL
);

-- Several rows per zip prefix, and exact duplicates exist: no key.
CREATE TABLE olist.geolocation (
    geolocation_zip_code_prefix text NOT NULL,
    geolocation_lat             double precision NOT NULL,
    geolocation_lng             double precision NOT NULL,
    geolocation_city            text NOT NULL,
    geolocation_state           text NOT NULL
);

CREATE TABLE olist.sellers (
    seller_id              text PRIMARY KEY,
    seller_zip_code_prefix text NOT NULL,
    seller_city            text NOT NULL,
    seller_state           text NOT NULL
);

-- No foreign key to the translation table: some categories have no translation.
CREATE TABLE olist.products (
    product_id                 text PRIMARY KEY,
    product_category_name      text,
    product_name_lenght        integer,
    product_description_lenght integer,
    product_photos_qty         integer,
    product_weight_g           integer,
    product_length_cm          integer,
    product_height_cm          integer,
    product_width_cm           integer
);

CREATE TABLE olist.product_category_name_translation (
    product_category_name         text PRIMARY KEY,
    product_category_name_english text NOT NULL
);

CREATE TABLE olist.orders (
    order_id                      text PRIMARY KEY,
    customer_id                   text NOT NULL REFERENCES olist.customers,
    order_status                  text NOT NULL,
    order_purchase_timestamp      timestamp NOT NULL,
    order_approved_at             timestamp,
    order_delivered_carrier_date  timestamp,
    order_delivered_customer_date timestamp,
    order_estimated_delivery_date timestamp NOT NULL
);

CREATE TABLE olist.order_items (
    order_id            text NOT NULL REFERENCES olist.orders,
    order_item_id       integer NOT NULL,
    product_id          text NOT NULL REFERENCES olist.products,
    seller_id           text NOT NULL REFERENCES olist.sellers,
    shipping_limit_date timestamp NOT NULL,
    price               numeric NOT NULL,
    freight_value       numeric NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE olist.order_payments (
    order_id             text NOT NULL REFERENCES olist.orders,
    payment_sequential   integer NOT NULL,
    payment_type         text NOT NULL,
    payment_installments integer NOT NULL,
    payment_value        numeric NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
);

-- review_id is not unique in the published data: no primary key.
CREATE TABLE olist.order_reviews (
    review_id               text NOT NULL,
    order_id                text NOT NULL REFERENCES olist.orders,
    review_score            integer NOT NULL,
    review_comment_title    text,
    review_comment_message  text,
    review_creation_date    timestamp NOT NULL,
    review_answer_timestamp timestamp NOT NULL
);
