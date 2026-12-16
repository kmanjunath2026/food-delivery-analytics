# Dashboard 2 — Restaurant & Branch Performance

**Audience:** restaurant partnerships / operations team
**Business question:** *Which restaurants and branches perform best, which need attention, and why?*

![Excel – Restaurant & Branch Performance](../02_Excel_Analysis/Excel_Dashboard_2_Restaurant_Branch.png)

## KPIs on the dashboard
| KPI | Value (all data) |
|---|---|
| Branches | 101 (20 brands, 5 cities) |
| Revenue per branch | ₹5.1 L |
| Avg rating | 4.13 ★ |
| Avg delivery time | 36.9 min |
| Cancellation rate | 6.1% |
| Top branch | Coastal Curry House – Adyar (₹20.3 L) |
| Top cuisine | Biryani (15.8% of revenue) |

## Visuals
1. **Top 10 branches by revenue** (bar; Power BI version drills down City ▸ Restaurant ▸ Branch)
2. **Average rating by delivery-time band** (column) — 4.37★ → 2.94★
3. **Top cuisines by revenue** (bar)
4. **AOV by price category** (column)
5. **Watch-list table** — 8 lowest-rated branches with delivery time and cancellation rate
6. *(Power BI)* scatter plot: avg delivery time vs avg rating per branch (r = −0.70) and a branch league matrix

Filters: **Year**, **City** (Power BI also: cuisine, price category).

## How it was built
| Layer | Where | Key techniques |
|---|---|---|
| SQL | `03_SQL_Analysis/02_restaurant_branch_performance.sql` | JOINs, `RANK()`, `DENSE_RANK() OVER (PARTITION BY city)`, `ROW_NUMBER()` top-3 per city, HAVING watch-list, CTE comparison with city average |
| Python | `04_Python_Analysis/02_Restaurant_Branch_EDA.ipynb` | branch league table, groupby rank, correlation (`corr`), scatter + trend line |
| Excel | sheets `Branch_Summary` + `Dashboard_Branch` | VLOOKUP, COUNTIFS/SUMIFS/AVERAGEIFS, RANK, LARGE/SMALL + INDEX/MATCH, conditional formatting |
| Power BI | page 2 | hierarchy drill-down, Top N filter, `RANKX`, conditional formatting (data bars, colour scale) |

## Insights
- Top 10 branches earn **25.7%** of revenue.
- Premium branches (Coastal Curry House, Green Bowl) top the revenue ranking through high AOV (₹993).
- **Hyderabad**: highest revenue per branch (₹8.3 L) with only 14 branches.
- Slow delivery hurts: rating falls from **4.37★ (<30 min) to 2.94★ (60+ min)**.
- Watch-list branches combine low ratings (≈3.4–3.7★), slow deliveries (mostly 42–49 min) and high cancellations (mostly 8–10%).

## Recommendations
- 45-minute delivery SLA; kitchen/prep-time review for watch-list branches.
- Onboard more partners in Hyderabad.
- Promote Biryani and Premium brands in campaigns (highest revenue drivers).
