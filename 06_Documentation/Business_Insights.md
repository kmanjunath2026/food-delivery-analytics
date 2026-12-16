# Business Insights & Recommendations

Period analysed: **Jan 2024 – Dec 2025** · 99,410 orders · 5 cities · 101 branches · 20,524 active customers
(Synthetic dataset — see main README.)

---

## 1. Executive Overview

| KPI | 2024 | 2025 | Change |
|---|---|---|---|
| Total orders | 45,440 | 53,970 | **+18.8%** |
| Revenue | ₹2.34 Cr | ₹2.82 Cr | **+20.6%** |
| AOV | ₹548 | ₹556 | +1.4% |
| Completion rate | 93.9% | 94.0% | flat |
| Active customers | 16,081 | 17,281 | +7.5% |

**Findings**
1. Growth is **volume-driven** — AOV is almost flat, so more orders (not price increases) drove revenue.
2. **Seasonality:** Dec is 27% above the average month; Oct–Dec is the peak quarter. Feb is 25% below average.
3. **Weekends:** 169 orders/day vs 123 on weekdays (**+37%**). Sunday is the busiest day.
4. **Cities:** Bengaluru 30.5% and Hyderabad 22.6% of revenue → 53% from two cities.
5. **Cancellations (6.1%)**: top reason "Customer changed mind" (31%), then "Restaurant unavailable" (19%) and "Item out of stock" (18%). COD cancellation rate **8.4%** vs 5.6–5.8% for Card/UPI.
6. **Discounts:** 35% of delivered orders used a coupon; ₹24 lakh discount = 4.8% of food value. Coupon orders have lower AOV (₹503 vs ₹579).

## 2. Restaurant & Branch Performance

1. **Top branches:** Coastal Curry House – Adyar (₹20.3 L), Pizza Hub – Banjara Hills (₹18.1 L), Chettinad Kitchen – Adyar (₹17.0 L). Top 10 branches = **25.7%** of revenue.
2. **Cuisine:** Biryani leads with **15.8%** of revenue — almost 2× the next cuisine (Desserts 8.4%).
3. **Brands:** Spice Route Biryani is the #1 brand (₹55.8 L, 7 branches).
4. **Price tiers:** Premium AOV ₹993 vs Mid-Range ₹592 vs Budget ₹373. Budget = 40% of orders but 27% of revenue.
5. **City efficiency:** Hyderabad earns **₹8.3 L per branch** (14 branches) vs Bengaluru ₹4.5 L (35 branches).
6. **Delivery time ↔ rating:** Under 30 min **4.37★**, 30–45 min 4.20★, 45–60 min 3.63★, 60+ min **2.94★**. Branch-level correlation r = **−0.70**; delivery time vs cancellation rate r = +0.35.
7. **Watch-list** (low rating + slow + high cancellation): Punjabi Dhaba Express – Viman Nagar (3.40★, 45 min, 8.1%), Tandoori Nights – Thane (3.50★, 49 min, 9.2%), Rolls Corner – Baner, Punjabi Dhaba Express – Marathahalli.

## 3. Customer Behavior

| Segment | Delivered orders | % customers | % revenue |
|---|---|---|---|
| One-time | 1 | 24.0% | 5.2% |
| Occasional | 2–3 | 32.7% | 17.2% |
| Regular | 4–7 | 26.6% | 29.7% |
| Loyal | 8–14 | 11.6% | 25.6% |
| Champion | 15+ | 5.0% | 22.3% |

1. **Pareto:** top 20% of customers = **54.5%** of revenue. Loyal + Champion (16.7% of customers) = **47.9%** of revenue.
2. **Repeat rate 76%** (2+ orders). Average customer: 4.6 orders and ₹2,550 spend in 2 years.
3. **When:** Dinner 39% of orders, Lunch 32%, Evening snacks 13%, Breakfast 10%, Late night 5%. **Peak hour 8 PM**; busiest cell = Sunday 8 PM.
4. **Breakfast** is dominated by South Indian food (36% of breakfast orders) and has the lowest AOV (₹475).
5. **Gold members:** 7.2 orders and ₹3,908 spend per customer vs 4.0 orders and ₹2,201 for Regular (**1.8×**).
6. **Age:** 25–34 = 45% of customers; 18–24 order most often (5.1 orders each).
7. **Inactive sign-ups:** 4,781 registered users (19%) never received an order.

---

## Recommendations

| # | Action | Why (data) | Expected impact |
|---|---|---|---|
| 1 | "2nd-order" coupon within 7 days of first order | 24% of customers are one-time, only 5% of revenue | Lift repeat rate & customer lifetime value |
| 2 | UPI cashback / prepaid nudge for COD users | COD cancels 8.4% vs ~5.7% | Fewer cancellations, less wasted food |
| 3 | 45-minute delivery SLA + kitchen review for watch-list branches | Rating drops to 3.6★ after 45 min and 2.9★ after 60 min | Higher ratings, fewer cancellations |
| 4 | Onboard more restaurants in Hyderabad | Highest revenue per branch with fewest branches | Capture unmet demand |
| 5 | Staff more riders for Oct–Dec, weekends, 7–10 PM | Peak periods (+27% Dec, +37% weekends, 8 PM peak) | Shorter delivery times in peaks |
| 6 | Promote Gold membership to Regular customers with 4+ orders | Gold members order 1.8× more | Higher order frequency |
| 7 | Breakfast combos with South Indian brands | Breakfast = only 10% of orders, low AOV | New revenue slot |
| 8 | Win-back campaign for 4,781 inactive sign-ups | 19% never ordered | Convert existing sign-ups cheaply |
