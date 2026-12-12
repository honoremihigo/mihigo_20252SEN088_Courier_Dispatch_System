# Dataset card: Zomato Delivery Operations Analytics Dataset

Project: Courier Delivery Analytics and Dispatch System (CDADS), INSY 8311, Phase II.
This file describes the raw data in `data/raw/`. The raw file is stored exactly as downloaded and has never been edited.

## 1. Description

| Item | Value |
|---|---|
| Name | Zomato Delivery Operations Analytics Dataset |
| Author | Saurabh Badole (2023), as cited in the Phase 0 proposal |
| Source link | https://www.kaggle.com/datasets/saurabhbadole/zomato-delivery-operations-analytics-dataset |
| Licence | **[FILL IN]** copy the "License" field from the Kaggle dataset page. I could not read it from the page text. |
| Date collected | **[FILL IN]** the date you downloaded the file |
| File | `data/raw/Zomato_Dataset.csv` |
| Format | CSV, comma-separated, one header row, UTF-8 text |
| Size | 6,371,825 bytes (about 6.1 MB) |
| Records | 45,584 (requirement: at least 500) |
| Columns | 20 |
| SHA-256 | `e33e182ebb9c1d7e0f54c83c0cef6ddc5aa98d203e8888d33ab68cca3a079cba` (proves the file was not changed) |

**What one record represents:** one food delivery. A single row holds the order (time, restaurant and drop-off coordinates, type of food), the courier who delivered it (anonymised code, age, rating, vehicle), the conditions during the delivery (weather, traffic, festival) and how long it took in minutes.

**Period covered:** 44 distinct order dates, from 11-02-2022 to 06-04-2022 (format dd-mm-yyyy).

## 2. Personal data and anonymisation

- No names, phone numbers, ID numbers, addresses or e-mail addresses appear in any column.
- Couriers appear only as coded values such as `DEHRES17DEL01` (1,320 distinct codes). No further anonymisation was needed.
- Restaurant and drop-off locations are latitude/longitude pairs without a name or street address.

## 3. Columns

| # | Column | Meaning | Missing |
|---|---|---|---|
| 1 | ID | Order code (e.g. `0xcdcd`), unique per row | 0 |
| 2 | Delivery_person_ID | Anonymised courier code | 0 |
| 3 | Delivery_person_Age | Courier age | 1,854 |
| 4 | Delivery_person_Ratings | Courier rating | 1,908 |
| 5 | Restaurant_latitude | Pickup latitude | 0 |
| 6 | Restaurant_longitude | Pickup longitude | 0 |
| 7 | Delivery_location_latitude | Drop-off latitude | 0 |
| 8 | Delivery_location_longitude | Drop-off longitude | 0 |
| 9 | Order_Date | Date of the order, dd-mm-yyyy | 0 |
| 10 | Time_Orderd | Time the order was placed | 1,731 |
| 11 | Time_Order_picked | Time the order was picked up | 0 |
| 12 | Weather_conditions | Weather during the delivery | 616 |
| 13 | Road_traffic_density | Traffic during the delivery | 601 |
| 14 | Vehicle_condition | Vehicle condition code, 0 to 3 | 0 |
| 15 | Type_of_order | Snack, Meal, Drinks or Buffet | 0 |
| 16 | Type_of_vehicle | motorcycle, scooter, electric_scooter or bicycle | 0 |
| 17 | multiple_deliveries | Other deliveries carried at the same time | 993 |
| 18 | Festival | Yes or No | 228 |
| 19 | City | Area category (not a city name, see section 4) | 1,200 |
| 20 | Time_taken (min) | Delivery time in minutes (10 to 54) | 0 |

## 4. Quality report (counts only, nothing has been fixed)

Counts were produced by reading every column as text, so no value was altered or guessed.

**Missing values.** Missing values are written as the text `NaN`, not as empty cells.

| Column | Missing values |
|---|---|
| Delivery_person_Ratings | 1,908 |
| Delivery_person_Age | 1,854 |
| Time_Orderd | 1,731 |
| City | 1,200 |
| multiple_deliveries | 993 |
| Weather_conditions | 616 |
| Road_traffic_density | 601 |
| Festival | 228 |
| **Total** | **9,131 missing cells in 4,225 rows (9.3% of rows)** |

**Duplicates.** 0 duplicate rows and 0 duplicate `ID` values.

**Dates and times stored in mixed formats.**
- `Order_Date` is text in dd-mm-yyyy; all 45,584 values parse as dates.
- `Time_Orderd`: 39,785 values are `HH:MM`, 4,068 are spreadsheet-style fractions of a day (for example `0.458333333`), 1,731 are missing.
- `Time_Order_picked`: 40,577 values are `HH:MM`, 880 are `HH:MM:SS`, 4,127 are fractions of a day.

**Numbers stored as text.** The 9 numeric columns (age, rating, four coordinates, vehicle condition, multiple deliveries, time taken) all arrive as text and need conversion to NUMBER. Every non-missing value converts cleanly (0 conversion failures), and no units or currency symbols are mixed in.

**Out-of-range values.**
- 53 ratings are above 5 (maximum 6).
- 38 couriers are younger than 18 (minimum age 15).

**Suspicious coordinates.**
- 3,640 rows have restaurant coordinates of exactly 0, 0. The same 3,640 rows have a drop-off latitude below 1 (values such as 0.01 to 0.13), so both locations are unusable in these rows.
- 431 rows have a negative restaurant latitude and 162 a negative restaurant longitude. Restaurant locations appear as 704 distinct pairs, but only 389 pairs when the sign is ignored, so the same place is stored in several versions.

**Spelling and naming.**
- The area category `Metropolitian` is misspelled in 34,087 rows (should be Metropolitan).
- Column headers contain typos or inconsistent styles: `Time_Orderd`, lower-case `multiple_deliveries`, and `Time_taken (min)` with a space and brackets.
- The column `City` holds only 3 area categories (Metropolitian, Urban, Semi-Urban), not city names. City information exists only inside the courier code, which carries 22 city prefixes.
- Whitespace problems: 0. Spelling variants within the categorical columns: 0.

**Inconsistent courier details.** The same courier code does not keep the same details across rows. For every one of the 1,320 couriers:
- age has at least 4 different values (median 17);
- rating has at least 3 different values (median 9);
- vehicle type has at least 2 different values (median 3);
- vehicle condition has at least 2 different values.

This is why these details belong to the delivery and not to the courier (see `normalization.md`).

**Structure of the courier code.** All 45,584 rows follow the pattern `<CITY>RES<nn>DEL<nn>` (for example `DEH` + `RES17` + `DEL01`), with 22 city codes. Each courier has between 5 and 67 deliveries (median 41).

## 5. Known limits

- The data has no restaurant ID or restaurant name, so a restaurant can only be identified by its coordinates.
- There is no courier assignment time and no delivery end time. It is not stated whether `Time_taken (min)` is measured from the order or from the pickup.
- All cleaning is left to Phase IV.
