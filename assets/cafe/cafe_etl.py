import pandas as pd

df = pd.read_csv("before.csv")
print("Step 1 - loaded", len(df), "rows")

df["item"] = df["item"].str.strip().str.title()
df["category"] = df["category"].fillna("Unknown").str.strip().str.title()
print("Step 2 - cleaned text (trimmed spaces, fixed capitalisation)")

for col in ["quantity", "price", "total"]:
    df[col] = pd.to_numeric(df[col], errors="coerce")
missing = int(df["total"].isna().sum())
df["total"] = df["total"].fillna(df["quantity"] * df["price"])
print("Step 3 - recovered", missing, "missing totals from quantity x price")

before = len(df)
df = df.dropna(subset=["item", "total"]).drop_duplicates()
print("Step 4 - removed", before - len(df), "unusable or duplicate rows")

assert df["total"].notna().all(), "validation failed: totals still missing"
print("Validation passed")

df.to_csv("after.csv", index=False)
print("Saved after.csv with", len(df), "rows")
