# Normalization: UNF to 1NF to 2NF to 3NF

Dataset: Zomato Delivery Operations Analytics Dataset (45,584 rows, 20 columns). The design follows two sources: the Phase 0 proposal (the five planned tables) and the CDADS swimlane diagram (the steps and the database operations on each table). A raw column is stored only if the proposal or the swimlane needs it.

Every table below uses real rows from `data/raw/Zomato_Dataset.csv`. The same 5 orders are followed through every step: 3 deliveries by courier `KOCRES09DEL01` and 2 by courier `KOCRES09DEL02`.

**An honest starting point.** The example in the brief starts from nested JSON with a repeating list of items. This dataset is different: it is already flat, with one row per delivery and no lists inside a row. So there is no repeating group to remove, and no partial dependency is possible. Once the columns the system does not need are left out, the real work is separating what belongs to the courier, the order and the delivery. Where a normal form needs no change, this document says so instead of inventing a split.

---

## Step 1: UNF (the raw file, keeping the 12 columns the design uses)

One row per delivery. The other 8 columns of the raw file are listed in Step 6 with the reason each is not stored.

| ID | Delivery_person_ID | Delivery_person_Ratings | Restaurant_latitude | Restaurant_longitude | Delivery_location_latitude | Delivery_location_longitude | Order_Date | Time_Orderd | Time_Order_picked | Type_of_vehicle | Time_taken (min) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0xcd2a | KOCRES09DEL01 | 4.9 | 10.000706 | 76.349516 | 10.070706 | 76.419516 | 18-02-2022 | 21:50 | 22:05 | motorcycle | 28 |
| 0xd2d9 | KOCRES09DEL01 | 4.6 | 10.000706 | 76.349516 | 10.110706 | 76.459516 | 16-02-2022 | 22:15 | 22:20 | motorcycle | 20 |
| 0xd8cc | KOCRES09DEL01 | 4.7 | 10.000706 | 76.349516 | 10.010706 | 76.359516 | 13-02-2022 | 09:20 | 09:30 | motorcycle | 15 |
| 0xd74e | KOCRES09DEL02 | 4.8 | 10.000706 | 76.349516 | 10.050706 | 76.399516 | 15-02-2022 | 19:55 | 20:05 | motorcycle | 26 |
| 0xc1fc | KOCRES09DEL02 | 4.8 | 10.000706 | 76.349516 | 10.130706 | 76.479516 | 12-02-2022 | 22:15 | 22:20 | scooter | 26 |

Problems visible in the raw rows:
- The courier is only a code on each row, so the same courier repeats (45,584 rows for 1,320 couriers).
- Pickup coordinates repeat on every order from the same place (704 distinct pairs in 45,584 rows).
- Courier rating and vehicle sit in the same row as the order, so it is unclear whether they describe the courier or the delivery.
- Time columns come in mixed formats (4,068 fractions of a day in `Time_Orderd` alone; see the dataset card).

---

## Step 2: 1NF

**Rule:** every column holds one atomic value, there are no repeating groups, and each row is identified by a key.

**Checked on real data:**
- `ID` has 45,584 distinct values in 45,584 rows, so it identifies every row.
- No column holds a list or several values: the courier code (for example `KOCRES09DEL01`) is a single identifier and is kept whole, because the design never needs its parts.
- Each coordinate is its own column.

**Dependency removed:** none. The raw file is already in 1NF. The mixed time formats and the text `NaN` for missing values are cleaning jobs for Phase IV; they do not change the table structure.

| ID | Delivery_person_ID | Order_Date | Time_Orderd | Time_Order_picked | Time_taken (min) |
|---|---|---|---|---|---|
| 0xcd2a | KOCRES09DEL01 | 18-02-2022 | 21:50 | 22:05 | 28 |
| 0xd2d9 | KOCRES09DEL01 | 16-02-2022 | 22:15 | 22:20 | 20 |
| 0xd8cc | KOCRES09DEL01 | 13-02-2022 | 09:20 | 09:30 | 15 |
| 0xd74e | KOCRES09DEL02 | 15-02-2022 | 19:55 | 20:05 | 26 |
| 0xc1fc | KOCRES09DEL02 | 12-02-2022 | 22:15 | 22:20 | 26 |

