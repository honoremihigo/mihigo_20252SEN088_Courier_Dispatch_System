# CDADS Dashboard

A Streamlit dashboard for the **Courier Delivery Analytics and Dispatch System (CDADS)**, an AUCA INSY 8311 (Database Development with PL/SQL) capstone project. It reads live data from an Oracle pluggable database (PDB).

## Features

| Tab | What it shows |
|---|---|
| Overview | Total deliveries, active couriers, alerts, average delivery time, deliveries per day, top 5 couriers by volume |
| Deliveries | Delivery report with status, minimum rating and row limit filters |
| Couriers | Leaderboard of 25 couriers, and the fastest couriers with 40 or more deliveries |
| Analytics | Join, subquery and correlated subquery examples, plus orders with pickup coordinates |
| Alerts | The 30 latest alerts, their risk level breakdown, and the courier performance log |
| Index Demo | Checks for an index and shows the `EXPLAIN PLAN` of a sample query |

## Requirements

- Python 3.9 or later
- Oracle Database with the CDADS PDB open and the listener running
- The CDADS schema loaded (see below)

`oracledb` runs in Thin mode here, so Oracle Instant Client is not needed (Oracle Database 12.1 or later).

## Database objects used

| Type | Names |
|---|---|
| Tables | `deliveries`, `orders`, `couriers`, `alerts`, `performance_log` |
| Views | `vw_active_couriers`, `vw_daily_delivery_summary`, `vw_delivery_report`, `vw_courier_summary` |
| Index (optional) | `idx_deliveries_courier_status` |

Run your table, data, view and PL/SQL scripts before starting the dashboard.

## Setup

1. Create a virtual environment and install the dependencies:

   ```bash
   python -m venv venv
   source venv/bin/activate        # Windows: venv\Scripts\activate
   pip install streamlit oracledb pandas
   ```

2. Set your connection details at the top of `interface.py`:

   ```python
   DB_USER = "your_user"
   DB_PASS = "your_password"
   DB_DSN  = "localhost:1521/your_pdb_service_name"
   ```

   Do not commit a real password to a public repository.

3. Start the app:

   ```bash
   streamlit run app.py
   ```

   It opens at http://localhost:8501.

## Index demo

1. Open the **Index Demo** tab and click **Run EXPLAIN PLAN** while the index does not exist. Save the output.
2. Create the index:

   ```sql
   CREATE INDEX idx_deliveries_courier_status
       ON deliveries (courier_id, delivery_status);
   ```

3. Wait at least 30 seconds (query results are cached), refresh the page and run the plan again.

The expected change is from `TABLE ACCESS FULL` to `INDEX RANGE SCAN`. Oracle's optimizer decides this from table size and statistics, so it may still choose a full scan, especially on a small table.

## Troubleshooting

| Problem | Check |
|---|---|
| `Connection problem` on startup | The PDB is open, the listener is running and the service name matches (`lsnrctl status`) |
| `ORA-00942: table or view does not exist` | The scripts were run as the same user set in `DB_USER` |
| Data looks out of date | Results are cached for 30 seconds |

## Known limitations

- Clearing every status in the Deliveries filter shows all statuses, not none.
- The Alerts risk chart counts only the 30 latest alerts.
- All sessions share one database connection, which is not re-opened if it drops.
