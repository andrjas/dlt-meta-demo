# DLT-META Demo Project

A comprehensive demonstration of the [dlt-meta framework](https://databrickslabs.github.io/dlt-meta/) for building metadata-driven Delta Live Tables pipelines on Databricks.

## Overview

This demo showcases how to use dlt-meta to create robust, scalable data pipelines with:

- **Medallion Architecture**: Bronze, Silver, and Gold layers
- **Metadata-Driven Configuration**: JSON-based pipeline definitions
- **Data Quality Enforcement**: Automated validation and quarantine
- **Multi-Source Support**: CSV, JSON, and Delta formats
- **Change Data Capture (CDC)**: SCD Type 1 and Type 2 support
- **Databricks CLI Deployment**: Infrastructure as Code with Asset Bundles

## Project Structure

```
dlt-meta-demo/
├── conf/                                    # Configuration files
│   ├── onboarding/                         # Data flow specifications
│   │   ├── customers_onboarding.json       # Customer data pipeline config
│   │   ├── orders_onboarding.json          # Orders data pipeline config
│   │   └── products_onboarding.json        # Products data pipeline config
│   ├── dqe/                                # Data Quality Expectations
│   │   ├── customers_bronze_dqe.json       # Bronze layer DQ rules
│   │   ├── customers_silver_dqe.json       # Silver layer DQ rules
│   │   └── ...                             # Other DQ rules
│   └── silver_transformations/             # Business logic transformations
│       ├── customers_transformations.json  # Customer data transformations
│       ├── orders_transformations.json     # Order data transformations
│       └── products_transformations.json   # Product data transformations
├── data/                                   # Sample data
│   ├── landing/                            # Raw data files
│   │   ├── customers/                      # Customer CSV files
│   │   ├── orders/                         # Order JSON files
│   │   └── products/                       # Product data
│   └── schemas/                            # Schema definitions
│       └── customers_schema.ddl            # Customer table schema
├── pipelines/                              # DLT pipeline notebooks
│   ├── bronze_silver_dlt_pipeline.py       # Full Bronze-Silver pipeline
│   └── bronze_only_dlt_pipeline.py         # Bronze-only pipeline
├── resources/                              # Databricks Asset Bundle resources
│   ├── pipelines.yml                       # DLT pipeline definitions
│   └── jobs.yml                            # Job definitions
├── scripts/                                # Utility scripts
│   └── upload_to_dbfs.py                   # Upload data to DBFS
├── databricks.yml                          # Asset Bundle configuration
└── README.md                               # This file
```

## Prerequisites

1. **Databricks Workspace** - Access to a Databricks workspace (AWS, Azure, or GCP)
2. **Databricks CLI** - Version 0.213 or later
   ```bash
   # Install via pip
   pip install databricks-cli

   # Or via Homebrew (macOS)
   brew install databricks
   ```

3. **Python** - Version 3.8 or later
4. **dlt-meta** - Installed in your Databricks workspace
   ```bash
   databricks labs install dlt-meta
   ```

## Quick Start

### Step 1: Authenticate with Databricks

Configure authentication for your Databricks workspace:

```bash
# Set your workspace host
export DATABRICKS_HOST="https://your-workspace.cloud.databricks.com"

# Authenticate (opens browser for OAuth)
databricks auth login --host $DATABRICKS_HOST

# Or use a profile
databricks configure --token --profile demo
```

### Step 2: Upload Demo Files to DBFS

Upload configuration files and sample data to your workspace:

```bash
# Upload configuration files
databricks fs cp -r conf/ dbfs:/dlt-meta-demo/conf/

# Upload sample data
databricks fs cp -r data/ dbfs:/dlt-meta-demo/data/

# Or use the upload script
python scripts/upload_to_dbfs.py --profile demo
```

Verify the upload:

```bash
databricks fs ls dbfs:/dlt-meta-demo/
```

### Step 3: Deploy Using Databricks Asset Bundles (Recommended)

The modern way to deploy Databricks resources using Infrastructure as Code:

```bash
# Validate the bundle configuration
databricks bundle validate

# Deploy to development environment
databricks bundle deploy -t dev

# Deploy to production environment
databricks bundle deploy -t prod
```

This will create:
- DLT pipelines for customers, orders, and products
- Orchestration jobs to run pipelines
- All necessary configurations

### Step 4: Run the Pipeline

#### Option A: Using Databricks CLI

```bash
# Start a specific pipeline
databricks bundle run dlt_meta_demo_customers -t dev

# Or run the orchestrator job that runs all pipelines
databricks bundle run dlt_meta_demo_orchestrator -t dev
```

#### Option B: Using the Databricks UI

1. Navigate to **Workflows** → **Delta Live Tables**
2. Find your pipeline (e.g., `dlt-meta-demo-customers-dev`)
3. Click **Start** to run the pipeline

#### Option C: Manual Pipeline Creation

If not using bundles, create a pipeline manually:

1. Go to **Workflows** → **Delta Live Tables** → **Create Pipeline**
2. Configure:
   - **Name**: `dlt-meta-demo-customers`
   - **Notebook Libraries**: Add `pipelines/bronze_silver_dlt_pipeline.py`
   - **Target**: `dlt_demo`
   - **Storage Location**: `dbfs:/dlt-meta-demo/storage`

3. Add **Configuration**:
   ```
   onboarding_file_path: dbfs:/dlt-meta-demo/conf/onboarding/customers_onboarding.json
   bronze_dataflowspec_table: bronze_dataflowspec
   silver_dataflowspec_table: silver_dataflowspec
   ```

4. Click **Create** and then **Start**

## Understanding the Demo

### Data Flow

```
┌─────────────┐
│ Landing Zone│  (Raw CSV/JSON files)
└──────┬──────┘
       │
       ↓
┌─────────────┐
│   Bronze    │  (Raw ingestion + DQ quarantine)
│   Layer     │  - customers_bronze
└──────┬──────┘  - orders_bronze
       │         - products_bronze
       ↓
┌─────────────┐
│   Silver    │  (Cleansed + transformed + validated)
│   Layer     │  - customers_silver
└──────┬──────┘  - orders_silver
       │         - products_silver
       ↓
┌─────────────┐
│    Gold     │  (Business aggregates)
│   Layer     │  - customer_orders_summary
└─────────────┘  - product_sales_analytics
```

### Sample Datasets

#### 1. Customers (CSV)
- **Source**: `data/landing/customers/*.csv`
- **Format**: CSV with header
- **Schema**: Defined in `data/schemas/customers_schema.ddl`
- **Key Features**:
  - Email validation
  - Country partitioning
  - Name standardization
  - Invalid records in `customers_002_invalid.csv` for testing quarantine

#### 2. Orders (JSON)
- **Source**: `data/landing/orders/*.json`
- **Format**: Multiline JSON
- **Key Features**:
  - Nested items array
  - Date partitioning
  - Order status validation
  - Calculated fields (order year, quarter, item count)

#### 3. Products (Delta)
- **Source**: Delta table `source_db.products_raw`
- **Key Features**:
  - CDC with SCD Type 1
  - Profit margin calculations
  - Stock status categorization
  - Category partitioning

### Data Quality Rules

The demo includes comprehensive data quality checks:

#### Bronze Layer (Quarantine on Failure)
- **Validity checks**: Not null constraints, format validation
- **Completeness checks**: Required fields present
- **Failed records**: Sent to quarantine tables

#### Silver Layer (Drop/Fail on Failure)
- **Accuracy checks**: Uniqueness constraints
- **Business logic**: Domain-specific validations
- **Consistency checks**: Cross-field validations

Example from `customers_silver_dqe.json`:
```json
{
  "name": "customer_id_unique",
  "constraint": "customer_id IS NOT NULL",
  "action": "fail",
  "tag": "accuracy"
}
```

### Transformations

Business logic transformations are defined in JSON files:

Example from `customers_transformations.json`:
```json
{
  "column_name": "full_name",
  "source": "concat(first_name, ' ', last_name)",
  "operation": "add_column"
}
```

Transformation types:
- `add_column`: Create new derived columns
- `transform_column`: Modify existing columns

## Advanced Usage

### Using Unity Catalog

To enable Unity Catalog support:

1. Update onboarding files:
   ```json
   {
     "uc_enabled": "True",
     "bronze_database": "catalog_name.schema_name",
     "silver_database": "catalog_name.schema_name"
   }
   ```

2. Update bundle variables in `databricks.yml`:
   ```yaml
   variables:
     catalog:
       default: "your_catalog_name"
   ```

### Continuous Pipelines

For streaming/continuous ingestion:

1. Update `resources/pipelines.yml`:
   ```yaml
   continuous: true
   ```

2. Deploy:
   ```bash
   databricks bundle deploy
   ```

### Custom Notifications

Add email notifications to pipelines:

```yaml
notifications:
  - email_recipients:
      - your-email@company.com
    alerts:
      - on-update-failure
      - on-flow-failure
```

### CDC Configuration

For Change Data Capture (products example):

```json
{
  "silver_cdc_apply_changes": {
    "keys": ["product_id"],
    "sequence_by": "updated_at",
    "scd_type": "1",
    "apply_as_deletes": "operation = 'DELETE'",
    "except_column_list": ["operation", "_rescued_data"]
  }
}
```

## Monitoring and Troubleshooting

### View Pipeline Status

```bash
# List all pipelines
databricks pipelines list

# Get pipeline details
databricks pipelines get <pipeline-id>

# View pipeline events
databricks pipelines events <pipeline-id>
```

### Check Data Quality

Query quarantine tables to see rejected records:

```sql
-- View quarantined customer records
SELECT * FROM dlt_demo.customers_bronze_quarantine;

-- Count quarantine records by rule
SELECT
  dq_rule_name,
  COUNT(*) as failures
FROM dlt_demo.customers_bronze_quarantine
GROUP BY dq_rule_name;
```

### View Pipeline Logs

In the Databricks UI:
1. Go to **Workflows** → **Delta Live Tables**
2. Click on your pipeline
3. Click **Event Log** tab to see detailed execution logs

### Common Issues

**Issue**: Pipeline fails with "FileNotFoundException"
- **Solution**: Verify files are uploaded to DBFS at the correct path

**Issue**: "Table not found" errors
- **Solution**: Ensure the target database exists. Create with:
  ```sql
  CREATE DATABASE IF NOT EXISTS dlt_demo;
  ```

**Issue**: No data in silver tables
- **Solution**: Check bronze quarantine tables - records may be failing DQ checks

## Additional Resources

- [DLT-META Documentation](https://databrickslabs.github.io/dlt-meta/)
- [Delta Live Tables Guide](https://docs.databricks.com/delta-live-tables/index.html)
- [Databricks Asset Bundles](https://docs.databricks.com/dev-tools/bundles/index.html)
- [Databricks CLI Reference](https://docs.databricks.com/dev-tools/cli/index.html)

## Best Practices

1. **Start Small**: Begin with one dataset (e.g., customers) before scaling to all
2. **Test DQ Rules**: Use invalid sample data to verify quarantine behavior
3. **Monitor Quarantine**: Regularly check quarantine tables for data quality issues
4. **Version Control**: Keep onboarding files and configurations in Git
5. **Use Development Mode**: Test with `development: true` before production deployment
6. **Partition Wisely**: Choose partition columns based on query patterns
7. **Enable Photon**: Use Photon acceleration for better performance

## Cleaning Up

To remove all demo resources:

```bash
# Destroy bundle resources
databricks bundle destroy -t dev

# Remove DBFS files
databricks fs rm -r dbfs:/dlt-meta-demo/

# Drop database
databricks sql execute "DROP DATABASE IF NOT EXISTS dlt_demo CASCADE;"
```

## Contributing

Feel free to extend this demo with:
- Additional data sources (Kafka, Event Hub, S3)
- Gold layer aggregations
- More complex transformations
- Unity Catalog integration
- Advanced CDC patterns

## License

This demo project is provided as-is for educational purposes.

## Support

For issues with dlt-meta framework, visit:
- GitHub: https://github.com/databrickslabs/dlt-meta
- Documentation: https://databrickslabs.github.io/dlt-meta/

For Databricks platform issues, contact your Databricks support team.
