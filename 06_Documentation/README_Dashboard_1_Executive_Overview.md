# Dashboard 1 — Executive Overview

**Audience:** management / leadership
**Business question:** *How is the business performing overall, and how is it trending?*

![Excel – Executive Overview](../02_Excel_Analysis/Excel_Dashboard_1_Executive_Overview.png)

## KPIs on the dashboard
| KPI | Value (all data) | Formula |
|---|---|---|
| Total Orders | 99,410 | count of orders |
| Revenue | ₹5.16 Cr | sum of total_amount, delivered orders |
| Average Order Value | ₹552 | revenue ÷ delivered orders |
| Completion Rate | 93.9% | delivered ÷ total |
| Cancellation Rate | 6.1% | cancelled ÷ total |
| Avg Delivery Time | 36.9 min | delivered orders |
| Avg Rating | 4.13 ★ | rated orders |
| Revenue growth (2025 vs 2024) | +20.6% | (2025 − 2024) ÷ 2024 |

## Visuals
1. **Monthly revenue, 2024 vs 2025** (line) — growth + seasonality in one view
2. **Revenue by city** (bar) — market concentration
3. **Orders by day of week** (column) — weekend effect
4. **Cancellation rate by payment method** (column) — COD problem
5. **Cancellation reasons** (bar)

Filters: **Year**, **City** (Power BI also: payment method, date range).

## How it was built
| Layer | Where | Key techniques |
|---|---|---|
| SQL | `03_SQL_Analysis/01_executive_overview.sql` | CASE WHEN aggregation, CTE, `LAG()` for YoY & MoM, `SUM() OVER()` for share & running total |
| Python | `04_Python_Analysis/01_Executive_Overview_EDA.ipynb` | groupby, pct_change, seasonality index, matplotlib |
| Excel | sheet `Dashboard_Executive` | COUNTIFS / SUMIFS / AVERAGEIFS with named ranges, drop-down filters (data validation) |
| Power BI | page 1 | DAX `CALCULATE`, `DIVIDE`, `SAMEPERIODLASTYEAR`, `DATEADD` |

## Insights
- Orders **+18.8%**, revenue **+20.6%** in 2025; AOV flat → growth is volume-driven.
- **December** is the best month (+27% vs average), **February** the weakest.
- Weekends: **+37%** orders per day vs weekdays.
- Bengaluru + Hyderabad = **53%** of revenue.
- **COD orders cancel 8.4%** vs ~5.7% for prepaid.

## Recommendations
- Prepaid nudge (UPI cashback) for COD users.
- Extra riders & marketing budget for Q4 and weekends.
