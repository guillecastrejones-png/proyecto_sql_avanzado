SET search_path TO ecommerce;

DROP TABLE IF EXISTS clean_customers;
CREATE TABLE clean_customers AS
SELECT
  customer_id,
  trim(name) AS name,
  lower(trim(NULLIF(email,''))) AS email,
  signup_date,
  initcap(trim(region)) AS region,
  COALESCE(NULLIF(trim(status),''),'active') AS status
FROM ecommerce.customers;

DROP TABLE IF EXISTS clean_products;
CREATE TABLE clean_products AS
SELECT
  product_id,
  trim(name) AS name,
  initcap(trim(category)) AS category,
  price,
  cost,
  COALESCE(active, TRUE) AS active
FROM ecommerce.products;

DROP TABLE IF EXISTS clean_orders;
CREATE TABLE clean_orders AS
SELECT
  order_id,
  customer_id,
  order_date,
  COALESCE(NULLIF(trim(status),''),'created') AS status,
  trim(shipping_method) AS shipping_method,
  total_amount,
  (customer_id IS NULL) AS missing_customer_flag
FROM ecommerce.orders;

DROP TABLE IF EXISTS clean_order_items;
CREATE TABLE clean_order_items AS
SELECT
  order_item_id,
  order_id,
  product_id,
  qty,
  unit_price,
  COALESCE(line_total, qty * unit_price) AS line_total
FROM ecommerce.order_items;

DROP TABLE IF EXISTS clean_shipments;
CREATE TABLE clean_shipments AS
SELECT
  shipment_id,
  order_id,
  shipped_date,
  initcap(trim(carrier)) AS carrier,
  delivery_date,
  shipping_cost
FROM ecommerce.shipments;

DROP TABLE IF EXISTS clean_payments;
CREATE TABLE clean_payments AS
SELECT
  payment_id,
  order_id,
  lower(trim(method)) AS method,
  amount,
  paid_date,
  status
FROM ecommerce.payments;

DROP TABLE IF EXISTS clean_product_reviews;
CREATE TABLE clean_product_reviews AS
SELECT
  review_id,
  product_id,
  customer_id,
  rating,
  review_date,
  review_text
FROM ecommerce.product_reviews;

DROP TABLE IF EXISTS clean_inventory;
CREATE TABLE clean_inventory AS
SELECT
  product_id,
  warehouse_id,
  stock,
  last_restock_date
FROM ecommerce.inventory;

/* AUDITORÍA pedidos inconsistentes*/
SELECT 
  o.order_id,
  o.total_amount,
  SUM(oi.line_total) AS computed_total,
  o.total_amount - SUM(oi.line_total) AS diff
FROM clean_orders o
JOIN clean_order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.total_amount
HAVING ABS(o.total_amount - SUM(oi.line_total)) > 0.01;
