# Power BI Build Guide — 3 Report Pages in One `.pbix`

Time needed: **1.5 – 2 hours** the first time. Power BI Desktop is free (Windows): Microsoft Store ▸ "Power BI Desktop".

Files you need from this repo:
- `01_Dataset/cleaned/orders.csv`, `customers.csv`, `restaurants.csv`
- `05_PowerBI_Dashboard/DAX_Measures.md` (copy-paste measures)
- `05_PowerBI_Dashboard/food_delivery_theme.json` (colours)
- `05_PowerBI_Dashboard/layout_reference/*.png` (where each visual goes)

Final output to save in this folder:
- `Food_Delivery_Dashboard.pbix`
- `PowerBI_Dashboard_1_Executive.png`, `PowerBI_Dashboard_2_Branch.png`, `PowerBI_Dashboard_3_Customer.png` (your own screenshots)

---

## Step 1 — Load the data (Get Data)
1. Open Power BI Desktop ▸ **Home ▸ Get data ▸ Text/CSV** ▸ choose `orders.csv` ▸ **Transform Data** (not Load).
2. Repeat for `customers.csv` and `restaurants.csv` (Home ▸ New Source ▸ Text/CSV inside Power Query).

## Step 2 — Power Query (check data types)
In the Power Query window, click each column header's type icon and set:

| Table | Column | Type |
|---|---|---|
| orders | order_datetime | Date/Time |
| orders | order_date | **Date** |
| orders | item_total, discount_amount, net_food_value, delivery_fee, platform_fee, gst_amount, total_amount | Decimal number |
| orders | order_year, order_hour, items_count, delivery_time_min, customer_rating | Whole number |
| orders | delivery_distance_km | Decimal number |
| customers | signup_date | Date |
| restaurants | opened_date | Date |

Add 2 sort helper columns in `orders` (Add Column ▸ Conditional Column):
- `slot_order`: Breakfast=1, Lunch=2, Evening Snacks=3, Dinner=4, Late Night=5
- `band_order`: Under 30 min=1, 30-45 min=2, 45-60 min=3, 60+ min=4

Then **Home ▸ Close & Apply**.

## Step 3 — Data model (star schema)
1. Create the **Date table**: Modeling ▸ New table ▸ paste the `Date` code from `DAX_Measures.md`. Mark it as date table.
2. Go to **Model view** (left side, 3rd icon). Create relationships by dragging:
   - `customers[customer_id]` → `orders[customer_id]` (1 to many)
   - `restaurants[branch_id]` → `orders[branch_id]` (1 to many)
   - `Date[Date]` → `orders[order_date]` (1 to many)
3. Cross-filter direction: **Single** for all. Delete any relationship Power BI created automatically that is not in this list.
4. Sort columns (Table view ▸ select column ▸ Column tools ▸ Sort by column):
   `meal_slot` by `slot_order`, `delivery_time_band` by `band_order`, `Month-Year` by `YearMonth`, `Day Name` by `Day No`.
5. Create a hierarchy for drill-down: in `restaurants`, right-click `city` ▸ **Create hierarchy**, then drag `restaurant_name` and `branch_name` into it.

> Interview line: *"I built a star schema — one fact table (orders) and three dimension tables (customers, restaurants, Date) with one-to-many relationships."*

## Step 4 — Measures
Home ▸ Enter data ▸ name `_Measures` ▸ Load. Select it ▸ **New measure** ▸ paste each measure from `DAX_Measures.md`.
Format: Revenue / AOV → Currency ₹ (Measure tools ▸ Format ▸ Currency ▸ ₹ English (India)), rates → Percentage 1 decimal, rating → 2 decimals.
Then add the customer calculated columns (`Segment`, etc.) to the `customers` table.

**Check:** drop a Card with `[Total Orders]` — it must show **99,410**; `[Revenue]` must show **₹5,15,62,998**. (Full list at the end of `DAX_Measures.md`.)

## Step 5 — Theme and page setup
1. View ▸ Themes ▸ **Browse for themes** ▸ choose `food_delivery_theme.json`.
2. Create 3 pages (bottom tabs): `Executive Overview`, `Restaurant & Branch`, `Customer Behavior`.
3. Each page: add a Text box at the top with the title, and a rectangle as a title bar (Insert ▸ Shapes).

