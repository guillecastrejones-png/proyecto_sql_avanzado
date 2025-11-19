# **README — Proyecto 2 · SQL Avanzado · Ecommerce Analytics**

# Proyecto 2 — Análisis de Datos Ecommerce (SQL Avanzado)

Este proyecto forma parte de mi portfolio como Analista de Datos.
Incluye el diseño de un esquema relacional, la ingesta de datos desde CSV, un pipeline completo de limpieza (ETL), creación de vistas materializadas, auditoría de calidad, KPI reporting y análisis avanzado mediante SQL.

**Tecnologías utilizadas:**

* PostgreSQL
* pgAdmin / psql
* VSCode
* CSV
* Git & GitHub
* Google Sheets (para visualización final)


# 1. Objetivo del proyecto

Simular un entorno real de ecommerce y demostrar dominio técnico en:

* Diseño de Base de Datos
* SQL intermedio/avanzado
* Limpieza de datos (ETL)
* Validación y auditoría
* Construcción de KPIs
* Consultas analíticas
* Exportación para visualización

El proyecto se centra al 100% en **SQL avanzado**, sin scripting en Python en esta fase.


# 2. Estructura del repositorio

```
.
├── sql/
│   ├── 00_schema_create.sql        → Creación del esquema y tablas
│   ├── 01_load_data.sql            → Carga desde CSV (psql)
│   ├── 02_data_cleaning.sql        → Pipeline ETL hacia tablas clean_*
│   └── 04_advanced_queries.sql     → 20+ queries avanzadas
│
├── data/
│   └── raw/                        → CSV originales
│
├── reports/
│   ├── query_results_csv/          → KPIs exportados
│   └── KPIs.md                     → Informe profesional de análisis
│
└── README.md                       
```


# 3. Esquema y Modelo de Datos (resumen)

El esquema `ecommerce` contiene:

# **Tablas base (raw)**

* customers
* products
* orders
* order_items
* shipments
* payments
* product_reviews
* inventory

# **Tablas limpias (`clean_*`) generadas por ETL**

Tras aplicar validaciones, normalización, casting y control de calidad:

* clean_customers
* clean_products
* clean_orders
* clean_order_items
* clean_shipments
* clean_payments
* clean_product_reviews
* clean_inventory

# **Vistas de análisis**

* `mv_monthly_kpis` → Vista materializada (KPIs mensuales)
* `vw_top_products_24m` → Top productos últimos 24 meses
* `vw_top_products_alltime` → Top productos histórico


# 4. ETL — Proceso de Limpieza y Normalización

El script `02_data_cleaning.sql` realiza:

# ✔ Normalización

* Emails en minúsculas
* Trim de espacios
* Corrección de fechas en múltiples formatos
* Regiones capitalizadas
* Estados normalizados

# ✔ Control de calidad

* Precios negativos → reemplazo por 0
* Costes negativos → reemplazo por 0
* Cantidades nulas → reemplazo por 0
* Line_total recalculado si es incorrecto

# ✔ Auditoría

* Marca pedidos con diferencias entre total_amount y suma real
* Crea tabla `orders_audit_fix` si hay inconsistencias


# 5. KPIs Principales (24 meses)

Datos calculados y exportados en el informe `reports/KPIs.md`.

| KPI                           | Valor        |
| ----------------------------- | ------------ |
| **Revenue total (24m)**       | **575.84 €** |
| **Pedidos completados**       | **6**        |
| **AOV (Average Order Value)** | **95.97 €**  |
| **Clientes activos**          | **5**        |


# 6. Top Productos por Revenue (24m)

| Ranking | Producto                           | Revenue      |
| ------- | ---------------------------------- | ------------ |
| 1       | **Zapatillas Running Pro (101)**   | **239.97 €** |
| 2       | **Zapatillas Running Basic (108)** | **149.95 €** |
| 3       | **Sudadera Técnica (107)**         | **119.97 €** |

**Insight clave:**

> Estos 3 productos representan el **88% del revenue total**.


# 7. Logística — Tiempo Medio de Entrega (TTD)

| Carrier     | Tiempo medio |
| ----------- | ------------ |
| **SEUR**    | **22.25h**   |
| DHL         | 28.75h       |
| MRW         | 31.08h       |
| **Correos** | **52.28h**   |

**Conclusión:** SEUR es el transportista óptimo. Correos duplica el tiempo medio → punto crítico para mejorar.


# 8. Quality Audit — Inconsistencias Detectadas

| Order ID | Total registrado | Total calculado | Diferencia |
| -------- | ---------------- | --------------- | ---------- |
| **5005** | 107.97 €         | 119.97 €        | -12.00 €   |
| **5003** | 22.98 €          | 15.98 €         | +7.00 €    |

# Problema:

Diferencias entre total del pedido y suma de líneas.

# Acción:

Marcar como `needs_review = TRUE` para inspección manual.


# 9. Consultas Avanzadas (20+ SQL)

Todas están en `sql/04_advanced_queries.sql`, incluyendo:

* Cohortes mensuales
* LTV (Lifetime Value)
* Top clientes
* Revenue por categoría
* Outliers
* Funnel venta → pago
* Días de stock estimado
* Análisis horario de ventas
* Margen por producto
* Cálculo de implied discount


# 10. Exportación para Google Sheets

Los CSV ya generados están en:

```
reports/query_results_csv/
```

Incluyen:

* monthly_kpis.csv
* top_products_24m.csv
* top_products_alltime.csv
* ttd_carriers.csv
* orders_desajuste.csv


# 11. Cómo ejecutar este proyecto en tu máquina

# 1. Crear la base de datos

```bash
createdb ecommerce_dev
```

# 2. Crear tablas base

```bash
psql -d ecommerce_dev -f sql/00_schema_create.sql
```

# 3. Cargar datos CSV

```bash
psql -d ecommerce_dev -f sql/01_load_data.sql
```

# 4. Ejecutar ETL completo

```bash
psql -d ecommerce_dev -f sql/02_data_cleaning.sql
```

# 5. Generar KPIs

```bash
psql -d ecommerce_dev -f sql/04_advanced_queries.sql
```

# 6. Visualizar / Exportar

Desde pgAdmin o con:

```sql
\copy (SELECT * FROM ecommerce.mv_monthly_kpis) TO 'reports/query_results_csv/monthly_kpis.csv' CSV HEADER;
```


# 12. Aprendizajes Clave

Este proyecto refuerza conocimientos clave en modelado de datos, limpieza avanzada y analítica SQL aplicada a negocio.

* Diseño de modelos relacionales
* Técnicas de limpieza avanzadas
* Creación de vistas y materialized views
* Auditoría de calidad de datos
* Consultas SQL complejas (CTEs, window functions)
* Reporting y preparación de datos para BI


# 13. Conclusión

Este segundo proyecto consolida mis habilidades como **Analista de Datos Junior**, permitiéndome mostrar un proyecto completo, sólido y 100% profesional en SQL.

El resultado es un análisis reproducible, documentado y orientado a negocio que encaja con lo que buscan empresas que trabajan con datos reales.

