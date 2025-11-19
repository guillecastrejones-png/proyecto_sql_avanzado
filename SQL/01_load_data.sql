SET search_path TO ecommerce;

/* RUTA*/

COPY ecommerce.customers
FROM 'C:/RUTA/PROYECTO/data/customers.csv'
CSV HEADER;

COPY ecommerce.products
FROM 'C:/RUTA/PROYECTO/data/products.csv'
CSV HEADER;

COPY ecommerce.orders
FROM 'C:/RUTA/PROYECTO/data/orders.csv'
CSV HEADER;

COPY ecommerce.order_items
FROM 'C:/RUTA/PROYECTO/data/order_items.csv'
CSV HEADER;

COPY ecommerce.shipments
FROM 'C:/RUTA/PROYECTO/data/shipments.csv'
CSV HEADER;

COPY ecommerce.payments
FROM 'C:/RUTA/PROYECTO/data/payments.csv'
CSV HEADER;

COPY ecommerce.product_reviews
FROM 'C:/RUTA/PROYECTO/data/product_reviews.csv'
CSV HEADER;

COPY ecommerce.inventory
FROM 'C:/RUTA/PROYECTO/data/inventory.csv'
CSV HEADER;
