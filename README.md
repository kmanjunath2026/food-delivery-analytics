# 🍔 Food Delivery & Restaurant Performance Analytics

**End-to-end data analytics project** — raw data ➜ cleaning (Python) ➜ analysis (SQL + Python) ➜ dashboards (Excel + Power BI) ➜ business insights.

One project, analysed from **three business perspectives**, each with its own dashboard:

| # | Dashboard | Business question |
|---|---|---|
| 1 | **Executive Overview** | How is the business performing and trending (orders, revenue, AOV, completion rate)? |
| 2 | **Restaurant & Branch Performance** | Which branches and cuisines perform best, which need attention, and why? |
| 3 | **Customer Behavior Analysis** | Who are our customers, when do they order, and which customers drive revenue? |

**Tools:** Python (Pandas, NumPy, Matplotlib) · MySQL 8 · Microsoft Excel · Power BI (Power Query, DAX, data modeling)

---

## 📌 Headline results

| KPI | Value |
|---|---|
| Total orders | **99,410** (Jan-2024 → Dec-2025, 5 cities, 101 branches) |
| Revenue (delivered orders) | **₹5.16 Cr** |
| Average order value | **₹552** |
| Order completion rate | **93.9%** |
| Revenue growth 2025 vs 2024 | **+20.6%** |
| Repeat customer rate | **76%** |
| Revenue from top 20% customers | **54.5%** |

---

## 🗂 Dataset

> **Note:** this is a **synthetic dataset** that I generated with Python (`01_Dataset/generate_raw_data.py`) because real food-delivery order data is private. It simulates realistic business patterns (lunch/dinner peaks, weekend and festive-season spikes, slower delivery → lower ratings) **and** realistic data-quality problems so that the cleaning step is meaningful.

| File | Rows | Description |
|---|---|---|
| `raw/orders_raw.csv` | 100,000 | Raw order export (with duplicates, mixed date formats, ₹ symbols, invalid values) |
| `raw/customers_raw.csv` | 25,150 | Raw customer master (duplicates, `Bangalore/BLR/bengaluru`, invalid ages…) |
| `raw/restaurants_raw.csv` | 103 | Raw branch master |
| `cleaned/orders.csv` | 99,410 | Clean fact table + engineered columns |
| `cleaned/customers.csv` | 25,000 | Clean customer dimension |
| `cleaned/restaurants.csv` | 101 | Clean branch dimension |

Column definitions: [`01_Dataset/data_dictionary.md`](01_Dataset/data_dictionary.md)

**Data model (star schema):** `orders` (fact) ➜ `customers`, `restaurants`, `Date` (dimensions)

---

## 🔄 Project workflow

1. **Data cleaning (Python)** — `04_Python_Analysis/Data_Cleaning.ipynb`
   removed 500 duplicate orders & 150 duplicate customers, unified 2 date formats, standardised city / payment / status text, stripped `₹` from amounts, removed 90 negative-amount rows, fixed 180 impossible delivery times and 70 invalid ratings, imputed missing values with group medians, engineered 12 new columns (meal slot, weekday, delivery-time band, age group…). **100,000 → 99,410 clean orders.**
2. **SQL analysis (MySQL)** — `03_SQL_Analysis/` — 34 business queries using JOINs, CTEs, CASE, subqueries and window functions (`RANK`, `DENSE_RANK`, `ROW_NUMBER`, `NTILE`, `LAG`, running totals).
3. **Exploratory analysis (Python)** — one notebook per dashboard, with charts and written insights.
4. **Excel dashboards** — `02_Excel_Analysis/` — 3 separate workbooks (`Dashboard_1_Executive_Overview.xlsx`, `Dashboard_2_Restaurant_Branch.xlsx`, `Dashboard_3_Customer_Behavior.xlsx`), each an interactive dashboard (Year / City drop-down filters) built on COUNTIFS, SUMIFS, AVERAGEIFS, VLOOKUP, INDEX-MATCH, LARGE/SMALL, named ranges, conditional formatting.
5. **Power BI dashboards** — `05_PowerBI_Dashboard/` — 3 separate reports (`Dashboard_1_Executive_Overview.pbix`, `Dashboard_2_Restaurant_Branch.pbix`, `Dashboard_3_Customer_Behavior.pbix`) with star-schema model, DAX measures (time intelligence, RANKX, segmentation), slicers and drill-down.
6. **Insights & recommendations** — `06_Documentation/Business_Insights.md`

---

## 📊 Dashboards

### 1. Executive Overview
![Executive Overview](02_Excel_Analysis/Excel_Dashboard_1_Executive_Overview.png)

### 2. Restaurant & Branch Performance
![Restaurant & Branch Performance](02_Excel_Analysis/Excel_Dashboard_2_Restaurant_Branch.png)

### 3. Customer Behavior
![Customer Behavior](02_Excel_Analysis/Excel_Dashboard_3_Customer_Behavior.png)

