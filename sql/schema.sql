-- Olist OLTP Schema
-- Drop order matters: children before parents
-- Creation order matters: parents before children

-- ============================================================
-- INDEPENDENT TABLES (no foreign key dependencies)
-- ============================================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id          VARCHAR(32)  PRIMARY KEY,
    customer_unique_id   VARCHAR(32)  NOT NULL,
    customer_zip_code_prefix VARCHAR(10),
    customer_city        VARCHAR(100),
    customer_state       CHAR(2)
);

CREATE TABLE IF NOT EXISTS products (
    product_id                  VARCHAR(32)  PRIMARY KEY,
    product_category_name       VARCHAR(100),
    product_name_lenght         SMALLINT     CHECK (product_name_lenght >= 0),
    product_description_lenght  SMALLINT     CHECK (product_description_lenght >= 0),
    product_photos_qty          SMALLINT     CHECK (product_photos_qty >= 0),
    product_weight_g            INTEGER      CHECK (product_weight_g >= 0),
    product_length_cm           SMALLINT     CHECK (product_length_cm >= 0),
    product_height_cm           SMALLINT     CHECK (product_height_cm >= 0),
    product_width_cm            SMALLINT     CHECK (product_width_cm >= 0)
);

CREATE TABLE IF NOT EXISTS sellers (
    seller_id                VARCHAR(32)  PRIMARY KEY,
    seller_zip_code_prefix   VARCHAR(10),
    seller_city              VARCHAR(100),
    seller_state             CHAR(2)
);

-- Translation table has no FK dependency — load it early
CREATE TABLE IF NOT EXISTS product_category_translation (
    product_category_name         VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100) NOT NULL
);

-- Geolocation: no unique key (multiple lat/lng per zip prefix is intentional)
CREATE TABLE IF NOT EXISTS geolocation (
    geolocation_zip_code_prefix  VARCHAR(10),
    geolocation_lat              DOUBLE PRECISION,
    geolocation_lng              DOUBLE PRECISION,
    geolocation_city             VARCHAR(100),
    geolocation_state            CHAR(2)
);
CREATE INDEX IF NOT EXISTS idx_geolocation_zip ON geolocation(geolocation_zip_code_prefix);

-- ============================================================
-- ORDERS (depends on customers)
-- ============================================================

CREATE TABLE IF NOT EXISTS orders (
    order_id                       VARCHAR(32)  PRIMARY KEY,
    customer_id                    VARCHAR(32)  NOT NULL REFERENCES customers(customer_id),
    order_status                   VARCHAR(20)  NOT NULL CHECK
                                                    (order_status IN ('delivered', 'shipped', 'canceled', 
                                                    'unavailable', 'invoiced', 'processing', 'created', 
                                                    'approved')),
    order_purchase_timestamp       TIMESTAMP,
    order_approved_at              TIMESTAMP,
    order_delivered_carrier_date   TIMESTAMP,
    order_delivered_customer_date  TIMESTAMP,
    order_estimated_delivery_date  TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id    ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status         ON orders(order_status);
CREATE INDEX IF NOT EXISTS idx_orders_purchase_ts    ON orders(order_purchase_timestamp);

-- ============================================================
-- ORDER CHILDREN (all depend on orders)
-- ============================================================

CREATE TABLE IF NOT EXISTS order_items (
    order_id             VARCHAR(32)   NOT NULL REFERENCES orders(order_id),
    order_item_id        SMALLINT      NOT NULL,
    product_id           VARCHAR(32)   NOT NULL REFERENCES products(product_id),
    seller_id            VARCHAR(32)   NOT NULL REFERENCES sellers(seller_id),
    shipping_limit_date  TIMESTAMP,
    price                NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    freight_value        NUMERIC(10,2) NOT NULL CHECK (freight_value >= 0),
    PRIMARY KEY (order_id, order_item_id)
);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_order_items_seller_id  ON order_items(seller_id);

CREATE TABLE IF NOT EXISTS order_payments (
    order_id              VARCHAR(32)   NOT NULL REFERENCES orders(order_id),
    payment_sequential    SMALLINT      NOT NULL,
    payment_type          VARCHAR(20)   NOT NULL,
    payment_installments  SMALLINT      CHECK (payment_installments >= 0),
    payment_value         NUMERIC(10,2) NOT NULL CHECK (payment_value >= 0),
    PRIMARY KEY (order_id, payment_sequential)
);
CREATE INDEX IF NOT EXISTS idx_order_payments_order_id ON order_payments(order_id);

CREATE TABLE IF NOT EXISTS order_reviews (
    review_id                VARCHAR(32)  PRIMARY KEY,
    order_id                 VARCHAR(32)  NOT NULL REFERENCES orders(order_id),
    review_score             SMALLINT     NOT NULL CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title     VARCHAR(255),
    review_comment_message   TEXT,
    review_creation_date     TIMESTAMP,
    review_answer_timestamp  TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_order_reviews_order_id ON order_reviews(order_id);
