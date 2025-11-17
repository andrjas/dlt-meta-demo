# DLT-META Demo Architecture

## Overview

This demo implements a metadata-driven medallion architecture using the dlt-meta framework on Databricks.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        Landing Zone (DBFS)                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ CSV Files    │  │ JSON Files   │  │ Delta Tables │         │
│  │ (customers)  │  │ (orders)     │  │ (products)   │         │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘         │
└─────────┼──────────────────┼──────────────────┼────────────────┘
          │                  │                  │
          ↓                  ↓                  ↓
┌─────────────────────────────────────────────────────────────────┐
│                    Bronze Layer (DLT Tables)                     │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Raw Data Ingestion                                    │    │
│  │  • Autoloader for incremental ingestion                │    │
│  │  • Schema inference and evolution                      │    │
│  │  • Rescued data for malformed records                  │    │
│  │  • Data quality checks with quarantine                 │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ customers_   │  │ orders_      │  │ products_    │         │
│  │ bronze       │  │ bronze       │  │ bronze       │         │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘         │
│         │                  │                  │                 │
│  ┌──────▼──────────────────▼──────────────────▼───────┐        │
│  │         Quarantine Tables (Failed DQ)             │        │
│  └────────────────────────────────────────────────────┘        │
└─────────┼──────────────────┼──────────────────┼────────────────┘
          │                  │                  │
          ↓                  ↓                  ↓
┌─────────────────────────────────────────────────────────────────┐
│                    Silver Layer (DLT Tables)                     │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Curated Data                                          │    │
│  │  • Data cleansing and standardization                  │    │
│  │  • Business transformations                            │    │
│  │  • Data quality enforcement (fail/drop)                │    │
│  │  • CDC operations (SCD Type 1 & 2)                     │    │
│  │  • Derived columns and calculations                    │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ customers_   │  │ orders_      │  │ products_    │         │
│  │ silver       │  │ silver       │  │ silver       │         │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘         │
└─────────┼──────────────────┼──────────────────┼────────────────┘
          │                  │                  │
          ↓                  ↓                  ↓
┌─────────────────────────────────────────────────────────────────┐
│                     Gold Layer (Future)                          │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Business Aggregations & Analytics                     │    │
│  │  • Customer 360 views                                  │    │
│  │  • Sales analytics                                     │    │
│  │  • Inventory optimization                              │    │
│  │  • ML feature stores                                   │    │
│  └────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
          │
          ↓
