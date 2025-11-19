CREATE SCHEMA IF NOT EXISTS ecommerce;

/*CUSTOMERS*/
CREATE TABLE IF NOT EXISTS ecommerce.customers (
  customer_id BIGINT PRIMARY KEY,
  name TEXT,
  email TEXT,
  signup_date DATE,
  region TEXT,
  status TEXT DEFAULT 'active'
);

/*PRODUCTS*/
CREATE TABLE IF NOT EXISTS ecommerce.products (
  product_id BIGINT PRIMARY KEY,
  name TEXT,
  category TEXT,
  price NUMERIC(12,2) CHECK (price >= 0),
  cost NUMERIC(12,2) CHECK (cost >= 0),
  active BOOLEAN DEFAULT TRUE
);

/*ORDERS*/
CREATE TABLE IF NOT EXISTS ecommerce.orders (
  order_id BIGINT PRIMARY KEY,
  customer_id BIGINT REFERENCES ecommerce.customers(customer_id),
  order_date TIMESTAMP,
  status TEXT,
  shipping_method TEXT,
  total_amount NUMERIC(14,2) DEFAULT 0
);

/*ORDER ITEMS*/
CREATE TABLE IF NOT EXISTS ecommerce.order_items (
  order_item_id BIGINT PRIMARY KEY,
  order_id BIGINT REFERENCES ecommerce.orders(order_id),
  product_id BIGINT REFERENCES ecommerce.products(product_id),
  qty INT,
  unit_price NUMERIC(12,2),
  line_total NUMERIC(14,2)
);

/*SHIPMENTS*/
CREATE TABLE IF NOT EXISTS ecommerce.shipments (
  shipment_id BIGINT PRIMARY KEY,
  order_id BIGINT REFERENCES ecommerce.orders(order_id),
  shipped_date TIMESTAMP,
  carrier TEXT,
  delivery_date TIMESTAMP,
  shipping_cost NUMERIC(10,2)
);

/*PAYMENTS*/
CREATE TABLE IF NOT EXISTS ecommerce.payments (
  payment_id BIGINT PRIMARY KEY,
  order_id BIGINT REFERENCES ecommerce.orders(order_id),
  method TEXT,
  amount NUMERIC(12,2),
  paid_date TIMESTAMP,
  status TEXT
);

/* PRODUCT REVIEWS*/
CREATE TABLE IF NOT EXISTS ecommerce.product_reviews (
  review_id BIGINT PRIMARY KEY,
  product_id BIGINT REFERENCES ecommerce.products(product_id),
  customer_id BIGINT REFERENCES ecommerce.customers(customer_id),
  rating INT,
  review_date DATE,
  review_text TEXT
);

/*INVENTOR*/
CREATE TABLE IF NOT EXISTS ecommerce.inventory (
  product_id BIGINT REFERENCES ecommerce.products(product_id),
  warehouse_id INT,
  stock INT,
  last_restock_date DATE,
  PRIMARY KEY (product_id, warehouse_id)
);

/*INDEXES*/
CREATE INDEX IF NOT EXISTS idx_orders_customer ON ecommerce.orders(customer_id, order_date DESC);
CREATE INDEX IF NOT EXISTS idx_order_items_product ON ecommerce.order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_products_category ON ecommerce.products(category);
