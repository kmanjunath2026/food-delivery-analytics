"""
generate_raw_data.py
--------------------
Creates the SYNTHETIC raw dataset used in this project.

Why synthetic?  Real food-delivery order data is private.  This script
simulates two years (Jan-2024 to Dec-2025) of orders for a food-delivery
platform in 5 Indian cities, with realistic patterns (lunch/dinner peaks,
weekend & festive-season spikes, longer deliveries -> lower ratings and more
cancellations) and realistic "dirty data" problems (duplicates, missing
values, mixed date formats, inconsistent text, outliers) so that the data
cleaning step is meaningful.

Output (01_Dataset/raw/):
    restaurants_raw.csv   ~120 restaurant branches
    customers_raw.csv     ~25,000 customers
    orders_raw.csv        100,000 order rows (including duplicates)

Run:  python generate_raw_data.py
"""
import os
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "raw")
os.makedirs(OUT, exist_ok=True)

# ----------------------------------------------------------------------------
# 1. RESTAURANTS (branches)
# ----------------------------------------------------------------------------
cities = {
    "Bengaluru": (["Koramangala", "Indiranagar", "HSR Layout", "Whitefield", "Jayanagar", "Marathahalli"], 0.30),
    "Hyderabad": (["Madhapur", "Gachibowli", "Banjara Hills", "Kukatpally", "Ameerpet"], 0.24),
    "Chennai":   (["T Nagar", "Velachery", "Anna Nagar", "Adyar", "OMR"], 0.18),
    "Pune":      (["Kothrud", "Viman Nagar", "Hinjewadi", "Baner"], 0.14),
    "Mumbai":    (["Andheri", "Bandra", "Powai", "Thane"], 0.14),
}

# brand, cuisine, food_type, price_category, avg_cost_for_two, base_prep_min, quality(-1..1), cities
brands = [
    ("Spice Route Biryani",   "Biryani",      "Non-Veg", "Mid-Range", 500, 18,  0.6, ["Bengaluru", "Hyderabad", "Chennai", "Pune", "Mumbai"]),
    ("Royal Biryani House",   "Biryani",      "Non-Veg", "Mid-Range", 450, 20,  0.1, ["Hyderabad", "Bengaluru", "Chennai"]),
    ("Dosa Junction",         "South Indian", "Veg",     "Budget",    250, 10,  0.5, ["Bengaluru", "Chennai", "Hyderabad", "Pune"]),
    ("Udupi Grand",           "South Indian", "Veg",     "Budget",    220, 9,   0.3, ["Bengaluru", "Chennai", "Mumbai"]),
    ("Andhra Ruchulu",        "Andhra",       "Both",    "Mid-Range", 400, 16,  0.4, ["Hyderabad", "Bengaluru", "Chennai"]),
    ("Chettinad Kitchen",     "Chettinad",    "Non-Veg", "Mid-Range", 480, 17,  0.2, ["Chennai", "Bengaluru"]),
    ("Tandoori Nights",       "North Indian", "Both",    "Mid-Range", 550, 19,  0.0, ["Bengaluru", "Pune", "Mumbai", "Hyderabad"]),
    ("Punjabi Dhaba Express", "North Indian", "Both",    "Budget",    350, 15, -0.3, ["Pune", "Mumbai", "Bengaluru"]),
    ("Mughlai Darbar",        "Mughlai",      "Non-Veg", "Premium",   800, 22,  0.3, ["Hyderabad", "Mumbai", "Bengaluru"]),
    ("Wok Express",           "Chinese",      "Both",    "Budget",    350, 12, -0.2, ["Bengaluru", "Hyderabad", "Chennai", "Pune", "Mumbai"]),
    ("Dragon Bowl",           "Chinese",      "Both",    "Mid-Range", 500, 14,  0.2, ["Mumbai", "Pune", "Bengaluru"]),
    ("Pizza Hub",             "Pizza",        "Both",    "Mid-Range", 600, 16,  0.1, ["Bengaluru", "Hyderabad", "Chennai", "Pune", "Mumbai"]),
    ("Burger Barn",           "Burgers",      "Both",    "Budget",    400, 11, -0.1, ["Bengaluru", "Hyderabad", "Pune", "Mumbai"]),
    ("Green Bowl",            "Healthy",      "Veg",     "Premium",   700, 12,  0.5, ["Bengaluru", "Mumbai", "Pune"]),
    ("Coastal Curry House",   "Seafood",      "Non-Veg", "Premium",   900, 21,  0.4, ["Mumbai", "Chennai", "Bengaluru"]),
    ("Kerala Kitchen",        "Kerala",       "Both",    "Mid-Range", 450, 16,  0.2, ["Bengaluru", "Chennai"]),
    ("Momo Mania",            "Momos",        "Both",    "Budget",    250, 10, -0.4, ["Bengaluru", "Pune", "Hyderabad"]),
    ("Rolls Corner",          "Rolls & Wraps", "Both",   "Budget",    280, 9,  -0.2, ["Mumbai", "Pune", "Bengaluru", "Chennai"]),
    ("Sweet Treats",          "Desserts",     "Veg",     "Mid-Range", 400, 7,   0.6, ["Bengaluru", "Hyderabad", "Chennai", "Mumbai"]),
    ("Chai & Snacks Co.",     "Snacks",       "Veg",     "Budget",    200, 7,   0.1, ["Bengaluru", "Hyderabad", "Pune"]),
]

