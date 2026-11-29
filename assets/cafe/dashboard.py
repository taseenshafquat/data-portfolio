import pandas as pd
import matplotlib
matplotlib.use("agg")
import matplotlib.pyplot as plt

df = pd.read_csv("after.csv")
by_cat = df.groupby("category")["total"].sum().sort_values(ascending=False)
top_items = df.groupby("item")["total"].sum().sort_values(ascending=False).head(5)

print("Revenue by category")
print(by_cat.round(2).to_string())
print()
print("Top 5 items")
print(top_items.round(2).to_string())

bg, fg, acc = "#0b0b0f", "#f3efe8", "#ff6a1a"
fig, axes = plt.subplots(1, 2, figsize=(10, 4), facecolor=bg)
for ax, data, title in zip(axes, [by_cat, top_items], ["Revenue by category", "Top 5 items"]):
    ax.set_facecolor(bg)
    ax.bar(data.index, data.values, color=acc)
    ax.set_title(title, color=fg)
    ax.tick_params(colors=fg, labelrotation=30)
    for spine in ax.spines.values():
        spine.set_color("#333")
fig.tight_layout()
fig.savefig("dashboard.png", dpi=110, facecolor=bg)
print("Saved dashboard.png")
