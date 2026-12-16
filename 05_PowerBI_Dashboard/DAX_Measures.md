# DAX Measures — Food Delivery & Restaurant Performance Analytics

Copy each block into Power BI: **Home ▸ New measure** (or **New column** where it says *calculated column*).
Create an empty table called `_Measures` first (Home ▸ Enter data ▸ name it `_Measures` ▸ Load) and keep all measures there — it keeps the model tidy.

Tables in the model: `orders` (fact), `customers`, `restaurants`, `Date` (dimension).

---

## 1. Date table (Modeling ▸ New table)

```dax
Date =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2024, 1, 1 ), DATE ( 2025, 12, 31 ) ),
    "Year", YEAR ( [Date] ),
    "Month No", MONTH ( [Date] ),
    "Month", FORMAT ( [Date], "MMM" ),
    "Month-Year", FORMAT ( [Date], "MMM-YY" ),
    "YearMonth", YEAR ( [Date] ) * 100 + MONTH ( [Date] ),
    "Day Name", FORMAT ( [Date], "dddd" ),
    "Day No", WEEKDAY ( [Date], 2 ),
    "Is Weekend", IF ( WEEKDAY ( [Date], 2 ) >= 6, "Weekend", "Weekday" )
)
```
Then: select the table ▸ **Table tools ▸ Mark as date table** ▸ column `Date`.
Sort columns: `Month` sort by `Month No`, `Month-Year` sort by `YearMonth`, `Day Name` sort by `Day No`.

---

## 2. Core KPI measures (Dashboard 1)

```dax
Total Orders = COUNTROWS ( orders )

Delivered Orders = CALCULATE ( [Total Orders], orders[order_status] = "Delivered" )

Cancelled Orders = CALCULATE ( [Total Orders], orders[order_status] = "Cancelled" )

Revenue = CALCULATE ( SUM ( orders[total_amount] ), orders[order_status] = "Delivered" )

AOV = DIVIDE ( [Revenue], [Delivered Orders] )

Completion Rate % = DIVIDE ( [Delivered Orders], [Total Orders] )

Cancellation Rate % = DIVIDE ( [Cancelled Orders], [Total Orders] )

Avg Delivery Time = AVERAGE ( orders[delivery_time_min] )

Avg Rating = AVERAGE ( orders[customer_rating] )

Active Customers = DISTINCTCOUNT ( orders[customer_id] )

Discount Given = CALCULATE ( SUM ( orders[discount_amount] ), orders[order_status] = "Delivered" )
```

### Time intelligence (needs the Date table + relationship)

```dax
Revenue LY = CALCULATE ( [Revenue], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )

Revenue YoY % = DIVIDE ( [Revenue] - [Revenue LY], [Revenue LY] )

Orders LY = CALCULATE ( [Total Orders], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )

Orders YoY % = DIVIDE ( [Total Orders] - [Orders LY], [Orders LY] )

Revenue PM = CALCULATE ( [Revenue], DATEADD ( 'Date'[Date], -1, MONTH ) )

Revenue MoM % = DIVIDE ( [Revenue] - [Revenue PM], [Revenue PM] )

Revenue Running Total =
CALCULATE ( [Revenue], DATESYTD ( 'Date'[Date] ) )

Avg Orders per Day = DIVIDE ( [Total Orders], DISTINCTCOUNT ( orders[order_date] ) )
```

### Share measures

```dax
Revenue Share % =
DIVIDE ( [Revenue], CALCULATE ( [Revenue], REMOVEFILTERS ( restaurants[city] ) ) )

Order Share % =
DIVIDE ( [Total Orders], CALCULATE ( [Total Orders], REMOVEFILTERS ( orders[payment_method] ) ) )
```

### Dynamic card titles (optional, looks professional)

```dax
Revenue Label = "₹" & FORMAT ( [Revenue] / 10000000, "0.00" ) & " Cr"

Selected City = IF ( ISFILTERED ( restaurants[city] ), SELECTEDVALUE ( restaurants[city], "Multiple cities" ), "All cities" )
```

---

## 3. Branch measures (Dashboard 2)

