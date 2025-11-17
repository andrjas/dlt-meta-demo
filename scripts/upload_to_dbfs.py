#!/usr/bin/env python3
"""
Upload local demo files to DBFS (Databricks File System)

This script uploads configuration files and sample data to DBFS
to prepare for running the dlt-meta demo pipeline.

Usage:
    python upload_to_dbfs.py --profile <databricks-profile>
"""

import argparse
import subprocess
import sys
from pathlib import Path


def run_command(cmd):
    """Execute a shell command and return the result."""
    print(f"Running: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Error: {result.stderr}")
        return False
    print(f"Success: {result.stdout}")
    return True


def upload_directory(local_path, dbfs_path, profile=None):
    """Upload a local directory to DBFS."""
    cmd = ["databricks", "fs", "cp", "-r", str(local_path), dbfs_path]
    if profile:
        cmd.extend(["--profile", profile])
    return run_command(cmd)


def main():
    parser = argparse.ArgumentParser(description="Upload demo files to DBFS")
    parser.add_argument(
        "--profile",
        "-p",
        help="Databricks CLI profile to use",
        default=None
    )
    parser.add_argument(
        "--base-path",
        help="Base DBFS path for the demo",
        default="dbfs:/dlt-meta-demo"
    )

    args = parser.parse_args()

    # Get the project root directory
    script_dir = Path(__file__).parent
    project_root = script_dir.parent

    print("=" * 60)
    print("DLT-META Demo - Upload to DBFS")
    print("=" * 60)

    # Upload configuration files
    uploads = [
        (project_root / "conf", f"{args.base_path}/conf"),
        (project_root / "data", f"{args.base_path}/data"),
    ]

    success = True
    for local_path, dbfs_path in uploads:
        print(f"\nUploading {local_path} to {dbfs_path}...")
        if not upload_directory(local_path, dbfs_path, args.profile):
            success = False
            print(f"Failed to upload {local_path}")

    if success:
        print("\n" + "=" * 60)
        print("All files uploaded successfully!")
        print("=" * 60)
        print(f"\nConfiguration files available at: {args.base_path}/conf")
        print(f"Sample data available at: {args.base_path}/data")
        print("\nNext steps:")
        print("1. Upload the pipeline notebook to your Databricks workspace")
        print("2. Create a DLT pipeline using the Databricks UI or CLI")
        print("3. Configure the pipeline with the onboarding file path")
    else:
        print("\n" + "=" * 60)
        print("Some uploads failed. Please check the errors above.")
        print("=" * 60)
        sys.exit(1)


if __name__ == "__main__":
    main()
