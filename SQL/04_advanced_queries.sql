SET search_path TO ecommerce;

/* 1. REVENUE & PERFORMANCE BÁSICO */

/*1.1 Revenue total histórico */
SELECT SUM(total_amount) AS total_revenue
FROM clean_orders
WHERE status = 'completed';

/* 1.2 Revenue por año */
SELECT DATE_PART('year', order_date) AS year,
       SUM(total_amount) AS revenue
FROM clean_orders
WHERE status = 'completed'
GROUP BY year
ORDER BY year;

/* 1.3 Revenue por mes (últimos 24 meses) */
SELECT DATE_TRUNC('month', order_date) AS month,
       SUM(total_amount) AS revenue
FROM clean_orders
WHERE status='completed'
  AND order_date >= CURRENT_DATE - INTERVAL '24 months'
GROUP BY month
ORDER BY month;

/*1.4 AOV (Average Order Value) */
SELECT AVG(total_amount)::numeric(10,2) AS aov
FROM clean_orders
WHERE status='completed';

/* 2. CLIENTES — ANÁLISIS AVANZADO */

/* 2.1 Top 5 clientes por revenue */
SELECT c.customer_id,
       c.name,
       SUM(o.total_amount) AS customer_revenue
FROM clean_orders o
JOIN clean_customers c ON c.customer_id = o.customer_id
WHERE o.status='completed'
GROUP BY c.customer_id, c.name
ORDER BY customer_revenue DESC
LIMIT 5;

/* 2.2 Clientes con más pedidos */
SELECT customer_id,
       COUNT(*) AS total_orders
FROM clean_orders
WHERE status='completed'
GROUP BY customer_id
ORDER BY total_orders DESC;

/* 2.3 Clientes inactivos (sin pedidos completados) */
SELECT c.customer_id, c.name
FROM clean_customers c
LEFT JOIN clean_orders o ON o.customer_id = c.customer_id AND o.status='completed'
WHERE o.order_id IS NULL;

/* 3. PRODUCTOS — VENTAS Y MÁRGENES */

/* 3.1 Revenue por producto */
SELECT p.product_id,
       p.name,
       SUM(oi.line_total) AS revenue
FROM clean_order_items oi
JOIN clean_products p ON p.product_id = oi.product_id
JOIN clean_orders o ON o.order_id = oi.order_id
WHERE o.status='completed'
GROUP BY p.product_id, p.name
ORDER BY revenue DESC;

/* 3.2 Margen bruto por producto */
SELECT p.product_id,
       p.name,
       SUM(oi.qty * (p.price - p.cost)) AS gross_margin
FROM clean_order_items oi
JOIN clean_products p ON p.product_id = oi.product_id
JOIN clean_orders o ON o.order_id = oi.order_id
WHERE o.status='completed'
GROUP BY p.product_id, p.name
ORDER BY gross_margin DESC;

/* 3.3 Productos sin ventas */
SELECT p.product_id, p.name
FROM clean_products p
LEFT JOIN clean_order_items oi ON oi.product_id = p.product_id
LEFT JOIN clean_orders o ON o.order_id = oi.order_id AND o.status='completed'
WHERE oi.order_item_id IS NULL;

/* 4. LOGÍSTICA — ENVÍOS Y PERFORMANCE */

/* 4.1 Tiempo medio de entrega por carrier (horas) */
SELECT
  carrier,
  AVG(EXTRACT(EPOCH FROM (delivery_date - shipped_date))/3600)::numeric(10,2) AS avg_hours
FROM clean_shipments
WHERE shipped_date IS NOT NULL AND delivery_date IS NOT NULL
GROUP BY carrier
ORDER BY avg_hours ASC;

/* 4.2 Envíos con retraso superior a 72h */
SELECT *
FROM clean_shipments
WHERE EXTRACT(EPOCH FROM (delivery_date - shipped_date))/3600 > 72;

/* 4.3 Tasa de entregas a tiempo (<48h) */
SELECT
  COUNT(*) FILTER (WHERE EXTRACT(EPOCH FROM (delivery_date - shipped_date))/3600 <= 48) * 100.0 /
  COUNT(*) AS pct_on_time
FROM clean_shipments
WHERE shipped_date IS NOT NULL AND delivery_date IS NOT NULL;

/* 5. INVENTARIO — STOCK & ROTACIÓN */

/* 5.1 Stock total por warehouse */
SELECT warehouse_id,
       SUM(stock) AS total_stock
FROM clean_inventory
GROUP BY warehouse_id;

/* 5.2 Productos sin stock */
SELECT product_id
FROM clean_inventory
WHERE stock = 0;

/* 6. CALIDAD DEL DATO (DATA QUALITY) */

/* 6.1 Pedidos con inconsistencias detectadas */
SELECT 
  o.order_id,
  o.total_amount,
  SUM(oi.line_total) AS computed_total,
  o.total_amount - SUM(oi.line_total) AS diff
FROM clean_orders o
JOIN clean_order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.total_amount
HAVING ABS(o.total_amount - SUM(oi.line_total)) > 0.01
ORDER BY ABS(o.total_amount - SUM(oi.line_total)) DESC;

/* 6.2 Emails duplicados */
SELECT email, COUNT(*)
FROM clean_customers
GROUP BY email
HAVING COUNT(*) > 1;

/* 7. COHORTES (retención por mes de signup) */

SELECT
  DATE_TRUNC('month', signup_date) AS cohort_month,
  COUNT(*) AS new_customers
FROM clean_customers
GROUP BY cohort_month
ORDER BY cohort_month;

/* 8. FUNNEL ANALYSIS */

/* Orden → pago completado */
SELECT
  COUNT(*) FILTER (WHERE status='created') AS created,
  COUNT(*) FILTER (WHERE status='completed') AS completed,
  COUNT(*) FILTER (WHERE status='cancelled') AS cancelled
FROM clean_orders;


/* 9. ANÁLISIS HORARIO */


/* 9.1 Hora con más ventas */
SELECT DATE_PART('hour', order_date) AS hour,
       SUM(total_amount) AS revenue
FROM clean_orders
WHERE status='completed'
GROUP BY hour
ORDER BY revenue DESC;

/* 10. VISTAS (SI QUIERES MATERIALIZAR) */


/* Revenue por mes (vista) */
CREATE OR REPLACE VIEW vw_revenue_by_month AS
SELECT DATE_TRUNC('month', order_date) AS month,
       SUM(total_amount) AS revenue
FROM clean_orders
WHERE status='completed'
GROUP BY month
ORDER BY month;

