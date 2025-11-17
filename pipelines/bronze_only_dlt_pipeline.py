# Databricks notebook source
# MAGIC %md
# MAGIC # DLT-META Bronze Layer Pipeline
# MAGIC
# MAGIC This notebook defines a Bronze-only Delta Live Tables pipeline.
# MAGIC Use this when you only need raw data ingestion with quality checks.

# COMMAND ----------

from dlt_meta.bronze import BronzeDataflowSpec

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