rows = []
bid = 1
for brand, cuisine, ftype, price, cost2, prep, quality, bcities in brands:
    for c in bcities:
        areas, _ = cities[c]
        n_br = rng.choice([1, 2, 3], p=[0.45, 0.4, 0.15]) if c in ("Bengaluru", "Hyderabad") else rng.choice([1, 2], p=[0.7, 0.3])
        for area in rng.choice(areas, size=min(n_br, len(areas)), replace=False):
            q = float(np.clip(quality + rng.normal(0, 0.35), -1, 1))
            rows.append({
                "branch_id": f"BR{bid:03d}",
                "restaurant_name": brand,
                "branch_area": area,
                "city": c,
                "cuisine": cuisine,
                "food_type": ftype,
                "price_category": price,
                "avg_cost_for_two": int(round(cost2 * rng.uniform(0.9, 1.1), -1)),
                "avg_prep_time_min": int(max(5, round(prep + rng.normal(0, 2)))),
                "opened_date": (pd.Timestamp("2019-01-01") + pd.Timedelta(days=int(rng.integers(0, 1700)))).strftime("%Y-%m-%d"),
                "_quality": q,
            })
            bid += 1
rest = pd.DataFrame(rows)
# popularity weight of a branch (hidden) - better quality & cheaper = more popular
rest["_pop"] = np.exp(0.8 * rest["_quality"] + rng.normal(0, 0.35, len(rest))) * np.where(rest["price_category"] == "Budget", 1.25, np.where(rest["price_category"] == "Premium", 0.7, 1.0))

# ----------------------------------------------------------------------------
# 2. CUSTOMERS
# ----------------------------------------------------------------------------
N_CUST = 25_000
city_names = list(cities.keys())
city_w = np.array([cities[c][1] for c in city_names])
cust = pd.DataFrame({
    "customer_id": [f"CUST{i:05d}" for i in range(1, N_CUST + 1)],
    "gender": rng.choice(["Male", "Female", "Other"], N_CUST, p=[0.57, 0.415, 0.015]),
    "age": np.clip(np.round(rng.gamma(9, 3.1, N_CUST) + 4).astype(int), 18, 62),
    "city": rng.choice(city_names, N_CUST, p=city_w / city_w.sum()),
    "membership_type": rng.choice(["Gold", "Regular"], N_CUST, p=[0.18, 0.82]),
    "acquisition_channel": rng.choice(["Organic", "Referral", "Social Media Ads", "Google Ads", "Offline Campaign"], N_CUST, p=[0.38, 0.2, 0.22, 0.14, 0.06]),
})
all_cuisines = sorted(rest["cuisine"].unique())
cust["_fav_cuisine"] = rng.choice(all_cuisines, N_CUST)
# order propensity: heavy-tailed, Gold members order more, younger people order more
prop = rng.lognormal(0, 0.95, N_CUST)
prop *= np.where(cust["membership_type"] == "Gold", 2.3, 1.0)
prop *= np.where(cust["age"] < 30, 1.25, np.where(cust["age"] > 45, 0.7, 1.0))
cust["_prop"] = np.minimum(prop, np.quantile(prop, 0.99))

# ----------------------------------------------------------------------------
# 3. ORDERS
# ----------------------------------------------------------------------------
N_UNIQUE = 99_500          # + 500 duplicates injected later = 100,000 raw rows
days = pd.date_range("2024-01-01", "2025-12-31", freq="D")
growth = np.linspace(1.0, 1.42, len(days))
month_f = {1: .95, 2: .90, 3: .96, 4: 1.0, 5: .97, 6: 1.02, 7: 1.09, 8: 1.10, 9: 1.0, 10: 1.12, 11: 1.16, 12: 1.20}
dow_f = {0: .88, 1: .87, 2: .90, 3: .94, 4: 1.08, 5: 1.27, 6: 1.32}
w = growth * days.month.map(month_f).values * days.dayofweek.map(dow_f).values
special = {"12-31": 1.9, "01-01": 1.4, "02-14": 1.3}
w *= np.array([special.get(d.strftime("%m-%d"), 1.0) for d in days])
day_idx = rng.choice(len(days), N_UNIQUE, p=w / w.sum())