---

## Step 3: 2NF

**Rule:** no non-key column may depend on only part of a composite key.

**Result: no split is needed.** The key is the single column `ID`, so a partial dependency cannot exist. Every non-key column depends on the whole key.

**Dependency removed:** none.

| ID | Delivery_person_ID | Delivery_person_Ratings | Type_of_vehicle | Time_taken (min) |
|---|---|---|---|---|
| 0xcd2a | KOCRES09DEL01 | 4.9 | motorcycle | 28 |
| 0xd2d9 | KOCRES09DEL01 | 4.6 | motorcycle | 20 |
| 0xd8cc | KOCRES09DEL01 | 4.7 | motorcycle | 15 |
| 0xd74e | KOCRES09DEL02 | 4.8 | motorcycle | 26 |
| 0xc1fc | KOCRES09DEL02 | 4.8 | scooter | 26 |

---

## Step 4: 3NF

**Rule:** no non-key column may depend on another non-key column (transitive dependency).

I tested the dependencies against all 45,584 rows before deciding where each column goes.

| Tested dependency | Result on the real data | Decision |
|---|---|---|
| `Delivery_person_ID` determines the courier's age | No: every courier has at least 4 different ages | Age is not a courier fact (and is not stored at all, see Step 6) |
| `Delivery_person_ID` determines the courier's rating | No: every courier has at least 3 different ratings | Rating stays on DELIVERIES |
| `Delivery_person_ID` determines the vehicle type | No: every courier has at least 2 different vehicle types | Vehicle type stays on DELIVERIES |
| Pickup coordinates determine anything else about the order | No other column describes a restaurant (no name, no ID) | Pickup coordinates stay on ORDERS |

### 4a. Courier

**Dependency removed:** the courier repeated on every delivery row. The courier is an entity of its own: the swimlane queries a COURIERS table for an available driver, and the proposal gives it an availability status. `ID` to `Delivery_person_ID` to the courier's status is a transitive dependency, so the courier moves to COURIERS. The raw data gives only the courier code; `current_status` is new and the load can default it to Active.

| courier_id | current_status |
|---|---|
| KOCRES09DEL01 | Active (new) |
| KOCRES09DEL02 | Active (new) |

**What does not move to COURIERS.** The proposal lists Vehicle_Type and Rating on COURIERS, but the test above shows they change from delivery to delivery for the same courier. Rows of one courier, `KOCRES09DEL01`:

| ID | Delivery_person_ID | Delivery_person_Age | Delivery_person_Ratings | Type_of_vehicle |
|---|---|---|---|---|
| 0xcd2a | KOCRES09DEL01 | 22 | 4.9 | motorcycle |
| 0xd2d9 | KOCRES09DEL01 | 26 | 4.6 | motorcycle |
| 0xd8cc | KOCRES09DEL01 | 23 | 4.7 | motorcycle |

So rating and vehicle type depend on the delivery, not on the courier, and they correctly stay on DELIVERIES. A courier's current rating is calculated from those rows (see the data dictionary).

### 4b. Order and delivery

Each raw row is one order and also its delivery, a 1-to-1 pair. Splitting them follows the proposal and the swimlane: an order is created first (step "Insert new record into order table"), and the delivery record is created later when a courier is assigned. The order-side facts go to ORDERS. The delivery-side facts go to DELIVERIES.

**Dependency removed:** order facts and delivery facts that describe different events were mixed in one row.

**ORDERS**

| order_id | order_date | order_time | pickup_latitude | pickup_longitude | drop_latitude | drop_longitude |
|---|---|---|---|---|---|---|
| 0xcd2a | 18-02-2022 | 21:50 | 10.000706 | 76.349516 | 10.070706 | 76.419516 |
| 0xd2d9 | 16-02-2022 | 22:15 | 10.000706 | 76.349516 | 10.110706 | 76.459516 |
| 0xd8cc | 13-02-2022 | 09:20 | 10.000706 | 76.349516 | 10.010706 | 76.359516 |
| 0xd74e | 15-02-2022 | 19:55 | 10.000706 | 76.349516 | 10.050706 | 76.399516 |
| 0xc1fc | 12-02-2022 | 22:15 | 10.000706 | 76.349516 | 10.130706 | 76.479516 |

