# Last-Mile Delivery Operations Analytics

A PostgreSQL project for QuickRoute Logistics. It follows the supplied project brief from ER-diagram interpretation through database setup, data exploration, objective-based SQL, and business recommendations.

## Project contents

```text
data/                         Supplied CSV source files
sql/01_schema.sql             PostgreSQL tables, keys, checks, and indexes
sql/02_import.sql             psql \copy commands for the five CSV files
sql/03_data_quality.sql       Row-count, relationship, date, and grain checks
sql/04_sprint3_exploration.sql Eight Sprint 3 questions
sql/05_sprint4_analysis.sql   Queries for all five Sprint 4 objectives
docs/business_understanding.md Sprint 1.4 logical investigation plans
docs/findings.md              Findings calculated from the supplied CSV data
```

## Database setup

Install PostgreSQL and make sure `psql` is available. From this project directory, create a fresh database and load the schema and data:

```powershell
createdb last_mile_delivery
psql -d last_mile_delivery -f sql/01_schema.sql
psql -d last_mile_delivery -f sql/02_import.sql
```

The import script reads `data/*.csv` relative to the current directory, so run it from the project root. It is intended to load an empty schema once. To reload, create a new empty database and rerun the two commands; this avoids silently duplicating rows.

Then run the quality checks and analysis scripts:

```powershell
psql -d last_mile_delivery -f sql/03_data_quality.sql
psql -d last_mile_delivery -f sql/04_sprint3_exploration.sql
psql -d last_mile_delivery -f sql/05_sprint4_analysis.sql
```

Each analysis query is labeled in the SQL file. Results can be saved to a text file by adding `-o results.txt` to an individual `psql` command.

## Data model

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ DELIVERIES : has_records
    DRIVERS ||--o{ DELIVERIES : handles
    VEHICLES ||--o{ DELIVERIES : assigned_to
```

`delivery_zone_id` is stored directly on customers and orders because the supplied diagram has no zone lookup table. The order's zone is the relevant snapshot for order and delivery analysis. Foreign keys enforce the four relationships shown above.

## Important interpretation notes

- The supplied `deliveries` data contains 3,500 rows for 2,075 distinct orders; 925 orders have no linked delivery row. These orders are retained in demand and customer analyses and are explicitly counted in data-quality and problem queries.
- `delivery_attempt` is not unique within an order. There are repeated `(order_id, delivery_attempt)` pairs, and some orders have more delivery rows than the largest attempt label. The analysis therefore reports delivery-record outcomes and does not assume the column alone defines a unique chronological attempt sequence.
- `Delivered`, `Failed`, `Pending`, and `Rescheduled` remain distinct categories. A non-Delivered row is not automatically a failed order.
- `actual_delivery_date` is nullable: it is populated on all Delivered rows and blank on the other three statuses in this dataset.
- `total_value` has no currency code in the source, so results are reported in source value units without a currency symbol.
- The CSVs include customer and driver names. Keep the project files within the intended workspace when sharing or publishing results.

## Completion status

The CSV row counts, key uniqueness, foreign-key references, status values, numeric ranges, and date/status consistency were checked against the supplied files. The SQL scripts are prepared for PostgreSQL; this environment does not have the PostgreSQL client installed, so the scripts could not be executed here. Follow the setup commands above to run them in PostgreSQL.