hour_w = np.array([.6, .3, .15, .1, .05, .1, .3, .9, 1.8, 2.1, 1.5, 2.6, 5.6, 6.6, 4.4, 2.2, 2.0, 2.9, 4.1, 6.6, 8.1, 7.0, 4.4, 2.1])
hours = rng.choice(24, N_UNIQUE, p=hour_w / hour_w.sum())
dt = pd.to_datetime(days[day_idx]) + pd.to_timedelta(hours, unit="h") + pd.to_timedelta(rng.integers(0, 60, N_UNIQUE), unit="m") + pd.to_timedelta(rng.integers(0, 60, N_UNIQUE), unit="s")

o = pd.DataFrame({"order_datetime": dt})
o = o.sort_values("order_datetime").reset_index(drop=True)
o["order_id"] = [f"ORD{i:06d}" for i in range(1, N_UNIQUE + 1)]
hrs = o["order_datetime"].dt.hour.values
months = o["order_datetime"].dt.month.values
years = o["order_datetime"].dt.year.values
weekend = o["order_datetime"].dt.dayofweek.values >= 5

# customer choice (heavy users order more)
cp = cust["_prop"].values
o["customer_id"] = cust["customer_id"].values[rng.choice(N_CUST, N_UNIQUE, p=cp / cp.sum())]
o = o.merge(cust[["customer_id", "city", "_fav_cuisine", "membership_type"]], on="customer_id", how="left")

# branch choice: same city, favourite cuisine x3, breakfast hours prefer South Indian / Snacks
branch_ids = np.empty(N_UNIQUE, dtype=object)
breakfast = (hrs >= 7) & (hrs <= 10)
for (c, fav, bf), idx in o.groupby([o["city"], o["_fav_cuisine"], breakfast]).groups.items():
    r = rest[rest["city"] == c]
    wts = r["_pop"].values * np.where(r["cuisine"].values == fav, 3.0, 1.0)
    if bf:
        wts = wts * np.where(np.isin(r["cuisine"].values, ["South Indian", "Snacks"]), 6.0, 0.6)
    branch_ids[np.array(list(idx))] = rng.choice(r["branch_id"].values, len(idx), p=wts / wts.sum())
o["branch_id"] = branch_ids
o = o.merge(rest[["branch_id", "price_category", "avg_prep_time_min", "_quality"]], on="branch_id", how="left")

n = len(o)
o["items_count"] = np.clip(1 + rng.poisson(1.3, n), 1, 9)
per_item = o["price_category"].map({"Budget": 150, "Mid-Range": 245, "Premium": 410}).values
o["item_total"] = np.round(per_item * o["items_count"].values * rng.lognormal(0, 0.18, n)).astype(int)

coupon = rng.random(n) < np.where(o["membership_type"] == "Gold", 0.28, 0.38)
disc = np.minimum(o["item_total"].values * rng.choice([0.1, 0.15, 0.2, 0.3, 0.4], n), rng.choice([60, 75, 100, 120, 150], n))
o["coupon_used"] = np.where(coupon, "Yes", "No")
o["discount_amount"] = np.where(coupon, np.round(disc), 0).astype(int)

dist = np.clip(rng.lognormal(np.log(3.4), 0.5, n), 0.5, 15).round(1)
o["delivery_distance_km"] = dist
free_del = (o["membership_type"].values == "Gold") | (o["item_total"].values >= 499)
o["delivery_fee"] = np.where(free_del, 0, np.clip(np.round(15 + 5 * dist), 20, 69)).astype(int)
o["platform_fee"] = np.where(years == 2024, 5, 10)
o["gst_amount"] = np.round(0.05 * (o["item_total"] - o["discount_amount"]), 2)
o["total_amount"] = np.round(o["item_total"] - o["discount_amount"] + o["delivery_fee"] + o["platform_fee"] + o["gst_amount"], 2)

peak = ((hrs >= 12) & (hrs <= 14)) | ((hrs >= 19) & (hrs <= 22))
rain = np.isin(months, [7, 8]) & (rng.random(n) < 0.35)
dtime = (8 + o["avg_prep_time_min"].values + 3.1 * dist + np.where(peak, 5, 0) + np.where(weekend, 2, 0)
         + np.where(rain, rng.uniform(4, 14, n), 0) - 3 * o["_quality"].values + rng.normal(0, 5, n))
