# Dashboard 3 — Customer Behavior Analysis

**Audience:** marketing / CRM team
**Business question:** *Who are our customers, when do they order, and which customers drive revenue?*

![Excel – Customer Behavior](../02_Excel_Analysis/Excel_Dashboard_3_Customer_Behavior.png)

## KPIs on the dashboard
| KPI | Value (all data) |
|---|---|
| Ordering customers | 20,219 |
| Repeat rate (2+ orders) | 76.0% |
| Orders per customer | 4.62 |
| Spend per customer | ₹2,550 |
| Gold members | 20.5% of ordering customers |
| Loyal + Champion share of revenue | 47.9% |
| Peak hour / busiest slot | 8 PM / Dinner |

## Customer segmentation (frequency based)
| Segment | Delivered orders | % customers | % revenue |
|---|---|---|---|
| One-time | 1 | 24.0% | 5.2% |
| Occasional | 2–3 | 32.7% | 17.2% |
| Regular | 4–7 | 26.6% | 29.7% |
| Loyal | 8–14 | 11.6% | 25.6% |
| Champion | 15+ | 5.0% | 22.3% |

## Visuals
1. **Segments: % of customers vs % of revenue** (clustered column)
2. **Orders by meal slot** (column)
3. **Hour × day heatmap** — popular ordering periods
4. **Customers by age group** (column)
5. **Orders per customer: Gold vs Regular** (bar)
6. *(Power BI)* new vs returning customers per month (line)

Filter: **City** (Power BI also: membership, age group, year).

## How it was built
| Layer | Where | Key techniques |
|---|---|---|
| SQL | `03_SQL_Analysis/03_customer_behavior.sql` | customer-level CTE, CASE segmentation, `NTILE(5)` Pareto, `ROW_NUMBER()` top cuisines per age group, LEFT JOIN … IS NULL for inactive users, new vs returning |
| Python | `04_Python_Analysis/03_Customer_Behavior_EDA.ipynb` | customer summary table, `pd.cut` segments, pivot_table heatmap, crosstab, Pareto |
| Excel | sheets `Customer_Summary` + `Dashboard_Customer` | pivot of delivered orders per customer, nested IF segments, COUNTIFS heatmap + colour scale |
| Power BI | page 3 | calculated columns (`SWITCH(TRUE())` segment), `REMOVEFILTERS` share measures, matrix heatmap |

## Insights
- **Top 20% customers = 54.5% of revenue** (Pareto).
- One-time customers are 24% of the base but only **5.2%** of revenue.
- **Dinner 39%** and **lunch 32%** of orders; peak at **8 PM**, busiest on Sunday evenings.
- **Gold members order 1.8×** more than Regular members.
- 25–34 year-olds are **45%** of customers.
- **19%** of registered users never received an order.

## Recommendations
- "2nd-order" coupon for one-time customers; win-back for inactive sign-ups.
- Loyalty perks for Loyal/Champion customers (protect 48% of revenue).
- Upsell Gold membership to Regular customers with 4+ orders.
- Time push notifications for 12–1 PM and 7–9 PM.
