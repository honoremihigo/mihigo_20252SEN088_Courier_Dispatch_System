import streamlit as st
import oracledb
import pandas as pd

st.set_page_config(page_title="CDADS Dashboard", page_icon="🚚", layout="wide")


DB_USER = "mihigo_admin"
DB_PASS = "Mihigo"
DB_DSN  = "localhost:1521/i_20252sen088_mihigo_cdads_db"
# ---------------------------------------

@st.cache_resource
def get_conn():
    return oracledb.connect(user=DB_USER, password=DB_PASS, dsn=DB_DSN)

@st.cache_data(ttl=30)
def q(sql: str) -> pd.DataFrame:
    return pd.read_sql(sql, get_conn())

def run_plan(sql: str, stmt_id: str) -> str:
    """Run EXPLAIN PLAN and return the formatted plan as text."""
    conn = get_conn()
    with conn.cursor() as cur:
        cur.execute(f"EXPLAIN PLAN SET STATEMENT_ID = '{stmt_id}' FOR {sql}")
        cur.execute(f"""
            SELECT PLAN_TABLE_OUTPUT
              FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, '{stmt_id}', 'BASIC +COST +ROWS'))
        """)
        rows = cur.fetchall()
    return "\n".join(r[0] for r in rows)

# ---------- Header ----------
st.title("🚚 Courier Delivery Analytics & Dispatch System")
try:
    pdb = q("SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual")["PDB_NAME"][0]
    st.caption(f"Live on PDB: **{pdb}** — data reads straight from Oracle")
except Exception as e:
    st.error(f"Connection problem: {e}")
    st.stop()

# ---------- Tabs ----------
tab_overview, tab_deliv, tab_couriers, tab_analytics, tab_alerts, tab_index = st.tabs(
    ["📊 Overview", "📦 Deliveries", "🚴 Couriers", "🔎 Analytics", "🚨 Alerts", "⚡ Index Demo"]
)

# =================== TAB 1: OVERVIEW ===================
with tab_overview:
    m1, m2, m3, m4 = st.columns(4)
    total_del = q("SELECT COUNT(*) c FROM deliveries")["C"][0]
    active_c = q("SELECT COUNT(*) c FROM vw_active_couriers")["C"][0]
    alerts_n = q("SELECT COUNT(*) c FROM alerts")["C"][0]
    avg_min  = q("SELECT NVL(ROUND(AVG(time_taken_mins),1),0) r FROM deliveries WHERE time_taken_mins IS NOT NULL")["R"][0]

    m1.metric("Total Deliveries", f"{int(total_del):,}")
    m2.metric("Active Couriers",  f"{int(active_c):,}")
    m3.metric("Alerts Raised",    f"{int(alerts_n):,}")
    m4.metric("Avg Delivery Time", f"{float(avg_min):.1f} min")

    st.divider()
    left, right = st.columns([3, 2])

    with left:
        st.subheader("📈 Deliveries per Day")
        daily = q("""
            SELECT TO_CHAR(delivery_day,'YYYY-MM-DD') AS day,
                   total_deliveries, avg_time_mins, slowest_mins
              FROM vw_daily_delivery_summary
             ORDER BY delivery_day
        """)
        if len(daily):
            st.line_chart(daily.set_index("DAY")[["TOTAL_DELIVERIES"]])
        else:
            st.info("No delivered rows yet — insert some sample deliveries.")

    with right:
        st.subheader("🏆 Top 5 Couriers")
        top5 = q("""
            SELECT courier_id, COUNT(*) AS deliveries,
                   ROUND(AVG(time_taken_mins),1) AS avg_mins
              FROM deliveries
             GROUP BY courier_id
             ORDER BY deliveries DESC
             FETCH FIRST 5 ROWS ONLY
        """)
        st.dataframe(top5, use_container_width=True, hide_index=True)

# =================== TAB 2: DELIVERIES ===================
with tab_deliv:
    st.subheader("📦 All Deliveries (from vw_delivery_report)")

    c1, c2, c3 = st.columns(3)
    with c1:
        statuses = q("SELECT DISTINCT delivery_status FROM vw_delivery_report")["DELIVERY_STATUS"].tolist()
        picked = st.multiselect("Status", statuses, default=statuses)
    with c2:
        min_r = st.slider("Min rating", 0.0, 5.0, 0.0, 0.1)
    with c3:
        limit = st.number_input("Max rows", 10, 5000, 500, 50)

    where = ["1=1"]
    if picked:
        s = ",".join(f"'{x}'" for x in picked)
        where.append(f"delivery_status IN ({s})")
    if min_r > 0:
        where.append(f"NVL(courier_rating,0) >= {min_r}")

    df = q(f"""
        SELECT delivery_id, order_id, order_date, order_time,
               courier_id, courier_status, vehicle_type,
               courier_rating, delivery_status,
               TO_CHAR(pickup_time,'YYYY-MM-DD HH24:MI') AS pickup,
               time_taken_mins,
               TO_CHAR(delivery_time,'YYYY-MM-DD HH24:MI') AS delivered
          FROM vw_delivery_report
         WHERE {' AND '.join(where)}
         ORDER BY delivery_id DESC
         FETCH FIRST {int(limit)} ROWS ONLY
    """)
    st.dataframe(df, use_container_width=True, hide_index=True)

