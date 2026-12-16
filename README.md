# Courier Delivery Analytics and Dispatch System (CDADS)

An Oracle database that follows every courier delivery from order to completion, enforces the business rules in PL/SQL, and gives dispatchers a live control center.

## Identity

| Item | Value |
|---|---|
| Project title | Courier Delivery Analytics and Dispatch System (CDADS) |
| Student | Hirwa Mihigo Honore |
| Student ID | 20252SEN088 |
| Group | I |
| PDB name | i_20252SEN088_mihigo_cdads_db |
| Course | INSY 8311 Database Development with PL/SQL (instructor: Eric Maniraguha) |
| Repository | https://github.com/honoremihigo/mihigo_20252SEN088_Courier_Dispatch_System |

## 1. Problem and objectives

**Problem.** Last-mile delivery is the most expensive and complex stage of the logistics chain (Transport Intelligence, 2026). Small courier businesses track drivers by hand or in scattered spreadsheets. The result is unpredictable delivery times, weak accountability, and no clear view of why delays happen or which couriers underperform. Dispatchers react to customer complaints instead of preventing late deliveries.

**Main objective.** Build an Oracle database that centralizes delivery tracking and courier performance, and warns dispatchers about delays before customers complain.

**Specific objectives**
1. Source a real delivery dataset, measure its quality, and design a Third Normal Form schema (Phase II).
2. Model the delivery process as a swimlane diagram that shows who does what and which table each step uses (Phase I).
3. Build the tables, constraints, indexes and views in Oracle, then clean and load about 45,000 real records (Phase IV).
4. Write the business logic in PL/SQL: order creation, courier assignment, status updates, delay alerts and courier scoring (Phase V).
5. Protect the data with triggers, an audit log, access control and injection-safe code (Phase VI).
6. Give dispatchers an interactive Control Center in Oracle APEX and an automatic nightly alert job (Phase VII).

## 2. Data source

| Item | Value |
|---|---|
| Dataset | Zomato Delivery Operations Analytics Dataset (Badole, 2023) |
| Link | https://www.kaggle.com/datasets/saurabhbadole/zomato-delivery-operations-analytics-dataset |
| Licence | <licence from the Kaggle page; also written in the dataset card> |
| Size | 45,584 rows, 20 columns, 6.1 MB (CSV) |
| Raw file | `data/raw/Zomato_Dataset.csv` (never edited; SHA-256 in the dataset card) |
| Dataset card | [data/dataset_card.md](data/dataset_card.md): source, quality counts, what one record means |

No names, phone numbers or ID numbers are present: couriers appear only as anonymous codes.

## 3. Business process (Phase I)

