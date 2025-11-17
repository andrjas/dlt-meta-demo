# DLT-META Demo - Quick Start Guide

Get up and running with dlt-meta in 5 minutes!

## Prerequisites Check

Before starting, ensure you have:
- [ ] Databricks workspace access
- [ ] Databricks CLI installed (`databricks --version`)
- [ ] Python 3.8+ (`python --version`)

## 5-Minute Setup

### 1. Authenticate (1 min)

```bash
# Set your workspace URL
export DATABRICKS_HOST="https://your-workspace.cloud.databricks.com"

# Login (opens browser)
databricks auth login --host $DATABRICKS_HOST
```

### 2. Upload Files (2 min)

```bash
# Upload configuration and data
databricks fs cp -r conf/ dbfs:/dlt-meta-demo/conf/
databricks fs cp -r data/ dbfs:/dlt-meta-demo/data/

# Verify upload
databricks fs ls dbfs:/dlt-meta-demo/
```

### 3. Install dlt-meta (30 sec)

```bash
databricks labs install dlt-meta
```

### 4. Deploy Pipeline (1 min)

```bash
# Deploy using Databricks Asset Bundles
databricks bundle validate
databricks bundle deploy -t dev
```

### 5. Run Pipeline (30 sec)

```bash
# Start the customer pipeline
databricks bundle run dlt_meta_demo_customers -t dev
```

## Verify Success

### Check Pipeline Status

```bash
databricks pipelines list | grep dlt-meta-demo
```

### Query Results

Open a SQL notebook in your workspace and run:

```sql
-- View bronze table
SELECT * FROM dlt_demo.customers_bronze LIMIT 10;

-- View silver table with transformations
SELECT
  customer_id,
  full_name,
  email_domain,
  customer_since_days
FROM dlt_demo.customers_silver
LIMIT 10;

-- Check quarantined records
SELECT * FROM dlt_demo.customers_bronze_quarantine;
```

## What's Next?

1. **Explore the Pipeline**
   - Open Databricks UI → Workflows → Delta Live Tables
   - Click on your pipeline to see the data lineage graph

2. **Try Other Datasets**
   ```bash
   databricks bundle run dlt_meta_demo_orders -t dev
   databricks bundle run dlt_meta_demo_products -t dev
   ```

3. **Customize the Demo**
   - Edit onboarding files in `conf/onboarding/`
   - Modify data quality rules in `conf/dqe/`
   - Add transformations in `conf/silver_transformations/`

4. **Add Your Own Data**
   - Copy your data to `data/landing/your_dataset/`
   - Create an onboarding file following the examples
   - Deploy and run!

## Common First-Time Issues

**Can't connect to Databricks?**
```bash
# Check authentication
databricks auth profiles
databricks current-user me
```

**Files not uploading?**
```bash
# Check DBFS permissions
databricks fs ls dbfs:/
```

**Pipeline not starting?**
```bash
# Check deployment status
databricks bundle validate
databricks bundle summary
```

## Get Help

- Full documentation: See `README.md`
- dlt-meta docs: https://databrickslabs.github.io/dlt-meta/
- Databricks docs: https://docs.databricks.com/delta-live-tables/

## Success Checklist

- [ ] Authenticated to Databricks
- [ ] Uploaded files to DBFS
- [ ] Deployed bundle successfully
- [ ] Pipeline running without errors
- [ ] Data visible in bronze tables
- [ ] Data visible in silver tables
- [ ] Transformations applied correctly

Congratulations! You've successfully set up and run a dlt-meta pipeline! 🎉
