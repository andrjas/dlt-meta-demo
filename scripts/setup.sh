#!/bin/bash
# DLT-META Demo Setup Script
# This script automates the setup process for the demo

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}!${NC} $1"
}

print_section() {
    echo ""
    echo "=========================================="
    echo "$1"
    echo "=========================================="
    echo ""
}

# Check prerequisites
print_section "Checking Prerequisites"

# Check Databricks CLI
if ! command -v databricks &> /dev/null; then
    print_error "Databricks CLI not found. Please install it first:"
    echo "  pip install databricks-cli"
    exit 1
fi
print_status "Databricks CLI installed: $(databricks --version)"

# Check Python
if ! command -v python3 &> /dev/null; then
    print_error "Python 3 not found. Please install Python 3.8 or later."
    exit 1
fi
print_status "Python installed: $(python3 --version)"

# Check authentication
print_section "Checking Databricks Authentication"

if ! databricks current-user me &> /dev/null; then
    print_warning "Not authenticated to Databricks"
    echo ""
    echo "Please set your workspace URL and authenticate:"
    echo "  export DATABRICKS_HOST='https://your-workspace.cloud.databricks.com'"
    echo "  databricks auth login --host \$DATABRICKS_HOST"
    echo ""
    read -p "Press Enter after authenticating..."

    if ! databricks current-user me &> /dev/null; then
        print_error "Still not authenticated. Please check your configuration."
        exit 1
    fi
fi

USER_INFO=$(databricks current-user me --output json | python3 -c "import sys, json; data=json.load(sys.stdin); print(data.get('userName', 'Unknown'))")
print_status "Authenticated as: $USER_INFO"

# Upload files to DBFS
print_section "Uploading Files to DBFS"

BASE_PATH="dbfs:/dlt-meta-demo"

# Upload configuration files
print_status "Uploading configuration files..."
databricks fs cp -r conf/ ${BASE_PATH}/conf/ --overwrite

# Upload sample data
print_status "Uploading sample data..."
databricks fs cp -r data/ ${BASE_PATH}/data/ --overwrite

# Verify upload
print_status "Verifying upload..."
if databricks fs ls ${BASE_PATH}/ &> /dev/null; then
    print_status "Files uploaded successfully to ${BASE_PATH}"
else
    print_error "Failed to verify file upload"
    exit 1
fi

# Install dlt-meta
print_section "Installing dlt-meta"

if databricks labs list | grep -q "dlt-meta"; then
    print_status "dlt-meta already installed"
else
    print_warning "dlt-meta not installed. Installing..."
    if databricks labs install dlt-meta; then
        print_status "dlt-meta installed successfully"
    else
        print_error "Failed to install dlt-meta"
        echo "You can install it manually with: databricks labs install dlt-meta"
    fi
fi

# Deploy bundle
print_section "Deploying Databricks Asset Bundle"

print_status "Validating bundle configuration..."
if databricks bundle validate; then
    print_status "Bundle configuration valid"
else
    print_error "Bundle validation failed"
    exit 1
fi

print_status "Deploying to dev environment..."
if databricks bundle deploy -t dev; then
    print_status "Bundle deployed successfully"
else
    print_error "Bundle deployment failed"
    exit 1
fi

# Summary
print_section "Setup Complete!"

echo "Your dlt-meta demo is ready to use!"
echo ""
echo "Next steps:"
echo "  1. Run a pipeline:"
echo "     databricks bundle run dlt_meta_demo_customers -t dev"
echo ""
echo "  2. View pipelines in Databricks UI:"
echo "     Workflows → Delta Live Tables"
echo ""
echo "  3. Query the data:"
echo "     SELECT * FROM dlt_demo.customers_silver LIMIT 10;"
echo ""
echo "For more information, see README.md"
echo ""

print_status "Setup completed successfully!"