# =================== TAB 3: COURIERS ===================
with tab_couriers:
    st.subheader("🚴 Courier Leaderboard (from vw_courier_summary)")

    leaders = q("""
        SELECT courier_id, current_status, total_deliveries,
               avg_time_mins, avg_rating
          FROM vw_courier_summary
         ORDER BY total_deliveries DESC
         FETCH FIRST 25 ROWS ONLY
    """)
    st.dataframe(leaders, use_container_width=True, hide_index=True)

    st.markdown("**Couriers with ≥ 40 deliveries (fastest first)**")
    fast = q("""
        SELECT courier_id, COUNT(*) deliveries,
               ROUND(AVG(time_taken_mins),1) avg_mins
          FROM deliveries
         GROUP BY courier_id
        HAVING COUNT(*) >= 40
         ORDER BY avg_mins
         FETCH FIRST 10 ROWS ONLY
    """)
    st.dataframe(fast, use_container_width=True, hide_index=True)

# =================== TAB 4: ANALYTICS ===================
with tab_analytics:
    st.subheader("🔎 Pre-built Analytical Queries")

    a, b = st.columns(2)

    with a:
        st.markdown("**10 Slowest Deliveries (3-table join)**")
        slow = q("""
            SELECT o.order_id, o.order_date, c.courier_id,
                   d.vehicle_type, d.time_taken_mins
              FROM deliveries d
              JOIN orders   o ON o.order_id   = d.order_id
              JOIN couriers c ON c.courier_id = d.courier_id
             ORDER BY d.time_taken_mins DESC, o.order_id
             FETCH FIRST 10 ROWS ONLY
        """)
        st.dataframe(slow, use_container_width=True, hide_index=True)

    with b:
        st.markdown("**Subquery: deliveries slower than average**")
        slow_n = q("""
            SELECT COUNT(*) AS slower_than_average
              FROM deliveries
             WHERE time_taken_mins > (SELECT AVG(time_taken_mins) FROM deliveries)
        """)
        st.metric("Count", f"{int(slow_n['SLOWER_THAN_AVERAGE'][0]):,}")

        st.markdown("**Subquery: deliveries of top-rated couriers (≥4.8)**")
        top_n = q("""
            SELECT COUNT(*) AS deliveries_of_top_rated_couriers
              FROM deliveries
             WHERE courier_id IN (
                 SELECT courier_id FROM deliveries
                  GROUP BY courier_id
                 HAVING AVG(courier_rating) >= 4.8
             )
        """)
        st.metric("Count", f"{int(top_n['DELIVERIES_OF_TOP_RATED_COURIERS'][0]):,}")

    st.markdown("**Correlated subquery: each courier's slowest delivery (sample 2 couriers)**")
    worst = q("""
        SELECT d.courier_id, d.order_id, d.time_taken_mins
          FROM deliveries d
         WHERE d.time_taken_mins = (
               SELECT MAX(x.time_taken_mins) FROM deliveries x
                WHERE x.courier_id = d.courier_id)
           AND d.courier_id IN ('DEHRES17DEL01','KOCRES09DEL01')
    """)
    st.dataframe(worst, use_container_width=True, hide_index=True)

    st.markdown("**Orders with complete pickup location**")
    geo = q("""
        SELECT o.order_id, o.pickup_latitude, o.pickup_longitude,
               TO_CHAR(d.pickup_time,'HH24:MI') AS pickup_clock
          FROM orders o
          JOIN deliveries d ON d.order_id = o.order_id
         WHERE o.pickup_latitude IS NOT NULL
         FETCH FIRST 10 ROWS ONLY
    """)
    st.dataframe(geo, use_container_width=True, hide_index=True)

# =================== TAB 5: ALERTS & PERFORMANCE ===================
with tab_alerts:
    st.subheader("🚨 Alerts")
    alerts = q("""
        SELECT alert_id, delivery_id, risk_level, alert_message,
               TO_CHAR(created_at,'YYYY-MM-DD HH24:MI') AS created
          FROM alerts
         ORDER BY created_at DESC
         FETCH FIRST 30 ROWS ONLY
    """)
    if len(alerts):
        st.dataframe(alerts, use_container_width=True, hide_index=True)
        st.bar_chart(alerts.groupby("RISK_LEVEL").size())
    else:
        st.info("No alerts yet — the PL/SQL alert generator hasn't fired.")

    st.subheader("📊 Courier Performance Log")
    perf = q("""
        SELECT courier_id, average_delay_percentage
          FROM performance_log
         ORDER BY average_delay_percentage DESC
         FETCH FIRST 30 ROWS ONLY
    """)
    st.dataframe(perf, use_container_width=True, hide_index=True)

