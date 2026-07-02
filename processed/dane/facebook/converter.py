import pandas as pd

h1_path = "PRPL-Facebook-Government-Report-2024_H1_Filtered.csv"
h2_path = "PRPL-Facebook-Government-Report-2024_H2_Filtered.csv"

h1 = pd.read_csv(h1_path)
h2 = pd.read_csv(h2_path)

# Combine
df = pd.concat([h1, h2], ignore_index=True)

# Ensure numeric types (already ints in your file, but safe)
for col in ["Total Requests", "Number of Requests Where Some Data Produced", "Total Requests Accounts"]:
    df[col] = pd.to_numeric(df[col], errors="coerce")

# Full-year totals per country
full_year = (
    df.groupby("Country", as_index=False)[
        ["Total Requests", "Number of Requests Where Some Data Produced", "Total Requests Accounts"]
    ]
    .sum()
)

# Recompute full-year percentage (avoid divide-by-zero)
full_year["Total Requests Percentage"] = (
    (full_year["Number of Requests Where Some Data Produced"] / full_year["Total Requests"])
    .where(full_year["Total Requests"] > 0, 0)
    .mul(100)
    .round(1)
    .astype(str) + "%"
)

full_year.to_csv("meta_requests_2024_full_year.csv", index=False)
print(full_year.head())

