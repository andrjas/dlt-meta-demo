# Databricks notebook source
# MAGIC %md
# MAGIC # DLT-META Bronze and Silver Pipeline
# MAGIC
# MAGIC This notebook defines a Delta Live Tables pipeline using the dlt-meta framework.
# MAGIC It processes data through Bronze and Silver layers with data quality checks.
# MAGIC
# MAGIC ## Configuration
# MAGIC - **Onboarding File**: Contains metadata for source configurations
# MAGIC - **Data Quality Rules**: JSON files with validation rules
# MAGIC - **Transformations**: JSON files with silver layer transformations

# COMMAND ----------

from dlt_meta.bronze import BronzeDataflowSpec
from dlt_meta.silver import SilverDataflowSpec

# COMMAND ----------

# MAGIC %md
# MAGIC ## Bronze Layer
# MAGIC
# MAGIC The Bronze layer ingests raw data with minimal transformations:
# MAGIC - Applies data quality checks
# MAGIC - Quarantines bad records
# MAGIC - Preserves rescued data for malformed records

# COMMAND ----------

# Get configuration from pipeline parameters
onboarding_file_path = spark.conf.get("onboarding_file_path")
bronze_dataflowspec_table = spark.conf.get("bronze_dataflowspec_table", "bronze_dataflowspec")
bronze_dataflowspec_path = spark.conf.get("bronze_dataflowspec_path", None)

# Initialize Bronze layer
bronze_dataflow = BronzeDataflowSpec(
    spark=spark,
    dbutils=dbutils,
    onboarding_file_path=onboarding_file_path,
    bronze_dataflowspec_table=bronze_dataflowspec_table,
    bronze_dataflowspec_path=bronze_dataflowspec_path
)

# Create bronze tables
bronze_dataflow.bronze_dataflow_pipeline()

# COMMAND ----------

# MAGIC %md
# MAGIC ## Silver Layer
# MAGIC
# MAGIC The Silver layer creates curated, validated data:
# MAGIC - Applies business transformations
# MAGIC - Enforces data quality rules
# MAGIC - Handles CDC (Change Data Capture) if configured
# MAGIC - Creates production-ready tables

# COMMAND ----------

# Get silver configuration from pipeline parameters
silver_dataflowspec_table = spark.conf.get("silver_dataflowspec_table", "silver_dataflowspec")
silver_dataflowspec_path = spark.conf.get("silver_dataflowspec_path", None)

# Initialize Silver layer
silver_dataflow = SilverDataflowSpec(
    spark=spark,
    dbutils=dbutils,
    onboarding_file_path=onboarding_file_path,
    silver_dataflowspec_table=silver_dataflowspec_table,
    silver_dataflowspec_path=silver_dataflowspec_path,
    bronze_dataflowspec_table=bronze_dataflowspec_table
)

# Create silver tables
silver_dataflow.silver_dataflow_pipeline()

# COMMAND ----------

# MAGIC %md
# MAGIC ## Pipeline Monitoring
# MAGIC
# MAGIC Monitor this pipeline using:
# MAGIC - DLT Pipeline UI for real-time status
# MAGIC - Event logs for detailed execution history
# MAGIC - Data quality metrics in quarantine tables