dtime = np.clip(np.round(dtime), 12, 110).astype(int)

pay_p_gold = [0.56, 0.26, 0.06, 0.12]
pay_p_reg = [0.55, 0.15, 0.18, 0.12]
pm = np.where(o["membership_type"].values == "Gold",
              rng.choice(["UPI", "Card", "Cash on Delivery", "Wallet"], n, p=pay_p_gold),
              rng.choice(["UPI", "Card", "Cash on Delivery", "Wallet"], n, p=pay_p_reg))
o["payment_method"] = pm

p_cancel = (0.058 + 0.05 * (dtime > 50) + 0.04 * (dtime > 65) + 0.02 * ((hrs >= 23) | (hrs <= 4))
            + 0.025 * (pm == "Cash on Delivery") - 0.02 * o["_quality"].values)
cancel = rng.random(n) < np.clip(p_cancel, 0.005, 0.5)
o["order_status"] = np.where(cancel, "Cancelled", "Delivered")
reasons = np.where(dtime > 55,
                   rng.choice(["Delivery delay", "Customer changed mind", "Restaurant unavailable", "Item out of stock", "Address issue"], n, p=[0.5, 0.2, 0.12, 0.12, 0.06]),
                   rng.choice(["Customer changed mind", "Restaurant unavailable", "Item out of stock", "Delivery delay", "Address issue"], n, p=[0.34, 0.22, 0.22, 0.12, 0.10]))
reasons = np.where((pm != "Cash on Delivery") & (rng.random(n) < 0.12), "Payment failed", reasons)
o["cancellation_reason"] = np.where(cancel, reasons, None)
o["delivery_time_min"] = np.where(cancel, np.nan, dtime)

rated = (~cancel) & (rng.random(n) < 0.66)
score = 4.3 + 0.45 * o["_quality"].values - 0.05 * np.maximum(0, dtime - 35) + rng.normal(0, 0.8, n)
o["customer_rating"] = np.where(rated, np.clip(np.round(score), 1, 5), np.nan)

orders = o[["order_id", "customer_id", "branch_id", "order_datetime", "items_count", "item_total", "coupon_used",
            "discount_amount", "delivery_fee", "platform_fee", "gst_amount", "total_amount", "payment_method",
            "order_status", "cancellation_reason", "delivery_distance_km", "delivery_time_min", "customer_rating"]].copy()

# signup date: before first order (customers without orders signed up anytime)
first = orders.groupby("customer_id")["order_datetime"].min()
cust["signup_date"] = cust["customer_id"].map(first)
lead = pd.to_timedelta(rng.integers(0, 120, N_CUST), unit="D")
cust["signup_date"] = (cust["signup_date"] - lead).dt.normalize()
early = rng.random(N_CUST) < 0.35          # some customers are older users of the app
cust.loc[early & cust["signup_date"].notna(), "signup_date"] = cust.loc[early & cust["signup_date"].notna(), "signup_date"].apply(
    lambda d: min(d, pd.Timestamp("2022-01-01") + pd.Timedelta(days=int(rng.integers(0, 730)))))
no_ord = cust["signup_date"].isna()
cust.loc[no_ord, "signup_date"] = pd.Timestamp("2023-06-01") + pd.to_timedelta(rng.integers(0, 900, no_ord.sum()), unit="D")

# ----------------------------------------------------------------------------
# 4. MAKE IT DIRTY (real-world problems)
# ----------------------------------------------------------------------------
def messy_text(s, rate, variants):
    s = s.astype(object).copy()
    m = rng.random(len(s)) < rate
    s[m] = [variants(v) for v in s[m]]
    return s

case_fns = [str.lower, str.upper, lambda x: " " + x + " ", lambda x: x + " "]
def rand_case(v):
    return case_fns[rng.integers(0, len(case_fns))](v)

# --- restaurants
r_raw = rest.drop(columns=["_quality", "_pop"]).copy()
r_raw["restaurant_name"] = messy_text(r_raw["restaurant_name"], 0.08, rand_case)
r_raw.loc[r_raw.sample(frac=0.15, random_state=1).index, "city"] = r_raw["city"].map({"Bengaluru": "Bangalore", "Mumbai": "Bombay", "Chennai": "chennai", "Hyderabad": "HYDERABAD", "Pune": "pune"})
r_raw["cuisine"] = messy_text(r_raw["cuisine"], 0.06, rand_case)
r_raw.loc[r_raw.sample(3, random_state=2).index, "avg_prep_time_min"] = np.nan
r_raw = pd.concat([r_raw, r_raw.sample(2, random_state=3)]).reset_index(drop=True)