## Step 6 — Page 1: Executive Overview
Follow `layout_reference/PBI_Page1_Executive_Overview_layout.png`.
1. **Slicers** (Slicer visual): `Date[Year]` (Dropdown style), `restaurants[city]`, `orders[payment_method]`, `Date[Date]` (Between).
2. **6 Cards**: Total Orders, Revenue, AOV, Completion Rate %, Avg Delivery Time, Revenue YoY %.
3. **Line chart**: X = `Date[Month-Year]`, Y = `[Revenue]`. Turn on markers. Add a trend line (Analytics pane).
4. **Clustered bar**: Y = `restaurants[city]`, X = `[Revenue]`; add `[Revenue Share %]` to Tooltips. Data labels on.
5. **Column**: X = `Date[Day Name]`, Y = `[Avg Orders per Day]`.
6. **Column**: X = `orders[payment_method]`, Y = `[Cancellation Rate %]`.
7. **Bar**: Y = `orders[cancellation_reason]`, X = `[Cancelled Orders]` (filter pane: cancellation_reason is not blank).

## Step 7 — Page 2: Restaurant & Branch Performance
Follow `PBI_Page2_Restaurant_Branch_layout.png`.
1. Slicers: city, cuisine, price_category, Year.
2. Cards: Branch Count, Revenue per Branch, Avg Rating, Avg Delivery Time, Cancellation Rate %.
3. **Bar chart with drill-down**: Y = the hierarchy (city ▸ restaurant_name ▸ branch_name), X = `[Revenue]`. Turn on the drill-down arrows (top of visual). Filter pane ▸ branch_name ▸ **Top N = 10 by Revenue**.
4. **Scatter**: Values/Details = `branch_name`, X = `[Avg Delivery Time]`, Y = `[Avg Rating]`, Size = `[Total Orders]`. Analytics ▸ Trend line ON. (Shows r ≈ −0.70.)
5. **Column**: X = `delivery_time_band`, Y = `[Avg Rating]` (shows 4.37 → 2.94).
6. **Matrix** (league table): Rows = branch_name; Values = city (First), Revenue, AOV, Avg Rating, Cancellation Rate %, Branch Revenue Rank. Conditional formatting: Revenue ▸ Data bars; Avg Rating ▸ Background color scale (red low → green high).
7. **Bar**: cuisine vs Revenue.

## Step 8 — Page 3: Customer Behavior
Follow `PBI_Page3_Customer_Behavior_layout.png`.
1. Slicers: `customers[city]`, `membership_type`, `age_group`, Year.
2. Cards: Ordering Customers, Repeat Rate %, Orders per Customer, Spend per Customer, Gold Share %.
3. **Clustered column**: X = `customers[Segment]` (filter out "No Order"), Y = `[Customer Share %]` and `[Segment Revenue Share %]`.
4. **Matrix heatmap**: Rows = `Date[Day Name]`, Columns = `orders[order_hour]`, Values = `[Total Orders]` ▸ Conditional formatting ▸ Background color (white → dark blue). Turn off totals. This is the "popular ordering periods" visual.
5. **Column**: meal_slot vs Total Orders.
6. **Line**: Month-Year vs `[New Customers]` and `[Returning Customers]`.
7. **Bar**: age_group vs Spend per Customer, Legend = membership_type.

## Step 9 — Finishing touches (interviewers notice these)
- Edit interactions (Format ▸ Edit interactions) so the slicers filter every visual.
- Add tooltips: hover over a bar to see AOV / rating.
- Add a **page navigator** (Insert ▸ Buttons ▸ Navigator ▸ Page navigator) at the top of each page.
- Align visuals: select several ▸ Format ▸ Align ▸ Distribute.
- Turn off unnecessary gridlines; keep titles short and clear.

## Step 10 — Save & screenshots
1. File ▸ Save as ▸ `Food_Delivery_Dashboard.pbix` in this folder.
2. Clear all slicers, press `Windows + Shift + S` and capture each page → save as
   `PowerBI_Dashboard_1_Executive.png`, `PowerBI_Dashboard_2_Branch.png`, `PowerBI_Dashboard_3_Customer.png`.
   (Or File ▸ Export ▸ PDF for a 3-page PDF.)
3. Upload the `.pbix` and the 3 PNGs to GitHub in `05_PowerBI_Dashboard/`. Delete the `layout_reference` folder after that if you want — it was only a guide.