**DELIVERIES** (`D1` to `D5` are illustrative keys; real keys are assigned in Phase IV)

| delivery_id | order_id | courier_id | vehicle_type | courier_rating | delivery_status | pickup_time | time_taken_mins |
|---|---|---|---|---|---|---|---|
| D1 | 0xcd2a | KOCRES09DEL01 | motorcycle | 4.9 | Delivered (new) | 22:05 | 28 |
| D2 | 0xd2d9 | KOCRES09DEL01 | motorcycle | 4.6 | Delivered (new) | 22:20 | 20 |
| D3 | 0xd8cc | KOCRES09DEL01 | motorcycle | 4.7 | Delivered (new) | 09:30 | 15 |
| D4 | 0xd74e | KOCRES09DEL02 | motorcycle | 4.8 | Delivered (new) | 20:05 | 26 |
| D5 | 0xc1fc | KOCRES09DEL02 | scooter | 4.8 | Delivered (new) | 22:20 | 26 |

`delivery_status` is not in the raw data. The swimlane updates it when the courier picks up and delivers, so it is added; every loaded row would be Delivered. `delivery_time` (set by the swimlane step "Calculate final delivery time") has no raw column and is left empty in the sample.

---

## Step 5: Final 3NF tables and many-to-many check

| Table | Rows expected at load | Source |
|---|---|---|
| ORDERS | 45,584 | raw data |
| DELIVERIES | 45,584 | raw data |
| COURIERS | 1,320 | raw data |
| ALERTS | 0 (filled by PL/SQL) | proposal, swimlane |
| PERFORMANCE_LOG | 0 (filled by PL/SQL) | proposal, swimlane |

That is 5 related tables, the minimum the brief asks for. See `erd.png` and `data_dictionary.md`.

**Many-to-many.** Couriers and orders are linked many-to-many over time (a courier makes many deliveries, and an order could in principle be reassigned). DELIVERIES is the table that resolves this: it sits between COURIERS and ORDERS and carries its own data (vehicle, rating, status, times). In this data each order has exactly one delivery, so ORDERS to DELIVERIES is one-to-zero-or-one. No further junction table is needed.

---

## Step 6: Mapping of every raw field

"Conversion" lists the work for the Phase IV cleaning checklist.

| # | Raw field | Target | Conversion / cleaning in Phase IV |
|---|---|---|---|
| 1 | ID | ORDERS.order_id, DELIVERIES.order_id | Keep as text. Unique, no cleaning needed. |
| 2 | Delivery_person_ID | COURIERS.courier_id, DELIVERIES.courier_id | Keep as text. Insert the 1,320 distinct codes into COURIERS first. |
| 3 | Delivery_person_Age | **Not stored** | Not in the proposal or the swimlane. Also unreliable: no courier has a single age, 38 values are below 18, 1,854 are missing. |
| 4 | Delivery_person_Ratings | DELIVERIES.courier_rating | Text to NUMBER. `NaN` to NULL (1,908). Investigate 53 values above 5. |
| 5 | Restaurant_latitude | ORDERS.pickup_latitude | Text to NUMBER. Handle 3,640 zero pairs and 431 negative values. |
| 6 | Restaurant_longitude | ORDERS.pickup_longitude | Text to NUMBER. Handle 3,640 zero pairs and 162 negative values. |
| 7 | Delivery_location_latitude | ORDERS.drop_latitude | Text to NUMBER. 3,640 values below 1 to review. |
| 8 | Delivery_location_longitude | ORDERS.drop_longitude | Text to NUMBER. Review together with field 7. |
| 9 | Order_Date | ORDERS.order_date | Text dd-mm-yyyy to DATE. |
| 10 | Time_Orderd | ORDERS.order_time | Three formats to one time value. `NaN` to NULL (1,731). |
| 11 | Time_Order_picked | DELIVERIES.pickup_time | Three formats (`HH:MM`, `HH:MM:SS`, fraction of a day) to one time value. |
| 12 | Weather_conditions | **Not stored** | CDADS has no way to record weather. The proposal has no weather source, so new deliveries could never fill it. 616 values are also missing. |
| 13 | Road_traffic_density | **Not stored** | Same reason as weather: no source in CDADS. 601 values are missing. |
| 14 | Vehicle_condition | **Not stored** | Not in the proposal or the swimlane, and it changes between rows of the same courier. |
| 15 | Type_of_order | **Not stored** | No step in the swimlane records it, and the proposal has no column for it. |
| 16 | Type_of_vehicle | DELIVERIES.vehicle_type | Keep the 4 values (motorcycle, scooter, electric_scooter, bicycle) as text; enforce them with a CHECK constraint. |
| 17 | multiple_deliveries | **Not stored** | Not in the proposal or the swimlane. If needed later it can be counted from DELIVERIES instead of stored. 993 values are missing. |
| 18 | Festival | **Not stored** | Not in the proposal or the swimlane. 228 values are missing. |
| 19 | City | **Not stored** | Not in the proposal or the swimlane. It holds an area category, not a city name, and 1,200 values are missing. |
| 20 | Time_taken (min) | DELIVERIES.time_taken_mins | Text to NUMBER. No missing values. |

