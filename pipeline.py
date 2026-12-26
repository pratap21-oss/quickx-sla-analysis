import pandas as pd
RAW_FILE = "orders_raw.csv"

def clean(raw, stores):
    dedup = raw.drop_duplicates()
    no_test = dedup[dedup["customer_id"] != "test_01"]
    return no_test.drop(columns=["city"]).merge(
        stores, on="store_id", how="left", validate="many_to_one")

def check(raw, clean):
    n_dup = len(raw) - len(raw.drop_duplicates())
    n_test = len(raw.drop_duplicates()) - len(clean)
    print(f"Raw rows: {len(raw)}")
    print(f"Duplicates removed: {n_dup}")
    print(f"Test records removed: {n_test}")
    print(f"Rows after cleaning: {len(clean)}")
    print(f"Cancelled: {(clean['status'] == 'cancelled').sum()}")
    print(f"Delivered: {(clean['status'] == 'delivered').sum()}")

def summarize(clean):
    d = clean[clean["status"] == "delivered"].copy()
    d["delivery_minutes"] = d["delivery_minutes"].astype(float)
    comp = lambda x: round(100 * (x["delivery_minutes"] <= 10).mean(), 2)
    print(f"Overall compliance: {comp(d)}%")
    print("By city:"); print(d.groupby("city").apply(comp))
    w = d.groupby("cluster").apply(comp).sort_values()
    print(f"Worst cluster: {w.index[0]} at {w.iloc[0]}%")

if __name__ == "__main__":
    raw = pd.read_csv(RAW_FILE)
    stores = pd.read_csv("dark_stores.csv")
    clean_df = clean(raw, stores)
    check(raw, clean_df)
    summarize(clean_df)
