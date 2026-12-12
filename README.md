# Courier Delivery Analytics and Dispatch System (CDADS)

**Student:** Hirwa Mihigo Honore (ID 20252SEN088)
**Course:** INSY 8311, Database Development with PL/SQL
**Instructor:** Eric Maniraguha
**Repository:** https://github.com/honoremihigo/mihigo_20252SEN088_Courier_Dispatch_System

CDADS is an Oracle database that follows each courier delivery from order placement to completion. It gives dispatchers the metrics they need to see why deliveries run late and which couriers underperform. Business rules live in PL/SQL, and Oracle APEX is used for the dispatcher dashboard.

---

## Phase I: Business Process Modeling

**Goal of this phase:** show, before any table is built, how a delivery moves through the system and who does what at each step. The result is a swimlane diagram of the full delivery process, with the database operation marked on every step.

### View the diagram

**[Open the interactive swimlane in draw.io](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=courier-dispatch-system.drawio&dark=auto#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)**

The link opens the draw.io viewer, where you can zoom, pan and switch layers. The same diagram is stored in this repository as an image: `docs/business_process/courier-dispatch-system.drawio.pdf`.

### What the diagram shows

| Item | Detail |
|---|---|
| Lanes | Customer, System (Oracle database), Dispatcher, Courier |
| Start and end | 1 start (customer needs a delivery), 2 ends (order rejected, process complete) |
| Decisions | 2: *Is the order valid?* and *Was the delivery delayed?* |
| Database operations | Each step is tagged `[CREATE]`, `[RETRIEVE]` or `[UPDATE]` |
| Tables touched | ORDERS, COURIERS, DELIVERIES, ALERTS, PERFORMANCE_LOG |

A step-by-step explanation of the diagram is in [`docs/business_process/business_process_explanation.md`](docs/business_process/business_process_explanation.md).

---

## Project phases

| Phase | Content | Status |
|---|---|---|
| Phase 0 | Project proposal: problem, solution, data source, planned tables and PL/SQL features | Done |
| **Phase I** | **Business process modeling (swimlane diagram)** | **Done, see above** |
| Phase II | Data sourcing, normalization to 3NF, ERD and data dictionary | Done, see `data/` and `docs/design/` |
| Later phases | Oracle build and data cleaning, PL/SQL, APEX dashboard | To do |

---

## Repository structure

```
README.md
data/
  raw/Zomato_Dataset.csv
  dataset_card.md
docs/
  business_process/
    business_process_explanation.md
    courier-dispatch-system.png
  design/
    normalization.md
    erd.png
    data_dictionary.md
```

## Data source

Zomato Delivery Operations Analytics Dataset (Badole, 2023), Kaggle: https://www.kaggle.com/datasets/saurabhbadole/zomato-delivery-operations-analytics-dataset