# =================== TAB 6: INDEX DEMO ===================
with tab_index:
    st.subheader("⚡ Index Impact — before vs. after")
    st.caption("Great slide for your presentation: the same query, two plans.")

    # Check if index exists
    idx_df = q("""
        SELECT index_name, status, tablespace_name
          FROM user_indexes
         WHERE index_name = 'IDX_DELIVERIES_COURIER_STATUS'
    """)
    has_idx = len(idx_df) > 0

    if has_idx:
        st.success("✅ Index IDX_DELIVERIES_COURIER_STATUS exists")
        st.dataframe(idx_df, use_container_width=True, hide_index=True)
    else:
        st.warning("⚠️ Index IDX_DELIVERIES_COURIER_STATUS does NOT exist yet.")

    query = """
        SELECT delivery_id, order_id, time_taken_mins
          FROM deliveries
         WHERE courier_id = 'DEHRES17DEL01'
           AND delivery_status = 'Delivered'
    """

    c1, c2 = st.columns(2)

    with c1:
        st.markdown("**Current plan**")
        if st.button("Run EXPLAIN PLAN", key="run_plan"):
            try:
                plan = run_plan(query, "st_app_plan")
                st.code(plan, language="text")
            except Exception as e:
                st.error(f"Could not run EXPLAIN PLAN: {e}")

    with c2:
        st.markdown("**Expected difference**")
        st.markdown("""
        - **Before index** → `TABLE ACCESS FULL` (reads every row in DELIVERIES)
        - **After index**  → `INDEX RANGE SCAN` on `IDX_DELIVERIES_COURIER_STATUS`
          followed by `TABLE ACCESS BY INDEX ROWID`

        The composite index on `(courier_id, delivery_status)` lets Oracle jump straight
        to one courier's delivered rows instead of scanning the whole table.
        """)


# =================== ANALYTICS: WINDOW FUNCTIONS ===================
# "Late" means more than 30 minutes, same as cdads_pkg.c_target_mins
RULE = "rule AS (SELECT 30 AS target_mins FROM dual)"

with tab_analytics:
    st.divider()

    st.markdown("**Q1. Most reliable couriers (at least 10 finished deliveries)**")
    reliable = q(f"""
        WITH {RULE},
        stats AS (
          SELECT d.courier_id, COUNT(*) AS finished,
                 ROUND(100 * AVG(CASE WHEN d.time_taken_mins <= r.target_mins THEN 1 ELSE 0 END), 2) AS on_time_pct
            FROM deliveries d CROSS JOIN rule r
           WHERE d.delivery_status = 'Delivered' AND d.time_taken_mins IS NOT NULL
           GROUP BY d.courier_id
          HAVING COUNT(*) >= 10)
        SELECT DENSE_RANK() OVER (ORDER BY on_time_pct DESC) AS reliability_rank,
               courier_id, finished, on_time_pct
          FROM stats
         ORDER BY reliability_rank, courier_id
         FETCH FIRST 20 ROWS ONLY
    """)
    st.dataframe(reliable, use_container_width=True, hide_index=True)

    st.markdown("**Q2. Is lateness getting better or worse?**")
    late = q(f"""
        WITH {RULE},
        daily AS (
          SELECT o.order_date,
                 ROUND(100 * AVG(CASE WHEN d.time_taken_mins > r.target_mins THEN 1 ELSE 0 END), 2) AS late_pct
            FROM deliveries d
            JOIN orders o ON o.order_id = d.order_id
           CROSS JOIN rule r
           WHERE d.delivery_status = 'Delivered' AND d.time_taken_mins IS NOT NULL
           GROUP BY o.order_date)
        SELECT order_date, late_pct,
               LAG(late_pct) OVER (ORDER BY order_date) AS previous_day_pct,
               late_pct - LAG(late_pct) OVER (ORDER BY order_date) AS change_points
          FROM daily
         ORDER BY order_date
    """)
    if len(late):
        st.line_chart(late.set_index("ORDER_DATE")[["LATE_PCT"]])
    st.dataframe(late, use_container_width=True, hide_index=True)

    st.markdown("**Q3. Month-to-date delivery volume**")
    running = q("""
        WITH daily AS (
          SELECT o.order_date, COUNT(*) AS deliveries_that_day
            FROM deliveries d
            JOIN orders o ON o.order_id = d.order_id
           GROUP BY o.order_date)
        SELECT order_date, deliveries_that_day,
               SUM(deliveries_that_day) OVER (PARTITION BY TRUNC(order_date, 'MM')
                                              ORDER BY order_date) AS month_to_date
          FROM daily
         ORDER BY order_date
    """)
    st.dataframe(running, use_container_width=True, hide_index=True)

    st.markdown("**Q4. Vehicle types compared with the fleet average**")
    vehicles = q("""
        SELECT DISTINCT vehicle_type,
               ROUND(AVG(time_taken_mins) OVER (PARTITION BY vehicle_type), 2) AS vehicle_avg_mins,
               ROUND(AVG(time_taken_mins) OVER (), 2) AS fleet_avg_mins,
               COUNT(*) OVER (PARTITION BY vehicle_type) AS finished
          FROM deliveries
         WHERE delivery_status = 'Delivered' AND time_taken_mins IS NOT NULL
         ORDER BY vehicle_avg_mins DESC
    """)
    st.dataframe(vehicles, use_container_width=True, hide_index=True)