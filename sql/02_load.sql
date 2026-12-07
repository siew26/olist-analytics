-- =============================================================
-- 02_load.sql
-- Olist Marketplace project: load the 9 Kaggle CSVs into PostgreSQL.
--
-- Run in SQL Shell (psql), NOT pgAdmin's Query Tool, because \copy is a
-- psql command. Steps:
--   1. Open "SQL Shell (psql)", press Enter for the defaults, set
--      Database to olist, and type your postgres password.
--   2. Move to your repo folder (use forward slashes):
--        \cd 'C:/Users/thoma/<your path>/olist-analytics'
--   3. Run this file:
--        \i sql/02_load.sql
--
-- The CSVs must be in the repo's data/ folder.
-- Load order matters: parent tables before the tables that reference them.
-- =============================================================

SET client_encoding = 'UTF8';

TRUNCATE order_reviews, order_payments, order_items, orders,
    products, product_category_translation, sellers, customers, geolocation;

\copy customers                    FROM 'data/olist_customers_dataset.csv'         WITH (FORMAT csv, HEADER true)
\copy sellers                      FROM 'data/olist_sellers_dataset.csv'           WITH (FORMAT csv, HEADER true)
\copy product_category_translation FROM 'data/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true)
\copy products                     FROM 'data/olist_products_dataset.csv'          WITH (FORMAT csv, HEADER true)
\copy orders                       FROM 'data/olist_orders_dataset.csv'            WITH (FORMAT csv, HEADER true)
\copy order_items                  FROM 'data/olist_order_items_dataset.csv'       WITH (FORMAT csv, HEADER true)
\copy order_payments               FROM 'data/olist_order_payments_dataset.csv'    WITH (FORMAT csv, HEADER true)
\copy order_reviews                FROM 'data/olist_order_reviews_dataset.csv'     WITH (FORMAT csv, HEADER true)
\copy geolocation                  FROM 'data/olist_geolocation_dataset.csv'       WITH (FORMAT csv, HEADER true)

-- Row-count check: compare each number with the CSV's row count (minus the header).
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'product_category_translation', COUNT(*) FROM product_category_translation
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation;