# --- customers
c_raw = cust.drop(columns=["_fav_cuisine", "_prop"]).copy()
c_raw["gender"] = c_raw["gender"].astype(object)
gm = rng.random(N_CUST)
c_raw.loc[gm < 0.06, "gender"] = c_raw.loc[gm < 0.06, "gender"].map({"Male": "M", "Female": "F", "Other": "Other"})
c_raw.loc[(gm >= 0.06) & (gm < 0.10), "gender"] = c_raw.loc[(gm >= 0.06) & (gm < 0.10), "gender"].str.lower()
c_raw.loc[(gm >= 0.10) & (gm < 0.12), "gender"] = np.nan
c_raw["age"] = c_raw["age"].astype(float)
am = rng.random(N_CUST)
c_raw.loc[am < 0.03, "age"] = np.nan
c_raw.loc[(am >= 0.03) & (am < 0.034), "age"] = rng.choice([0, 3, 150, 999], ((am >= 0.03) & (am < 0.034)).sum())
city_var = {"Bengaluru": ["Bangalore", "bengaluru", " Bengaluru", "BLR"], "Hyderabad": ["Hyd", "hyderabad", "Hyderabad "],
            "Chennai": ["Madras", "chennai"], "Pune": ["PUNE", "pune "], "Mumbai": ["Bombay", "mumbai", "MUMBAI"]}
cm = rng.random(N_CUST) < 0.12
c_raw.loc[cm, "city"] = [city_var[v][rng.integers(0, len(city_var[v]))] for v in c_raw.loc[cm, "city"]]
c_raw["membership_type"] = messy_text(c_raw["membership_type"], 0.05, rand_case)
sd = c_raw["signup_date"]
fmt_m = rng.random(N_CUST) < 0.2
c_raw["signup_date"] = np.where(fmt_m, sd.dt.strftime("%d/%m/%Y"), sd.dt.strftime("%Y-%m-%d"))
c_raw = pd.concat([c_raw, c_raw.sample(150, random_state=4)]).sample(frac=1, random_state=5).reset_index(drop=True)

# --- orders
o_raw = orders.copy()
fm = rng.random(len(o_raw)) < 0.15
o_raw["order_datetime"] = np.where(fm, o_raw["order_datetime"].dt.strftime("%d-%m-%Y %H:%M"), o_raw["order_datetime"].dt.strftime("%Y-%m-%d %H:%M:%S"))
o_raw["order_status"] = messy_text(o_raw["order_status"], 0.04, rand_case)
o_raw["payment_method"] = o_raw["payment_method"].astype(object)
o_raw.loc[o_raw.sample(frac=0.012, random_state=6).index, "payment_method"] = np.nan
pv = rng.random(len(o_raw)) < 0.03
o_raw.loc[pv, "payment_method"] = o_raw.loc[pv, "payment_method"].map({"UPI": "upi", "Card": "Credit/Debit Card", "Cash on Delivery": "COD", "Wallet": "wallet"})
o_raw["total_amount"] = o_raw["total_amount"].astype(object)
rs = rng.random(len(o_raw)) < 0.006
o_raw.loc[rs, "total_amount"] = ["₹" + f"{v:.2f}" for v in o_raw.loc[rs, "total_amount"]]
neg = o_raw.sample(90, random_state=7).index
o_raw.loc[neg, "item_total"] = -o_raw.loc[neg, "item_total"]
bad_dt = o_raw[o_raw["delivery_time_min"].notna()].sample(180, random_state=8).index
o_raw.loc[bad_dt, "delivery_time_min"] = rng.choice([0, -5, 480, 999], len(bad_dt))
bad_rt = o_raw[o_raw["customer_rating"].notna()].sample(70, random_state=9).index
o_raw.loc[bad_rt, "customer_rating"] = rng.choice([0, 6, 10], len(bad_rt))
o_raw.loc[o_raw.sample(frac=0.008, random_state=10).index, "delivery_distance_km"] = np.nan
o_raw = pd.concat([o_raw, o_raw.sample(500, random_state=11)]).sample(frac=1, random_state=12).reset_index(drop=True)

r_raw.to_csv(os.path.join(OUT, "restaurants_raw.csv"), index=False)
c_raw.to_csv(os.path.join(OUT, "customers_raw.csv"), index=False)
o_raw.to_csv(os.path.join(OUT, "orders_raw.csv"), index=False, encoding="utf-8")
print("restaurants_raw:", r_raw.shape, "| customers_raw:", c_raw.shape, "| orders_raw:", o_raw.shape)