### Power BI
![Power BI - Executive](05_PowerBI_Dashboard/PowerBI_Dashboard_1_Executive.png)
![Power BI - Branch](05_PowerBI_Dashboard/PowerBI_Dashboard_2_Branch.png)
![Power BI - Customer](05_PowerBI_Dashboard/PowerBI_Dashboard_3_Customer.png)
See [`05_PowerBI_Dashboard/`](05_PowerBI_Dashboard/) for the 3 `.pbix` reports and the DAX measures.

---

## 💡 Key insights

**Executive**
- Revenue grew **20.6%** and orders **18.8%** in 2025; AOV stayed flat (~₹552), so growth came from more orders, not higher prices.
- **December is the peak month** (+27% vs average); February is the weakest. Weekends get **~37% more orders per day** than weekdays.
- Bengaluru + Hyderabad generate **53%** of revenue.
- **Cash-on-Delivery orders cancel the most (8.4%)** vs ~5.7% for prepaid.

**Restaurant & Branch**
- Biryani is the #1 cuisine (**15.8%** of revenue). Top 10 branches = **25.7%** of revenue.
- Delivery speed drives ratings: **4.37★ under 30 min vs 2.94★ above 60 min**; branch-level correlation **r = −0.70**.
- Hyderabad has the fewest branches (14) but the **highest revenue per branch** → expansion opportunity.

**Customer**
- **Top 20% of customers bring 54.5% of revenue**; Loyal + Champion customers (17% of customers) bring **48%**.
- Dinner (39%) and lunch (32%) dominate; **8 PM is the peak hour**.
- **Gold members order 1.8× more** than regular members.
- 24% of customers ordered only once → biggest retention opportunity.

## ✅ Recommendations
1. Run a **"2nd order" coupon** for one-time customers (24% of the base, only 5% of revenue).
2. Push **prepaid payments** (small UPI cashback) to cut COD cancellations.
3. Set a **45-minute delivery SLA** and review kitchens of the 8 watch-list branches (low rating + slow + high cancellations).
4. **Onboard more restaurants in Hyderabad** (highest revenue per branch).
5. Plan extra delivery partners and campaigns for **Oct–Dec, weekends and 7–10 PM**.
6. Grow **Gold membership** — members order 1.8× more often.

---

## 📁 Repository structure
```
food-delivery-analytics/
├── 01_Dataset/
│   ├── raw/                      orders_raw.csv, customers_raw.csv, restaurants_raw.csv
│   ├── cleaned/                  orders.csv, customers.csv, restaurants.csv
│   ├── generate_raw_data.py      synthetic data generator
│   └── data_dictionary.md
├── 02_Excel_Analysis/
│   ├── Dashboard_1_Executive_Overview.xlsx
│   ├── Dashboard_2_Restaurant_Branch.xlsx
│   ├── Dashboard_3_Customer_Behavior.xlsx
│   └── Excel_Dashboard_1/2/3_*.png
├── 03_SQL_Analysis/
│   ├── 00_create_tables_and_load_data.sql
│   ├── 01_executive_overview.sql
│   ├── 02_restaurant_branch_performance.sql
│   └── 03_customer_behavior.sql
├── 04_Python_Analysis/
│   ├── Data_Cleaning.ipynb
│   ├── 01_Executive_Overview_EDA.ipynb
│   ├── 02_Restaurant_Branch_EDA.ipynb
│   ├── 03_Customer_Behavior_EDA.ipynb
│   └── charts/
├── 05_PowerBI_Dashboard/
│   ├── Dashboard_1_Executive_Overview.pbix
│   ├── Dashboard_2_Restaurant_Branch.pbix
│   ├── Dashboard_3_Customer_Behavior.pbix
│   ├── PowerBI_Dashboard_1/2/3_*.png
│   ├── DAX_Measures.md
│   ├── PowerBI_Build_Guide.md
│   └── food_delivery_theme.json
├── 06_Documentation/
│   ├── Business_Insights.md
│   ├── README_Dashboard_1_Executive_Overview.md
│   ├── README_Dashboard_2_Restaurant_Branch.md
│   └── README_Dashboard_3_Customer_Behavior.md
└── README.md
```

## ▶️ How to reproduce
1. `pip install pandas numpy matplotlib jupyter`
2. Run `04_Python_Analysis/Data_Cleaning.ipynb` (raw ➜ cleaned), then the 3 EDA notebooks. *(Google Colab: upload the CSVs and change `DATA_DIR` to `/content`.)*
3. MySQL Workbench: run `00_create_tables_and_load_data.sql` (edit file paths), then scripts 01–03.
4. Open any of the 3 Excel dashboard workbooks and use the yellow filter cells.
5. Open any of the 3 `.pbix` files in Power BI Desktop (the data loads from `01_Dataset/cleaned/` — update the path in Power Query if you move the folder).

---

## 👤 Author
**K Manjunath** — Aspiring Data Analyst | SQL · Python · Excel · Power BI
📧 kmanjunath2026@gmail.com · [LinkedIn](https://www.linkedin.com/in/YOUR-LINKEDIN-ID) · [GitHub](https://github.com/kmanjunath2026)
