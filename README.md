# CMS Healthcare Analytics Pipeline

An end-to-end data engineering and analytics project built on publicly available
CMS (Centers for Medicare & Medicaid Services) hospital data.

**Business question:** Which US hospitals are underperforming on readmission rates,
patient satisfaction, and spending efficiency — and what's driving the gap?

---

## Architecture

```
CMS Data (5 datasets)
        ↓
Airflow DAG — download, validate, schedule
        ↓
dbt Staging  — clean, rename, type-cast
dbt Intermediate — dim_hospitals, fct_readmissions, fct_patient_satisfaction
dbt Marts    — mart_hospital_scorecard (composite risk scoring)
        ↓
Looker Studio — interactive portfolio dashboard
```

## Stack

| Layer         | Tool                        |
|---------------|-----------------------------|
| Orchestration | Apache Airflow 2.8          |
| Transform     | dbt Core + DuckDB           |
| Language      | Python 3.11, SQL            |
| Containerisation | Docker + Docker Compose  |
| Visualisation | Looker Studio               |
| Data source   | data.cms.gov (public)       |

## Datasets

| Dataset                        | Rows    | Key metrics                        |
|--------------------------------|---------|------------------------------------|
| Hospital General Information   | ~5,400  | Ownership, type, star rating       |
| Unplanned Hospital Visits      | ~95,000 | 30-day readmission rates           |
| Patient Survey (HCAHPS)        | ~80,000 | Satisfaction scores across domains |
| Timely and Effective Care      | ~60,000 | Treatment quality measures         |
| Medicare Hospital Spending     | ~30,000 | Spending ratio vs national avg     |

## dbt Models

```
models/
├── staging/          # One model per source — clean & rename only
│   ├── stg_hospitals.sql
│   ├── stg_readmissions.sql
│   ├── stg_hcahps.sql
│   ├── stg_timely_care.sql
│   └── stg_spending.sql
├── intermediate/     # Business logic — joins, aggregations, window functions
│   ├── dim_hospitals.sql
│   ├── fct_readmissions.sql
│   └── fct_patient_satisfaction.sql
└── marts/            # Final wide model powering the dashboard
    └── mart_hospital_scorecard.sql
```

## Key SQL techniques showcased

- Window functions: `RANK()`, `PERCENT_RANK()`, `STDDEV()` over partitions
- Conditional aggregation: `AVG(CASE WHEN measure_id = ... THEN score END)`
- Multi-source joins across 4 datasets
- Z-score based risk scoring
- Composite weighted scoring model
- dbt tests: `unique`, `not_null`, `accepted_values`

## How to run

**Prerequisites:** Docker Desktop installed

```bash
# 1. Clone the repo
git clone https://github.com/yourusername/cms-healthcare-pipeline
cd cms-healthcare-pipeline

# 2. Download CMS data files from data.cms.gov
#    Place CSVs in data/raw/

# 3. Start the stack
docker-compose up -d

# 4. Initialise Airflow (first time only)
docker-compose run airflow-init

# 5. Open Airflow UI
open http://localhost:8080
# Login: admin / admin

# 6. Enable and trigger the DAG: cms_healthcare_pipeline

# 7. View dbt docs (optional)
cd dbt && dbt docs generate && dbt docs serve
```

## Key findings

- **21% of hospitals** fall in the high-risk readmission tier,
  exposing them to CMS penalties of up to 3% of Medicare reimbursements
- **15 percentage point gap** between best and worst performing states
- **Non-profit hospitals** outperform for-profit facilities on readmission rates
- **Strong correlation** between patient satisfaction and readmission outcomes

## Dashboard

[View live Looker Studio dashboard →](#)  *(https://datastudio.google.com/s/u5BVT9Ab7xI)*

---

*Data source: Centers for Medicare & Medicaid Services — data.cms.gov*
*Data is publicly available and updated quarterly.*
