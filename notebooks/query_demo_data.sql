-- Databricks notebook source
-- MAGIC %md
-- MAGIC # DLT-META Demo - Data Analysis
-- MAGIC
-- MAGIC This notebook contains sample queries to explore the dlt-meta demo data.
-- MAGIC Run these queries after your pipelines have completed successfully.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Bronze Layer - Raw Data

-- COMMAND ----------

-- View customers bronze table
SELECT * FROM dlt_demo.customers_bronze
ORDER BY customer_id
LIMIT 10;

-- COMMAND ----------

-- View orders bronze table
SELECT * FROM dlt_demo.orders_bronze
ORDER BY order_date DESC
LIMIT 10;

-- COMMAND ----------

-- View products bronze table (if available)
SELECT * FROM dlt_demo.products_bronze
LIMIT 10;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Silver Layer - Cleansed and Transformed Data

-- COMMAND ----------

-- View customers with transformations
SELECT
  customer_id,
  full_name,  -- Generated column
  email,
  email_domain,  -- Generated column
  phone,
  country,
  registration_date,
  customer_since_days  -- Generated column
FROM dlt_demo.customers_silver
ORDER BY customer_since_days DESC
LIMIT 10;

-- COMMAND ----------

-- View orders with calculated fields
SELECT
  order_id,
  customer_id,
  order_date,
  order_year,  -- Generated column
  order_quarter,  -- Generated column
  order_status,
  total_amount,
  item_count,  -- Generated column
  is_large_order,  -- Generated column
  days_since_order  -- Generated column
FROM dlt_demo.orders_silver
ORDER BY order_date DESC
LIMIT 10;

-- COMMAND ----------

-- View products with profit calculations
SELECT
  product_id,
  product_name,
  category,
  subcategory,
  price,
  cost,
  profit_margin,  -- Generated column
  profit_amount,  -- Generated column
  stock_quantity,
  stock_value,  -- Generated column
  stock_status  -- Generated column
FROM dlt_demo.products_silver
WHERE is_in_stock = true
ORDER BY profit_margin DESC
LIMIT 10;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Data Quality - Quarantine Tables

-- COMMAND ----------

-- Check for quarantined customer records
SELECT
  customer_id,
  email,
  country,
  _dlt_quarantine_rules as failed_rules,
  _dlt_quarantine_details as failure_details
FROM dlt_demo.customers_bronze_quarantine
ORDER BY _dlt_quarantine_timestamp DESC;

-- COMMAND ----------

-- Count of quarantined records by rule
SELECT
  explode(_dlt_quarantine_rules) as rule,
  COUNT(*) as failure_count
FROM dlt_demo.customers_bronze_quarantine
GROUP BY rule
ORDER BY failure_count DESC;

-- COMMAND ----------

-- Check quarantined orders
SELECT
  order_id,
  customer_id,
  total_amount,
  _dlt_quarantine_rules as failed_rules
FROM dlt_demo.orders_bronze_quarantine
ORDER BY _dlt_quarantine_timestamp DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Business Analytics

-- COMMAND ----------

-- Customer distribution by country
SELECT
  country,
  COUNT(*) as customer_count,
  AVG(customer_since_days) as avg_customer_tenure_days
FROM dlt_demo.customers_silver
GROUP BY country
ORDER BY customer_count DESC;

-- COMMAND ----------

-- Orders by status
SELECT
  order_status,
  COUNT(*) as order_count,
  SUM(total_amount) as total_revenue,
  AVG(total_amount) as avg_order_value,
  AVG(item_count) as avg_items_per_order
FROM dlt_demo.orders_silver
GROUP BY order_status
ORDER BY total_revenue DESC;

-- COMMAND ----------

-- Monthly order trends
SELECT
  order_year,
  order_month,
  COUNT(*) as order_count,
  SUM(total_amount) as monthly_revenue,
  COUNT(DISTINCT customer_id) as unique_customers
FROM dlt_demo.orders_silver
GROUP BY order_year, order_month
ORDER BY order_year, order_month;

-- COMMAND ----------

-- Product profitability by category
SELECT
  category,
  COUNT(*) as product_count,
  AVG(profit_margin) as avg_profit_margin,
  SUM(stock_value) as total_stock_value,
  SUM(CASE WHEN stock_status = 'out_of_stock' THEN 1 ELSE 0 END) as out_of_stock_count
FROM dlt_demo.products_silver
GROUP BY category
ORDER BY avg_profit_margin DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Data Quality Metrics

-- COMMAND ----------

-- Overall data quality score for customers
SELECT
  'customers' as table_name,
  COUNT(*) as total_records,
  (SELECT COUNT(*) FROM dlt_demo.customers_bronze_quarantine) as quarantined_records,
  ROUND(
    (COUNT(*) - (SELECT COUNT(*) FROM dlt_demo.customers_bronze_quarantine)) * 100.0 / COUNT(*),
    2
  ) as quality_score_pct
FROM dlt_demo.customers_bronze;

-- COMMAND ----------

-- Overall data quality score for orders
SELECT
  'orders' as table_name,
  COUNT(*) as total_records,
  (SELECT COUNT(*) FROM dlt_demo.orders_bronze_quarantine) as quarantined_records,
  ROUND(
    (COUNT(*) - (SELECT COUNT(*) FROM dlt_demo.orders_bronze_quarantine)) * 100.0 / COUNT(*),
    2
  ) as quality_score_pct
FROM dlt_demo.orders_bronze;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Pipeline Lineage
-- MAGIC
-- MAGIC To view the data lineage:
-- MAGIC 1. Go to Workflows → Delta Live Tables
-- MAGIC 2. Click on your pipeline
-- MAGIC 3. View the graph to see Bronze → Silver → Gold flow

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Clean Up (Optional)
-- MAGIC
-- MAGIC Run this section if you want to remove the demo data

-- COMMAND ----------

-- DROP DATABASE IF EXISTS dlt_demo CASCADE;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Next Steps
-- MAGIC
-- MAGIC 1. Create Gold layer aggregations
-- MAGIC 2. Build dashboards on top of silver tables
-- MAGIC 3. Set up alerts for data quality thresholds
-- MAGIC 4. Add more complex transformations
-- MAGIC 5. Implement SCD Type 2 for historical tracking
