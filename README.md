# Retail Sales Analysis | Snowflake & dbt ELT Pipeline

![Snowflake](https://img.shields.io/badge/Snowflake-Data%20Warehouse-29B5E8?logo=snowflake&logoColor=white)
![dbt](https://img.shields.io/badge/dbt-Transformation-FF694B?logo=dbt&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Data%20Engineering-334155)
![GitHub](https://img.shields.io/badge/GitHub-Version%20Control-181717?logo=github)

## Project Overview

An end-to-end retail ELT proof of concept developed using Snowflake and dbt. The pipeline ingests CSV data, applies layered transformations, handles incremental inserts and updates, preserves customer history, and delivers analytics-ready fact and dimension tables for business reporting.

The objective is to demonstrate practical data engineering capabilities: reliable ingestion, reusable transformations, data quality, dimensional modelling and Git-based development. This is an independent learning project using simulated source-system events, not a production client deployment.

### Key Results

| Metric | Validated result |
| --- | ---: |
| Raw sales rows after all deliveries | 23,515 |
| Unique sales transactions in Silver and Gold | 23,502 |
| Duplicate deliveries handled | 10 |
| Existing transactions updated | 3 |
| Current customer versions | 793 |
| Historical customer versions | 5 |
| Total customer snapshot versions | 798 |

## Architecture

```mermaid
flowchart TD
    A[Local CSV batches] --> B[Snowflake internal stage]
    B --> C[COPY INTO landing tables]
    C --> D[Bronze - source staging]
    D --> E[Silver - cleansing and incremental processing]
    E --> F[Gold - facts and dimensions]
    E --> G[Customer snapshot - SCD Type 2]
    G --> H[Customer history view]
    F --> I[Monthly, regional and product marts]
    J[GitHub] <--> K[dbt Studio]
    K -. SQL transformations and tests .-> D
```

| Technology | Responsibility |
| --- | --- |
| Snowflake | Storage, compute, stages and data ingestion |
| dbt Studio | SQL/Jinja transformations, snapshots, tests and lineage |
| GitHub | Source control and incremental commits |
| SQL and YAML | Transformation logic, configuration and data quality |

## Dataset and Source Simulation

The project uses a Superstore retail dataset comprising 13 source CSV entities: sales, orders, customers, products, geography, cities, states, regions, countries, segments, categories, subcategories and shipping modes. The original transactions span 2014–2017.

Three deliveries simulate incoming source data. The duplicate records, formatting issues, customer segment changes and transaction corrections are deliberately introduced for learning and validation.

| Batch | Purpose | Incoming sales rows |
| --- | --- | ---: |
| 01 | Historical bulk load, 2014–2016 | 15,840 |
| 02 | New 2017 transactions and duplicate deliveries | 7,672 |
| 03 | Updates to existing transactions and customer segments | 3 |

## Snowflake Ingestion

The landing layer uses a named internal stage, CSV file format and explicit `COPY INTO` column mappings. The raw tables preserve deliveries and technical metadata:

- `BATCH_SEQ`: identifies the incoming batch.
- `SOURCE_FILE_NAME`: identifies the originating file.
- `SOURCE_ROW_NUMBER`: identifies the row in the source file.
- `INGESTED_AT`: captures the ingestion timestamp.

The architecture separates the source database (`RETAIL_RAW`) from the transformation database (`RETAIL_ANALYTICS`).

![Snowflake database and landing tables](screenshots/01_snowflake_setup.png)

![Staged CSV files](screenshots/02_internal_stage.png)

## dbt Transformation Architecture

| Layer | Implementation | Purpose |
| --- | --- | --- |
| Bronze | Staging models and ephemeral calendar helper | Type conversion, column standardization and metadata preservation |
| Silver | Views and incremental models | Cleansing, deduplication, joins and business logic |
| Gold | Tables and reporting views | Dimensional modelling and business analytics |
| Snapshots | Customer SCD Type 2 | Historical customer attribute tracking |

![dbt project lineage](screenshots/03_dbt_lineage.png)

### Bronze Layer

Source definitions reference Snowflake landing tables using `source()`. Staging models standardize column names and data types while retaining delivery metadata. The ephemeral calendar helper extracts distinct order dates and is compiled into downstream SQL without creating its own physical table.

### Silver Layer

The Silver models implement latest-record selection with `ROW_NUMBER()`, text standardization, geography and product hierarchy joins, shipping duration and profit margin calculations.

The sales model uses incremental `merge` with `sales_id` as the unique key. The order model is designed for incremental `append` of non-overlapping order batches. The batch watermark restricts incremental processing to the intended incoming deliveries.

### Gold Layer

The Gold layer provides a sales fact at one row per `sales_id`, supported by customer, product, order, geography and date dimensions. Business-facing marts summarize monthly revenue, regional performance and product performance. A separate customer history view exposes historical snapshot versions.

![Gold reporting outputs](screenshots/09_gold_marts.png)

## Incremental Processing and Deduplication

| Layer | Batch 01 | Batch 02 | Batch 03 |
| --- | ---: | ---: | ---: |
| Raw | 15,840 | 23,512 | 23,515 |
| Bronze | 15,840 | 23,512 | 23,515 |
| Silver | 15,840 | 23,502 | 23,502 |
| Gold | 15,840 | 23,502 | 23,502 |

The final raw-to-Gold difference consists of 10 duplicate deliveries and three superseded transaction versions. The MERGE strategy updates matching business keys rather than creating additional fact rows.

![Raw, Bronze, Silver and Gold record counts](screenshots/04_layer_validation.png)

![Incremental MERGE update verification](screenshots/05_incremental_merge.png)

## SCD Type 2 — Customer History

The customer snapshot uses the check strategy to detect changes in selected customer attributes. Previous versions are retained with their validity end timestamps while current versions remain active.

| Snapshot metric | Result |
| --- | ---: |
| Current customer versions | 793 |
| Historical customer versions | 5 |
| Total versions | 798 |

Snapshot validity timestamps represent the simulated changes observed during dbt execution. The fact model uses current customer keys; historical customer attributes are exposed separately rather than through a point-in-time fact join.

![Customer SCD Type 2 history](screenshots/06_scd2_history.png)

## Reusable Macros

- `standardize_text`: centralizes trimming and uppercase conversion.
- `calculate_profit_margin`: centralizes percentage calculation with division-by-zero protection where used.

These macros demonstrate reusable Jinja-based SQL generation and consistent transformation logic across models.

## Data Quality and Testing

The project defines generic dbt tests for uniqueness, mandatory keys, accepted values and relationships between the fact and dimension models. Business validation and final reconciliation are used to verify the trusted analytical data.

![dbt build and test output](screenshots/07_dbt_build.png)

## Automation and Deployment

The automation design uses a Snowflake Task for scheduled staged-file ingestion and a dbt deployment job to execute `dbt build`. The two schedules are independent; a production implementation would explicitly coordinate successful ingestion before transformation.

**Verification status:** Core transformations and three-batch data validation are complete. Scheduled ingestion, deployment job execution and the final unchanged-input rerun check should be documented after their successful execution.

<!-- Once verified, update the status above and uncomment these image links:
![Snowflake Task execution history](screenshots/10_task_history.png)
![dbt deployment job execution](screenshots/11_dbt_job.png)
-->

## Repository Layout

```text
models/
├── bronze/          # Source definitions and staging models
├── silver/          # Cleansing and incremental transformations
└── gold/            # Fact, dimensions, marts and tests
macros/              # Reusable SQL/Jinja logic
snapshots/           # Customer history configuration
tests/               # Custom data tests, where present
dbt_project.yml      # Project configuration
README.md
```

## Execution Workflow

1. Create the Snowflake warehouse, databases, landing tables, file format and internal stage.
2. Upload the initial CSV batch and execute the ingestion SQL.
3. Configure dbt development credentials and connect the GitHub repository.
4. Run `dbt build` to establish the models, tests and initial snapshot.
5. Load each subsequent batch separately and run `dbt build` after each delivery.
6. Verify incremental inserts, updates, deduplication and historical customer versions.
7. Configure and validate scheduled ingestion and deployment, then suspend unneeded schedules to conserve trial credits.

## Business Insights

The Gold marts support analysis of revenue and profit trends, regional sales, product and category performance, and customer segmentation. The three-batch simulation demonstrates how these datasets can be maintained as source records arrive and change.

![GitHub development and commit history](screenshots/08_commit_history.png)

## Project Scope and Limitations

- Historical Superstore data is used for a small-scale proof of concept.
- Source changes are synthetic and reproducible; they are not live retail events.
- Local CSV delivery to the internal stage is manual; scheduled ingestion is a separate automation step.
- The incremental watermark assumes the planned batch order; production-grade recovery would require durable checkpoints and late-arrival handling.
- The date dimension contains observed order dates, rather than a complete continuous calendar.
- No credentials or private keys are included in this repository. Source data should only be redistributed if its license permits it.

## Author

**Arka Kundu** — Data Engineering | Snowflake | dbt | SQL

[GitHub Profile](https://github.com/Arka056)
