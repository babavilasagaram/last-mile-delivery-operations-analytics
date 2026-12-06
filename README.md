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

Install PostgreSQL and make sure both `createdb` and `psql` are available in your PowerShell `PATH`. Open PowerShell in the project root, then create a fresh database and load the schema and data:

```powershell
createdb -U postgres last_mile_delivery
psql -U postgres -d last_mile_delivery -f .\sql\01_schema.sql
psql -U postgres -d last_mile_delivery -f .\sql\02_import.sql
```

Replace `postgres` with your PostgreSQL role if you use a different one. If PowerShell says `createdb` or `psql` is not recognized, add PostgreSQL's `bin` folder (for example, `C:\Program Files\PostgreSQL\18\bin`) to `PATH`, or call the executables by their full path.

The import script reads `data/*.csv` relative to the current directory, so run it from the project root. It is intended to load an empty schema once. To reload, create a new empty database and rerun the commands above; this avoids silently duplicating rows.

Then run the quality checks and analysis scripts:

```powershell
psql -U postgres -d last_mile_delivery -f .\sql\03_data_quality.sql
psql -U postgres -d last_mile_delivery -f .\sql\04_sprint3_exploration.sql
psql -U postgres -d last_mile_delivery -f .\sql\05_sprint4_analysis.sql
```

Each analysis query is labeled in the SQL file. Results can be saved to a text file by adding `-o results.txt` to an individual `psql` command.

## Data model

| Parent table | Child table | Relationship |
| --- | --- | --- |
| `customers` | `orders` | One customer can place many orders; each order references one customer. |
| `orders` | `deliveries` | One order can have zero or many delivery records; each record references one order. |
| `drivers` | `deliveries` | One driver can handle many delivery records; each record references one driver. |
| `vehicles` | `deliveries` | One vehicle can be assigned to many delivery records; each record references one vehicle. |

`delivery_zone_id` is stored directly on customers and orders because the supplied diagram has no zone lookup table. The order's zone is the relevant snapshot for order and delivery analysis. Foreign keys enforce the four relationships shown above.

## Important interpretation notes

- The supplied `deliveries` data contains 3,500 rows for 2,075 distinct orders; 925 orders have no linked delivery row. These orders are retained in demand and customer analyses and are explicitly counted in data-quality and problem queries.
- `delivery_attempt` is not unique within an order. There are repeated `(order_id, delivery_attempt)` pairs, and some orders have more delivery rows than the largest attempt label. The analysis therefore reports delivery-record outcomes and does not assume the column alone defines a unique chronological attempt sequence.
- `Delivered`, `Failed`, `Pending`, and `Rescheduled` remain distinct categories. A non-Delivered row is not automatically a failed order.
- `actual_delivery_date` is nullable: it is populated on all Delivered rows and blank on the other three statuses in this dataset.
- `total_value` has no currency code in the source, so results are reported in source value units without a currency symbol.
- The CSVs include customer and driver names. Keep the project files within the intended workspace when sharing or publishing results.

## Completion status

The CSV row counts, key uniqueness, foreign-key references, status values, numeric ranges, and date/status consistency were checked against the supplied files. The SQL scripts are prepared for PostgreSQL. Follow the setup commands above to load the database and run the analyses.