```dax
Branch Count = DISTINCTCOUNT ( restaurants[branch_id] )

Revenue per Branch = DIVIDE ( [Revenue], [Branch Count] )

Branch Revenue Rank =
IF (
    HASONEVALUE ( restaurants[branch_name] ),
    RANKX ( ALLSELECTED ( restaurants[branch_name] ), [Revenue], , DESC, DENSE )
)

Rating vs City Avg =
VAR CityAvg = CALCULATE ( [Avg Rating], REMOVEFILTERS ( restaurants[branch_name], restaurants[branch_id], restaurants[restaurant_name] ) )
RETURN [Avg Rating] - CityAvg

Revenue 2024 = CALCULATE ( [Revenue], 'Date'[Year] = 2024 )
Revenue 2025 = CALCULATE ( [Revenue], 'Date'[Year] = 2025 )
Branch Growth % = DIVIDE ( [Revenue 2025] - [Revenue 2024], [Revenue 2024] )
```

---

## 4. Customer measures & columns (Dashboard 3)

### Calculated columns on `customers` (Table view ▸ select customers ▸ New column)

```dax
Delivered Orders (col) =
CALCULATE ( COUNTROWS ( orders ), orders[order_status] = "Delivered" )

Total Spend (col) =
CALCULATE ( SUM ( orders[total_amount] ), orders[order_status] = "Delivered" )

Segment =
SWITCH (
    TRUE (),
    customers[Delivered Orders (col)] = 0, "No Order",
    customers[Delivered Orders (col)] = 1, "One-time",
    customers[Delivered Orders (col)] <= 3, "Occasional",
    customers[Delivered Orders (col)] <= 7, "Regular",
    customers[Delivered Orders (col)] <= 14, "Loyal",
    "Champion"
)

Segment Order =
SWITCH ( customers[Segment], "No Order", 0, "One-time", 1, "Occasional", 2, "Regular", 3, "Loyal", 4, "Champion", 5 )
```
Sort `Segment` by `Segment Order`.

### Measures

```dax
Ordering Customers =
CALCULATE ( DISTINCTCOUNT ( orders[customer_id] ), orders[order_status] = "Delivered" )

Repeat Customers =
COUNTROWS (
    FILTER ( VALUES ( orders[customer_id] ), CALCULATE ( [Delivered Orders] ) >= 2 )
)

Repeat Rate % = DIVIDE ( [Repeat Customers], [Ordering Customers] )

Orders per Customer = DIVIDE ( [Delivered Orders], [Ordering Customers] )

Spend per Customer = DIVIDE ( [Revenue], [Ordering Customers] )

Customer Share % =
DIVIDE ( [Ordering Customers], CALCULATE ( [Ordering Customers], REMOVEFILTERS ( customers[Segment] ) ) )

Segment Revenue Share % =
DIVIDE ( [Revenue], CALCULATE ( [Revenue], REMOVEFILTERS ( customers[Segment] ) ) )

Gold Share % =
DIVIDE ( CALCULATE ( [Ordering Customers], customers[membership_type] = "Gold" ), [Ordering Customers] )

New Customers =
VAR CurrentStart = MIN ( 'Date'[Date] )
VAR CurrentEnd   = MAX ( 'Date'[Date] )
RETURN
COUNTROWS (
    FILTER (
        VALUES ( orders[customer_id] ),
        VAR FirstOrder =
            CALCULATE ( MIN ( orders[order_date] ), REMOVEFILTERS ( 'Date' ), orders[order_status] = "Delivered" )
        RETURN FirstOrder >= CurrentStart && FirstOrder <= CurrentEnd
    )
)

Returning Customers = [Ordering Customers] - [New Customers]
```

---

## 5. Expected numbers (use these to check your measures)

With **no filters** selected you must see:

| Measure | Expected value |
|---|---|
| Total Orders | 99,410 |
| Delivered Orders | 93,383 |
| Revenue | ₹5,15,62,998 (≈ ₹5.16 Cr) |
| AOV | ₹552.17 |
| Completion Rate % | 93.94% |
| Cancellation Rate % | 6.06% |
| Avg Delivery Time | 36.9 min |
| Avg Rating | 4.13 |
| Active Customers | 20,524 |
| Ordering Customers | 20,219 |
| Repeat Rate % | 75.99% |
| Revenue YoY % (Year = 2025) | 20.63% |
| Branch Count | 101 |

If a number does not match, check: (1) relationships, (2) `order_status` filter inside the measure, (3) data types (`total_amount` = Decimal, `order_date` = Date).
