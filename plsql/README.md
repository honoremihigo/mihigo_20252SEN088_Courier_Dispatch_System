# Phase V: PL/SQL Development

Hirwa Mihigo Honore | 20252SEN088 | Group I | Courier Delivery Analytics and Dispatch System (CDADS)

## Objects and run order

| # | File | Object | Type of work |
|---|---|---|---|
| 01 | packages/01_cdads_pkg_spec.sql | cdads_pkg (spec) | public constants and procedures |
| 02 | functions/02_fn_courier_rating.sql | fn_courier_rating | lookup |
| 03 | functions/03_fn_is_courier_eligible.sql | fn_is_courier_eligible | validation |
| 04 | functions/04_fn_delay_pct.sql | fn_delay_pct | calculation |
| 05 | functions/05_fn_risk_level.sql | fn_risk_level | calculation |
| 06 | procedures/06_pr_refresh_performance.sql | pr_refresh_performance | cursor and bulk processing |
| 07 | procedures/07_pr_set_courier_status.sql | pr_set_courier_status | activate or deactivate a courier |
| 08 | packages/08_cdads_pkg_body.sql | cdads_pkg (body) | assign_courier, update_status, private raise_delay_alert |

Four public procedures (two packaged, two standalone), one private procedure and four functions.

## Design questions

### 1. What problem does each one solve, and why in the database?
| Object | Problem |
|---|---|
| assign_courier | Gives an order to one suitable courier, without two dispatchers taking the same courier or order |
| update_status | Moves a delivery Assigned > Picked Up > Delivered and records a delay alert |
| pr_refresh_performance | Rebuilds each courier's delay percentage |
| pr_set_courier_status | Takes a courier on or off duty without abandoning an unfinished delivery |
| fn_risk_level | Turns a delivery time into a risk level |
| fn_courier_rating | Looks up a courier's average rating |
| fn_is_courier_eligible | Decides whether a courier may take work |
| fn_delay_pct | Calculates how often a courier is late |

These rules protect the data, so they belong next to it. Any application (web, mobile, script) gets the
same rules, row locks work inside one transaction, and bulk work avoids sending thousands of rows over the network.

### 2. What happens if a column type or size changes?
Parameters and variables that hold column values use `%TYPE`, so they follow the column after recompiling.

### 3. Which values may change?
Target time (30 minutes), the High-risk margin (15), the minimum rating (3.5), status names and risk
levels are constants in the package specification. The bulk batch size (500) is a constant in the procedure.
Exception: the analytics queries are plain SQL and cannot read package constants, so each states the
30-minute target once in its WITH clause and must be changed there too.

### 4. Which errors can happen, and what does the user see?
| Code | Raised by | Meaning |
|---|---|---|
| -20001 | assign_courier | order does not exist |
| -20002 | assign_courier | order already has a delivery |
| -20003 | assign_courier | courier inactive, busy or rated too low |
| -20004 | assign_courier | courier does not exist |
| -20005 | assign_courier | no courier available |
| -20006 | assign_courier | vehicle type missing (ORA-01400) or too long (ORA-12899) |
| -20010 | update_status | delivery does not exist (NO_DATA_FOUND) |
| -20011 | update_status | status change not allowed |
| -20012 | update_status | time taken missing or outside 1-999 |
| -20020 | fn_courier_rating, fn_delay_pct | courier does not exist (NO_DATA_FOUND) |
| -20030 | raise_delay_alert | alert could not be saved |
| -20040 | pr_refresh_performance | refresh failed |
| -20041 | pr_refresh_performance | courier does not exist |
| -20050 | pr_set_courier_status | courier does not exist (NO_DATA_FOUND) |
| -20051 | pr_set_courier_status | status is not Active or Inactive |
| -20052 | pr_set_courier_status | courier has an unfinished delivery |
| -20060 | fn_risk_level | delivery time missing or below 1 |
| -20099 | several | unexpected error, with the Oracle message attached |

Predefined exceptions used: NO_DATA_FOUND, ZERO_DIVIDE and OTHERS. fn_delay_pct returns NULL for
ZERO_DIVIDE, and fn_is_courier_eligible returns 'N' for an unknown courier, because those are answers
and not failures.

### 5. Where does COMMIT happen?
In the calling program. A caller may need several actions to succeed together, and a COMMIT inside a
procedure would make that impossible. Each procedure sets a SAVEPOINT and rolls back only its own work
when it fails, so the caller's earlier changes survive.

### 6. What do the window functions tell the business?
| Query | Shows | Possible decision |
|---|---|---|
| Q1 DENSE_RANK | Most reliable couriers | Reward them, or give them urgent orders |
| Q2 LAG | Change in late percentage from the previous day with data | Investigate days where lateness jumps |
| Q3 SUM OVER | Deliveries accumulated in each month | Plan how many couriers are needed |
| Q4 AVG OVER | Each vehicle type against the fleet average | Change which vehicles are used |

**Results observed:** _add one sentence per query with the real figures after running it._

Q4 shows a difference, not a cause: a vehicle type may simply be given longer trips.

### 7. How is compilation proved?
`tests/01_compile_check.sql` lists every object with its status (VALID) and queries USER_ERRORS, which must be empty.

### 8. Naming convention
| Item | Prefix or form | Example |
|---|---|---|
| Package | name_pkg | cdads_pkg |
| Standalone function / procedure | fn_ / pr_ | fn_delay_pct, pr_refresh_performance |
| Packaged subprogram | verb_noun | assign_courier |
| Parameter / variable / constant | p_ / v_ / c_ | p_order_id, v_count, c_batch |
| Cursor / exception / type | cur_ / e_ / t_ | cur_couriers, e_no_order, t_ids |

The prefix shows where a name comes from and stops a variable being confused with a column.

## Cursor and bulk processing
Updating performance figures handles every courier, so pr_refresh_performance reads them with an explicit
cursor, fetches 500 at a time with BULK COLLECT and writes with FORALL. This cuts the switching between the
SQL and PL/SQL engines. For a single courier the difference is negligible.

## Testing
| Question | Answered by |
|---|---|
| Normal inputs | F01, F04, F10, F13-F15, S01, S02, A01, A03, U02, U05, P01, P02 |
| Boundaries | F05, F06, A02, U04, B01-B04 (30, 31, 45, 46 minutes), F02, F11, F13, F14, P03 |
| Invalid inputs and their errors | F03, F12, F16, S03-S05, A04-A11, U01, U03, U06, U07, P04 |
| Expected against actual | every line prints PASS or FAIL with both values, saved by SPOOL |
| Failed transaction leaves data unchanged | tests/03_transaction_tests.sql, Part A |

The tests use rows starting with TEST_ and remove them. Run them on a development database only.
