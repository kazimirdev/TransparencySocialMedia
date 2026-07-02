import pandas as pd

df = pd.read_csv("TikTok2024.csv")

# All columns that identify a row (everything except Period and Result)
keys = [c for c in df.columns if c not in ["Period", "Result"]]

wide = (
    df.pivot_table(index=keys, columns="Period", values="Result", aggfunc="first")
      .reset_index()
      .rename(columns={"Jan-Jun 2024": "H1_2024", "Jul-Dec 2024": "H2_2024"})
)

print(wide.head())
wide.to_csv("TikTok2024MergedYear.csv", index=False)