Eight fields are not stored (3, 12, 13, 14, 15, 17, 18, 19). Nothing is removed from the raw file; they are left out of the design only.

---

## Step 7: Class demo, where one record ends up

Record `ID = 0xcdcd` (the first row of the file).

| Raw column | Raw value | Ends up in |
|---|---|---|
| ID | 0xcdcd | ORDERS.order_id, and DELIVERIES.order_id |
| Delivery_person_ID | DEHRES17DEL01 | COURIERS.courier_id, DELIVERIES.courier_id |
| Delivery_person_Age | 36 | not stored |
| Delivery_person_Ratings | 4.2 | DELIVERIES.courier_rating |
| Restaurant_latitude, longitude | 30.327968, 78.046106 | ORDERS.pickup_latitude, pickup_longitude |
| Delivery_location_latitude, longitude | 30.397968, 78.116106 | ORDERS.drop_latitude, drop_longitude |
| Order_Date | 12-02-2022 | ORDERS.order_date |
| Time_Orderd | 21:55 | ORDERS.order_time |
| Time_Order_picked | 22:10 | DELIVERIES.pickup_time |
| Weather_conditions | Fog | not stored |
| Road_traffic_density | Jam | not stored |
| Vehicle_condition | 2 | not stored |
| Type_of_order | Snack | not stored |
| Type_of_vehicle | motorcycle | DELIVERIES.vehicle_type |
| multiple_deliveries | 3 | not stored |
| Festival | No | not stored |
| City | Metropolitian | not stored |
| Time_taken (min) | 46 | DELIVERIES.time_taken_mins |

New values created at load: COURIERS.current_status = Active, DELIVERIES.delivery_status = Delivered, DELIVERIES.delivery_id (new key).

---

## Step 8: Differences from the Phase 0 proposal

The five proposal tables are kept: COURIERS, ORDERS, DELIVERIES, ALERTS, PERFORMANCE_LOG. The real data and the swimlane required these changes, which should be mentioned in class:

1. **Vehicle type and rating move from COURIERS to DELIVERIES.** In the data they change from delivery to delivery for the same courier (see 4a). A courier's current rating becomes a calculated value.
2. **ORDERS.Delivery_Location becomes four coordinate columns** (pickup and drop-off latitude and longitude), because the swimlane step submits both a pickup and a drop-off.
3. **Order_Timestamp is split into order_date and order_time**, because 1,731 order times are missing.
4. **DELIVERIES gains delivery_status**, because the swimlane updates the status at pickup and at delivery.
5. **Delivery_Time stays on DELIVERIES** as the proposal and swimlane require, but as a calculated (virtual) column, since the raw data has no such column.
6. **Eight raw fields are not stored** (Step 6).