┌─────────────────────────────────────────────────────────────────┐
│                        Consumption Layer                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │ BI Tools │  │ ML Models│  │ APIs     │  │ Reports  │       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
└─────────────────────────────────────────────────────────────────┘
```

## Components

### 1. Metadata Files

#### Onboarding Files (`conf/onboarding/*.json`)
Define the data flow specifications:
- Source configurations (format, path, options)
- Bronze layer settings (table names, DQ rules)
- Silver layer settings (transformations, CDC)
- Partition strategies
- Writer options

#### Data Quality Rules (`conf/dqe/*.json`)
Define validation rules:
- **Bronze**: Quarantine bad records
- **Silver**: Drop or fail on violations
- Tags for categorization (validity, completeness, accuracy)

#### Transformations (`conf/silver_transformations/*.json`)
Define business logic:
- `add_column`: Create derived columns
- `transform_column`: Modify existing columns
- SQL expressions for calculations

### 2. Delta Live Tables Pipelines

#### Bronze Layer Pipeline
```python
BronzeDataflowSpec(
    spark=spark,
    dbutils=dbutils,
    onboarding_file_path=onboarding_file_path,
    bronze_dataflowspec_table=bronze_dataflowspec_table
)
```

Features:
- Streaming ingestion with Autoloader
- Schema inference and evolution
- Malformed data handling (rescued data)
- Data quality checks with quarantine
- Incremental processing

#### Silver Layer Pipeline
```python
SilverDataflowSpec(
    spark=spark,
    dbutils=dbutils,
    onboarding_file_path=onboarding_file_path,
    silver_dataflowspec_table=silver_dataflowspec_table,
    bronze_dataflowspec_table=bronze_dataflowspec_table
)
```

Features:
- Business transformations
- Data standardization
- CDC operations
- Strict data quality enforcement
- Production-ready tables

### 3. Databricks Asset Bundles

Infrastructure as Code for deployment:

```yaml
databricks.yml          # Main bundle configuration
resources/
  ├── pipelines.yml     # DLT pipeline definitions
  └── jobs.yml          # Job orchestration
```

Benefits:
- Version controlled infrastructure
- Environment-specific deployments (dev/prod)
- Automated pipeline creation
- Consistent deployments

## Data Flow

### Customer Data Flow

1. **Landing**: CSV files arrive in `dbfs:/dlt-meta-demo/data/landing/customers/`
2. **Bronze**:
   - Autoloader reads CSV with schema from DDL file
   - Validates email format, non-null customer_id, country
   - Bad records → `customers_bronze_quarantine`
   - Good records → `customers_bronze`
3. **Silver**:
   - Generates `full_name` (concat first/last)
   - Extracts `email_domain`
   - Standardizes names to uppercase
   - Cleans phone numbers
   - Calculates `customer_since_days`
   - Enforces unique customer_id
   - Result → `customers_silver`

### Order Data Flow

1. **Landing**: JSON files arrive in `dbfs:/dlt-meta-demo/data/landing/orders/`
2. **Bronze**:
   - Autoloader reads multiline JSON
   - Validates order_id, customer_id, amount
   - Bad records → quarantine
   - Good records → `orders_bronze`
3. **Silver**:
   - Extracts year, month, quarter from order_date
   - Counts items in nested array
   - Flags large orders (>$1000)
   - Validates order status enum
   - Result → `orders_silver`

### Product Data Flow (CDC)

1. **Landing**: Delta table `source_db.products_raw`
2. **Bronze**:
   - Reads from Delta source
   - Validates product_id, name
   - Quarantines incomplete records
   - Result → `products_bronze`
3. **Silver**:
   - **CDC Apply Changes** (SCD Type 1):
     - Key: `product_id`
     - Sequence: `updated_at`
     - Handles INSERT/UPDATE/DELETE
   - Calculates profit margin and amount
   - Determines stock status
   - Categorizes inventory levels
   - Result → `products_silver`

## Deployment Architecture

### Development Environment

```yaml
targets:
  dev:
    mode: development
    cluster_mode: single_node
    continuous: false
```

- Single-node clusters (cost-effective)
- Development mode (faster iteration)
- Manual triggers

### Production Environment

```yaml
targets:
  prod:
    mode: production
    cluster_mode: enhanced_autoscaling
    continuous: true
```

- Multi-node clusters (performance)
- Production mode (strict validation)
- Continuous processing
- Service principal execution

## Monitoring & Observability

### Pipeline Monitoring

1. **DLT Event Log**: Detailed execution history
2. **Data Quality Metrics**: Quarantine table analysis
3. **Pipeline Lineage**: Visual dependency graph
4. **Execution Metrics**: Duration, costs, errors

### Data Quality Monitoring

```sql
-- DQ Score by table
SELECT
  table_name,
  (valid_count / total_count) * 100 as dq_score
FROM (
  SELECT
    'customers' as table_name,
    COUNT(*) as total_count,
    COUNT(*) - quarantine_count as valid_count
  FROM bronze_tables
)
```

### Alerting

Configured via `resources/pipelines.yml`:
- Pipeline failures
- Data quality threshold breaches
- SLA violations
- Email notifications

## Security Considerations

### Access Control

1. **DBFS Paths**: Workspace-level permissions
2. **Tables**: Database/table ACLs
3. **Pipelines**: Pipeline ownership
4. **Unity Catalog** (optional):
   - Catalog-level governance
   - Fine-grained access control
   - Data lineage tracking

### Data Protection

1. **Encryption at Rest**: Delta Lake default
2. **Encryption in Transit**: HTTPS
3. **PII Handling**: Configurable column-level encryption
4. **Audit Logging**: All access tracked

## Scalability

### Horizontal Scaling

- Autoscaling clusters
- Partition pruning
- Z-ordering for queries
- Photon acceleration

### Incremental Processing

- Autoloader checkpointing
- Streaming tables
- Change data feed
- Optimized Delta operations

## Cost Optimization

1. **Development**: Single-node clusters
2. **Production**: Right-sized autoscaling
3. **Storage**: Delta optimization, vacuum
4. **Compute**: Spot instances, auto-termination
5. **Photon**: Faster execution, lower DBU costs

## Future Enhancements

### Planned Additions

1. **Gold Layer**: Business aggregations
2. **ML Features**: Feature engineering pipelines
3. **Real-time Streams**: Kafka/Event Hub integration
4. **Advanced CDC**: SCD Type 2 examples
5. **Multi-region**: Cross-region replication
6. **Cost Dashboard**: Monitoring and optimization

### Integration Opportunities

- **BI Tools**: Power BI, Tableau connections
- **ML Platforms**: MLflow integration
- **Data Catalogs**: Unity Catalog, Purview
- **Orchestration**: Airflow, dbt
