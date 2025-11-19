# 📊 KPIs — Proyecto 2 · SQL Avanzado · Ecommerce

Este informe recoge los indicadores clave (KPIs), insights y hallazgos obtenidos tras el proceso de limpieza, normalización y análisis avanzado del dataset ecommerce cargado en PostgreSQL.

Todos los cálculos se basan en las tablas limpias (`clean_*`) y en las vistas materializadas generadas durante el análisis.


# 1. KPIs Principales (últimos 24 meses)

|         KPI               |  Valor   |
|---------------------------|----------|
| Revenue 24 meses          | 575.84 € |
| Pedidos completados 24m   |      6   |
| Average Order Value (AOV) |  95.97 € |
| Clientes activos (24m)    |      5   |

> Los KPIs se han obtenido a partir de la vista materializada `mv_monthly_kpis` y de consultas sobre las tablas limpias.


# 2. Top Productos por Revenue (24 meses)

Basado en la vista `vw_top_products_24m`.

| Ranking |         Producto             | Revenue | Unidades vendidas |
|---------|------------------------------|---------|-------------------|
| 🥇 1º | Zapatillas Running Pro (101)   | 239.97 €|       3           |
| 🥈 2º | Zapatillas Running Basic (108) | 149.95 €|       5           |
| 🥉 3º | Sudadera Técnica (107)         | 119.97 €|       3           |
|    4º | Camiseta Técnica (102)         |  39.98 €|       2           |
|    5º | Calcetines Running (104)       |  15.98 €|       2           |
|    6º | Botella Acero 750ml (103)      |  14.99 €|       1           |

Insight: Los tres primeros productos generan el ~88% del revenue, lo que indica una alta concentración en pocos SKUs.


# 3. Performance logística: Tiempo Medio de Entrega (horas)

Basado en el archivo `TTD_medio_Xtransportador.csv`.

| Transportista | Tiempo medio de entrega |
|---------------|-------------------------|
|   Correos     |        52.28 h.         |
|   MRW         |        31.08 h.         |
|   DHL         |        28.75 h.         |
|   SEUR        |        22.25 h.         |

Insight:
- SEUR es el carrier más eficiente.  
- Correos presenta tiempos un 135% superiores a la media.  
Recomendación: revisar SLA y distribuir carga de envíos hacia MRW, DHL o SEUR.


# 4. Auditoría de calidad de datos (Data Quality Findings)

Consulta realizada sobre la relación entre `orders.total_amount` y la suma real de `order_items.line_total`.

| Order ID | Total registrado | Total calculado | Diferencia |
|----------|------------------|-----------------|-----------|
|   5005   |   107.97 €       |    119.97 €     |   12.00 € |
|   5003   |   22.98 €        |     15.98 €     |    7.00 € |

# Interpretación:
- Pedido 5005 registra menos importe del que debería → posible descuento no registrado, error de carga o modificación manual.  
- Pedido 5003 tiene más importe del que corresponde, lo que puede indicar un fallo en el dato original.


# 5. KPIs Mensuales (extracto)

Archivo exportado: `reports/query_results_csv/monthly_kpis.csv`.

> Aquí puedes añadir una tabla o gráfico en Tableau.  
> El proyecto ya contiene el CSV generado para ello.


# 6. Insights accionables del negocio

# Ventas y catálogo**
✔ Revenue muy concentrado en 3 SKUs → priorizar stock y campañas de estos productos.  
✔ Productos de ticket medio-alto dominan las ventas → oportunidad para bundles.

# Logística
✔ SEUR es el mejor carrier → priorizar envíos urgentes con ellos.  
✔ Correos es el peor → revisar contrato o limitar su uso.

# Clientes
✔ 5 clientes activos en 24m → pequeño pero estable.  
✔ AOV alto (95.97 €) → clientes con alta intención de compra.

# Data Quality
✔ 2 pedidos presentan inconsistencias → revisar origen (ETL, CSV manual, etc.).  
✔ Sistema de auditoría implementado correctamente.


# 7. SQL principales usadas para calcular KPIs

# Revenue y métricas 24m
```sql
SELECT
  SUM(total_amount) FILTER (WHERE status='completed' AND order_date >= current_date - interval '24 months') AS revenue_24m,
  COUNT(*) FILTER (WHERE status='completed' AND order_date >= current_date - interval '24 months') AS orders_24m,
  AVG(total_amount) FILTER (WHERE status='completed' AND order_date >= current_date - interval '24 months') AS aov_24m,
  COUNT(DISTINCT customer_id) FILTER (WHERE status='completed' AND order_date >= current_date - interval '24 months') AS active_customers_24m
FROM ecommerce.clean_orders;
```

# Top productos
```sql
SELECT p.product_id, p.name, SUM(oi.line_total) AS revenue
FROM ecommerce.clean_order_items oi
JOIN ecommerce.clean_orders o ON o.order_id = oi.order_id
JOIN ecommerce.clean_products p ON p.product_id = oi.product_id
WHERE o.status='completed'
GROUP BY p.product_id, p.name
ORDER BY revenue DESC
LIMIT 3;
```

# TTD por carrier
```sql
SELECT carrier, AVG(EXTRACT(EPOCH FROM (delivery_date - shipped_date))/3600) AS avg_hours_to_deliver
FROM ecommerce.clean_shipments
WHERE shipped_date IS NOT NULL AND delivery_date IS NOT NULL
GROUP BY carrier
ORDER BY avg_hours_to_deliver DESC;
```

# Auditoría de pedidos
```sql
SELECT o.order_id, o.total_amount, SUM(oi.line_total) AS computed_total, 
       (o.total_amount - SUM(oi.line_total)) AS diff
FROM ecommerce.clean_orders o
JOIN ecommerce.clean_order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.total_amount
HAVING ABS(o.total_amount - SUM(oi.line_total)) > 0.01
ORDER BY ABS(diff) DESC;

