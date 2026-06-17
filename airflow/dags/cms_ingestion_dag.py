"""
CMS Healthcare Data Pipeline — Ingestion DAG
=============================================
Downloads 5 CMS datasets, validates them, and
writes clean CSVs to the data/raw/ folder.
dbt transformation is triggered on success.
"""

from __future__ import annotations

import os
import logging
from datetime import datetime, timedelta
from pathlib import Path

import pandas as pd
import requests
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator

log = logging.getLogger(__name__)

# ── Config ────────────────────────────────────────────────────────────────────
RAW_DIR = Path("/opt/airflow/data/raw")
RAW_DIR.mkdir(parents=True, exist_ok=True)

CMS_DATASETS = {
    "hospital_general": {
        "url": "https://data.cms.gov/provider-data/api/1/datastore/query/xubh-q36u/0",
        "filename": "hospital_general.csv",
        "required_columns": ["facility_id", "facility_name", "state"],
        "description": "Hospital General Information",
    },
    "readmissions": {
        "url": "https://data.cms.gov/provider-data/api/1/datastore/query/632h-zaca/0",
        "filename": "readmissions.csv",
        "required_columns": ["facility_id", "measure_id", "score"],
        "description": "Unplanned Hospital Visits (Readmissions)",
    },
    "hcahps": {
        "url": "https://data.cms.gov/provider-data/api/1/datastore/query/dgck-syfz/0",
        "filename": "hcahps.csv",
        "required_columns": ["facility_id", "hcahps_measure_id"],
        "description": "Patient Survey (HCAHPS)",
    },
    "timely_care": {
        "url": "https://data.cms.gov/provider-data/api/1/datastore/query/yv7e-xc69/0",
        "filename": "timely_care.csv",
        "required_columns": ["facility_id", "measure_id"],
        "description": "Timely and Effective Care",
    },
    "spending": {
        "url": "https://data.cms.gov/provider-data/api/1/datastore/query/nrth-mfg3/0",
        "filename": "spending.csv",
        "required_columns": ["facility_id"],
        "description": "Medicare Hospital Spending Per Patient",
    },
}

DEFAULT_ARGS = {
    "owner": "portfolio",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
    "email_on_failure": False,
}

# ── Helper functions ──────────────────────────────────────────────────────────

def download_cms_dataset(dataset_key: str, **context) -> dict:
    """Download a CMS dataset and save as CSV."""
    config = CMS_DATASETS[dataset_key]
    output_path = RAW_DIR / config["filename"]

    log.info(f"Downloading: {config['description']}")

    try:
        # CMS API supports pagination — fetch all pages
        all_results = []
        offset = 0
        limit  = 500

        while True:
            params = {"limit": limit, "offset": offset}
            response = requests.get(config["url"], params=params, timeout=60)
            response.raise_for_status()

            data = response.json()
            results = data.get("results", [])

            if not results:
                break

            all_results.extend(results)
            offset += limit

            # CMS returns total count — stop when we have everything
            total = data.get("count", 0)
            log.info(f"  Fetched {len(all_results):,} / {total:,} rows")

            if len(all_results) >= total:
                break

        df = pd.DataFrame(all_results)
        df.to_csv(output_path, index=False)

        log.info(f"  Saved {len(df):,} rows → {output_path}")
        return {"dataset": dataset_key, "rows": len(df), "path": str(output_path)}

    except requests.RequestException as e:
        log.error(f"Download failed for {dataset_key}: {e}")
        raise


def validate_dataset(dataset_key: str, **context) -> None:
    """Validate a downloaded CSV — check shape, required columns, nulls."""
    config  = CMS_DATASETS[dataset_key]
    path    = RAW_DIR / config["filename"]

    log.info(f"Validating: {config['description']}")

    if not path.exists():
        raise FileNotFoundError(f"Dataset file not found: {path}")

    df = pd.read_csv(path, encoding="latin-1")

    # Normalize column names to lowercase for consistent checking
    df.columns = (
        df.columns
        .str.strip()
        .str.lower()
        .str.replace(' ', '_')
        .str.replace(r'[^a-z0-9_]', '', regex=True)
    )

    # 1. Row count check
    if len(df) == 0:
        raise ValueError(f"Dataset {dataset_key} is empty")
    log.info(f"  Rows: {len(df):,}")

    # 2. Required columns check
    missing_cols = [c for c in config["required_columns"] if c not in df.columns]
    if missing_cols:
        raise ValueError(f"Missing required columns in {dataset_key}: {missing_cols}")
    log.info(f"  Required columns: ✅")

    # 3. Facility ID null check
    if "facility_id" in df.columns:
        null_ids = df["facility_id"].isna().sum()
        if null_ids > 0:
            log.warning(f"  Null Facility IDs: {null_ids}")
    log.info(f"  Validation passed ✅")


def log_pipeline_summary(**context) -> None:
    """Log a summary of all downloaded datasets."""
    log.info("=" * 50)
    log.info("CMS INGESTION SUMMARY")
    log.info("=" * 50)
    for key, config in CMS_DATASETS.items():
        path = RAW_DIR / config["filename"]
        if path.exists():
            df   = pd.read_csv(path, encoding="latin-1", nrows=1)
            size = path.stat().st_size / 1024
            log.info(f"  ✅ {config['description']}: {size:.1f} KB")
        else:
            log.warning(f"  ❌ {config['description']}: MISSING")
    log.info("=" * 50)


# ── DAG definition ────────────────────────────────────────────────────────────

with DAG(
    dag_id="cms_healthcare_pipeline",
    description="Ingest CMS hospital data → validate → trigger dbt",
    default_args=DEFAULT_ARGS,
    start_date=datetime(2024, 1, 1),
    schedule_interval="0 6 * * 1",  # Every Monday at 6am
    catchup=False,
    tags=["healthcare", "cms", "portfolio"],
) as dag:

    # ── Download tasks (one per dataset) ─────────────────────────────────────
    download_tasks = {}
    for key in CMS_DATASETS:
        download_tasks[key] = PythonOperator(
            task_id=f"download_{key}",
            python_callable=download_cms_dataset,
            op_kwargs={"dataset_key": key},
        )

    # ── Validation tasks ──────────────────────────────────────────────────────
    validate_tasks = {}
    for key in CMS_DATASETS:
        validate_tasks[key] = PythonOperator(
            task_id=f"validate_{key}",
            python_callable=validate_dataset,
            op_kwargs={"dataset_key": key},
        )

    # ── Summary task ──────────────────────────────────────────────────────────
    summary = PythonOperator(
        task_id="log_summary",
        python_callable=log_pipeline_summary,
    )

    # ── dbt run (triggered after all datasets validated) ─────────────────────
    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=(
            "cd /opt/airflow/dbt && "
            "dbt run --profiles-dir . --project-dir . && "
            "dbt test --profiles-dir . --project-dir ."
        ),
    )

    # ── Task dependencies ─────────────────────────────────────────────────────
    # download → validate → summary → dbt
    for key in CMS_DATASETS:
        download_tasks[key] >> validate_tasks[key]

    list(validate_tasks.values()) >> summary >> dbt_run