- **Modeling tool:** draw.io (diagrams.net).
- **Published diagram:** [open the interactive swimlane](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=courier-dispatch-system.drawio&dark=auto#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)
- **Explanation:** [docs/business_process/business_process_explanation.md](docs/business_process/business_process_explanation.md)

![Swimlane diagram](docs/business_process/courier-dispatch-system.png)

## 4. Database design (Phase II and IV)

- **ERD (crow's-foot):** `docs/design/erd.png` (source: `docs/design/erd.dot`)
- **Data dictionary and design decisions:** [docs/design/data_dictionary.md](docs/design/data_dictionary.md)
- **Normalization (UNF to 3NF):** [docs/design/normalization.md](docs/design/normalization.md)

![ERD](docs/design/erd.png)

Five tables in 3NF: COURIERS, ORDERS, DELIVERIES (loaded from the data) and ALERTS, PERFORMANCE_LOG (filled by PL/SQL). All constraints are named, enabled and validated.

## 5. How to run (in this order)

Requirements: Oracle Database 12c or later (identity and virtual columns), SQL Developer, and Oracle APEX for the innovation. Run every script with F5 (Run Script). Each script starts with a header that names the author, ID, group and project.

| Step | What | Scripts |
|---|---|---|
| 1 | Create the PDB, admin user and tablespaces; verify (as SYS) | `database/setup/01_create_pdb.sql` to `05_verify.sql`, in number order |
| 2 | Connect to the PDB as the project user and show its name | `SELECT SYS_CONTEXT('USERENV','CON_NAME') FROM dual;` |
| 3 | Create tables, constraints, indexes, views | `database/ddl/01_create_tables.sql` to `04_views.sql` |
| 4 | Create the staging table and load the CSV | `database/dml/05_staging_load.sql` (then the SQL Developer wizard or `zomato_stg.ctl`) |
| 5 | Clean and load the real tables | `database/dml/06_clean.sql`, `07_load_tables.sql` |
| 6 | Test constraints, cascades and data | `database/tests/08_constraint_tests.sql`, `09_cascade_tests.sql`, `10_validation.sql` (compare with `database/EXPECTED_RESULTS.md`) |
| 7 | Compile the PL/SQL (package specification first, package body last) | `plsql/packages/01_...spec.sql`, `plsql/functions/02` to `04`, `plsql/procedures/05` to `07`, `plsql/packages/08_...body.sql` |
| 8 | Run the window-function analyses | `plsql/analytics/01` to `04` |
| 9 | Triggers, audit log and security (Phase VI) | `plsql/triggers/` <list the scripts in number order> |
| 10 | Run the PL/SQL tests | `tests/` |
| 11 | Innovation: nightly job, then the APEX app | `innovation/scheduler/01` to `03`, `innovation/apex/APEX_BUILD_GUIDE.md` |
| 12 | Performance trace | `trace/` (TKPROF output) |

Query examples are in `queries/`. Evidence screenshots (each showing the PDB name) are in `screenshots/`.

## 6. PL/SQL, triggers and security

**PL/SQL (Phase V)**

| Object | Task it solves |
|---|---|
| `prc_create_order` | Validates both locations, then creates the order |
| `prc_assign_courier` | Gives the order to the Active courier idle the longest (one unit of work with a savepoint) |
| `prc_update_delivery_status` | Pickup, delivery, delay alert and performance log in one transaction (IN OUT parameter) |
| `fn_is_valid_location` | Validates coordinates |
| `fn_get_expected_minutes` | Looks up the average time for a vehicle type |
| `fn_get_courier_score` | Calculates a 0 to 100 score from speed and rating |
| `pkg_courier_analytics` | Groups the business settings, the user-defined exceptions, `fn_risk_level` and `prc_generate_delay_alerts` (explicit cursor, BULK COLLECT, FORALL). `fn_alert_text` is private. |

Window-function analyses (`plsql/analytics/`): RANK by vehicle type, LAG trend per courier, running total per day, 7-day moving average.

**Triggers, audit log and security (Phase VI)**

- Triggers: <name each trigger and the rule it enforces, for example the weekday and holiday rule>
- Audit log: <table name and the columns it records: user, date, table, operation, result>
- Access control: <users, roles and privileges>
- SQL injection: every procedure takes values as parameters and uses bind variables; no statement is built by joining text. APEX uses bind variables (`:P4_ORDER_ID`) only.
- Innovation security: the APEX app has no DML of its own; it only calls the procedures, so triggers and checks always run (see `innovation/README.md`).

## 7. Innovation

Options chosen in Phase 0 and built as planned: **User interface (Oracle APEX)** and **Smart automation (DBMS_SCHEDULER)**.

- An APEX **Dispatcher Control Center** shows KPIs, a courier leaderboard, active deliveries and delay alerts, and lets a dispatcher create an order, assign a courier and update a status by calling the PL/SQL procedures.
- A **nightly job** (`JOB_NIGHTLY_DELAY_ALERTS`, 01:00) runs `prc_generate_delay_alerts` so dispatchers start each day with alerts ready.

Details, versions, connection steps and screenshots: [innovation/README.md](innovation/README.md)

## 8. Data pipeline, challenges and future work

![Data pipeline](docs/pipeline/data_pipeline.png)

The raw CSV is checked and designed (Phase II), loaded into the PDB through a staging table and cleaned (Phase IV), processed by PL/SQL (Phase V), protected by triggers and the audit log (Phase VI), and finally shown to dispatchers by APEX and the nightly job (Phase VII).

**Challenges and how I solved them**

| Challenge | Solution |
|---|---|
| Times came in three formats (HH:MM, HH:MM:SS and spreadsheet fractions), and "24:05" for just after midnight | One conversion function; hour 24 moves to the next day; every step counted in `clean_log` |
| 3,640 rows had the placeholder location 0,0, and some coordinates had a wrong sign | Fixed the sign, emptied the placeholder locations, and added CHECK rules so 0,0 can never be entered again |
| The same courier code showed different ratings and vehicles | Tested the dependency on all rows, then kept those facts on the delivery, not the courier |
| Weather and traffic could not be recorded by the system | Left them out of the design, because no process step could ever fill them |
| Oracle has no ON UPDATE CASCADE, and constraint names are limited in length | Used permanent keys, a documented key-change procedure and shortened names |
| Deciding who commits | Procedures never commit: the caller (APEX or the job) owns the transaction |

**Future work**
- Predict delivery time from distance, using the coordinates, to improve the expected-arrival value.
- Add a REST API (ORDS) so a courier mobile app can report pickup and delivery.
- Send the dispatcher an email or SMS for High alerts (UTL_MAIL or an SMS gateway).
- Add weather and traffic from an external service, so delay causes can be explained.
- Use Oracle Machine Learning to predict which orders will be late before they are assigned.
- Add a restaurants table with names, once the data source provides them.

## 9. Repository structure

```
README.md
data/                 raw/ (Zomato_Dataset.csv) and dataset_card.md
docs/                 research/, proposal/, business_process/, design/, pipeline/, presentation/, phase6_report.pdf
database/             setup/ (Phase III), ddl/, dml/, tests/
plsql/                procedures/, functions/, packages/, analytics/, triggers/
queries/              test and audit-log queries
tests/                PL/SQL test scripts and recorded results
trace/                TKPROF output
innovation/           README.md, interface.py, screenshots/
screenshots/          evidence showing the PDB name
```

## 10. References

Badole, S. (2023). *Zomato delivery operations analytics dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/saurabhbadole/zomato-delivery-operations-analytics-dataset

Odoo. (2026). *Courier management system* [Software documentation]. Odoo Documentation.

Oracle. (n.d.). *Oracle Application Express (APEX) documentation*. https://docs.oracle.com/en/database/oracle/apex/

Oracle. (n.d.). *Oracle Database documentation: PL/SQL language reference and DBMS_SCHEDULER*. https://docs.oracle.com/en/database/oracle/oracle-database/

Oracle. (2026). *How to use the PL/SQL API of the Oracle Spatial Network Data Model*. Oracle Help Center.

Silva, M., & Costa, T. (2022). Modeling and solving a rich vehicle routing problem for the delivery of goods in urban areas. *SciELO Logistics Journal, 15*(2), 45-60.

Transport Intelligence. (2026). *Global express & parcels 2026*. TI Insight.

Zhang, Y., & Li, W. (2026). Integrating AI and IoT for efficient courier logistics: A literature review on delivery time prediction and geofencing. *IEEE Transactions on Intelligent Transportation Systems, 27*(4), 112-125.
