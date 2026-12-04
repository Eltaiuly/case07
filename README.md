# case07 — Delivery Service Management System

Educational PostgreSQL database project for an urban courier and express delivery service.

## Project requirements
The project covers customer and address management, courier and vehicle assignment,
delivery zones, order processing, GPS-related delivery data, status tracking,
tariff calculation, payments, shifts, customer feedback and delivery issues.

## Files
| File | Description |
|---|---|
| `01_database_structure.sql` | Creates 13 tables, indexes, a trigger and a price function |
| `02_data_insert.sql` | Inserts sample records |
| `03_queries.sql` | Business operations and analytical SQL queries |
| `04_business_report.txt` | Business report |
| `presentation.md` | 8-slide presentation outline |

## Requirements
- PostgreSQL 13 or newer
- pgAdmin 4 or `psql`
- Git

## Run in pgAdmin
1. Create a database named `case07_delivery`.
2. Open Query Tool for that database.
3. Run `01_database_structure.sql`.
4. Run `02_data_insert.sql`.
5. Run `03_queries.sql` query by query or all at once.

## Run in terminal with psql
```bash
createdb -U postgres case07_delivery
psql -U postgres -d case07_delivery -f 01_database_structure.sql
psql -U postgres -d case07_delivery -f 02_data_insert.sql
psql -U postgres -d case07_delivery -f 03_queries.sql
```

If `createdb` is not available, create the database in pgAdmin first, then run
the three `psql` commands.

## Example price calculation
```sql
SELECT calculate_delivery_price(1, 'Standard', 3.2);
```

## Important note
The included records and coordinates are sample educational data, not live courier data.
The delayed-delivery report defines a delay as more than 60 minutes between pickup
and delivery.
