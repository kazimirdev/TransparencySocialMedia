import pandas as pd
import numpy as np
import re
import pycountry

# --- Paths (your uploaded files)
META_PATH   = "facebook/meta_requests_2024_full_year.csv"
FREEDOM_PATH= "freedom-score-fh-2024.csv"
GOOGLE_PATH = "google/google-global-user-data-requests-2024.csv"
TIKTOK_PATH = "tiktok/TikTok2024MergedYear.csv"

# --- Helpers
def normalize_country(s: str) -> str:
    if pd.isna(s): 
        return ""
    s = str(s).strip()
    s = re.sub(r"\s+", " ", s)
    return s

SPECIAL = {
    "United States": "USA", "United States of America": "USA",
    "United Kingdom": "GBR",
    "Russia": "RUS", "Iran": "IRN", "Syria": "SYR",
    "North Korea": "PRK", "South Korea": "KOR",
    "Congo (Kinshasa)": "COD", "Congo (Brazzaville)": "COG",
    "Democratic Republic of the Congo": "COD", "Democratic Republic of Congo": "COD",
    "Cote d'Ivoire": "CIV", "Côte d’Ivoire": "CIV", "Ivory Coast": "CIV",
    "Eswatini": "SWZ", "Swaziland": "SWZ",
    "Kosovo": "XKX",
    "Aland Islands": "ALA", "Åland Islands": "ALA",
    "Curacao": "CUW", "Curaçao": "CUW",
    "Antigua": "ATG",
    "Macedonia": "MKD", "North Macedonia": "MKD",
    "Reunion": "REU", "Réunion": "REU",
    "Saint Barthelemy": "BLM", "Saint Barthélemy": "BLM",
    "Saint Helena": "SHN", "Saint Martin": "MAF",
    "Sint Maarten": "SXM", "St. Lucia": "LCA",
    "The Bahamas": "BHS", "The Gambia": "GMB",
    "US Virgin Islands": "VIR", "U.S. Virgin Islands": "VIR",
    "Vatican City": "VAT",
}

def name_to_iso3(name: str):
    name = normalize_country(name)
    if not name:
        return np.nan
    if name in SPECIAL:
        return SPECIAL[name]
    try:
        return pycountry.countries.lookup(name).alpha_3
    except Exception:
        return np.nan

def iso2_to_iso3(iso2: str):
    iso2 = str(iso2).strip().upper()
    try:
        c = pycountry.countries.get(alpha_2=iso2)
        return c.alpha_3 if c else np.nan
    except Exception:
        return np.nan

def metric_to_col(m):
    m = str(m).strip()
    m = re.sub(r"[^A-Za-z0-9]+", "_", m)
    m = re.sub(r"_+", "_", m).strip("_")
    return "TikTok_" + m

# --- Load datasets
meta = pd.read_csv(META_PATH)

freedom = pd.read_csv(FREEDOM_PATH, header=None, names=["Country","ISO3","Year","FreedomScore"])
freedom["FreedomScore"] = pd.to_numeric(freedom["FreedomScore"], errors="coerce")
freedom_2024 = freedom[freedom["Year"] == 2024][["ISO3","Country","FreedomScore"]].drop_duplicates()

google = pd.read_csv(GOOGLE_PATH, header=None,
                     names=["period_end","country","ISO2","request_type","requests","pct_some","accounts"])
google["ISO3"] = google["ISO2"].map(iso2_to_iso3)
google["pct_some"] = pd.to_numeric(google["pct_some"], errors="coerce")

tiktok = pd.read_csv(TIKTOK_PATH)

# --- Meta (already full-year)
meta["Country"] = meta["Country"].map(normalize_country)
meta["ISO3"] = meta["Country"].map(name_to_iso3)
meta["Meta_TotalRequests"] = pd.to_numeric(meta["Total Requests"], errors="coerce")
meta["Meta_RequestsSomeData"] = pd.to_numeric(meta["Number of Requests Where Some Data Produced"], errors="coerce")
meta["Meta_Accounts"] = pd.to_numeric(meta["Total Requests Accounts"], errors="coerce")
meta["Meta_CompliancePct"] = pd.to_numeric(meta["Total Requests Percentage"].astype(str).str.replace("%",""), errors="coerce")
meta_final = meta[["ISO3","Country","Meta_TotalRequests","Meta_RequestsSomeData","Meta_Accounts","Meta_CompliancePct"]]

# --- Google (aggregate to full-year per country; estimate some-data count)
tmp = google.copy()
tmp["weighted"] = tmp["requests"] * tmp["pct_some"]
g = tmp.groupby(["ISO3","country","request_type"], as_index=False).agg(
    requests=("requests","sum"),
    accounts=("accounts","sum"),
    weighted=("weighted","sum"),
)
g["Google_TypePctSomeData"] = (g["weighted"] / g["requests"]).where(g["requests"] > 0)
g["Google_TypeEstSomeDataCount"] = np.round(g["requests"] * g["Google_TypePctSomeData"] / 100.0)

# Exclude Preservation from disclosure totals
is_pres = g["request_type"].str.contains("Preservation", case=False, na=False)
g_tot = g.loc[~is_pres].groupby("ISO3", as_index=False).agg(
    Google_TotalRequests=("requests","sum"),
    Google_TotalAccounts=("accounts","sum"),
    Google_EstRequestsSomeData=("Google_TypeEstSomeDataCount","sum"),
)
g_tot["Google_EstCompliancePct"] = (
    (g_tot["Google_EstRequestsSomeData"] / g_tot["Google_TotalRequests"])
    .where(g_tot["Google_TotalRequests"] > 0) * 100
)

pol = g[g["request_type"].str.lower().eq("police requests")].groupby("ISO3", as_index=False).agg(
    Google_PoliceRequests=("requests","sum"),
    Google_PoliceAccounts=("accounts","sum"),
    Google_PolicePctSomeData=("Google_TypePctSomeData","mean"),
)

google_final = g_tot.merge(pol, on="ISO3", how="left")

# --- TikTok (pivot metrics into columns; normalize % to 0–100)
tiktok["Market"] = tiktok["Market"].map(normalize_country)
tiktok = tiktok[tiktok["Market"].str.lower() != "all"]  # drop global total
tiktok["ISO3"] = tiktok["Market"].map(name_to_iso3)

tiktok["2024"] = pd.to_numeric(tiktok["2024"], errors="coerce")
tiktok["metric_col"] = tiktok["Metric"].map(metric_to_col)

tiktok_wide = (
    tiktok.pivot_table(index=["ISO3","Market"], columns="metric_col", values="2024", aggfunc="first")
         .reset_index()
         .rename(columns={"Market":"Country"})
)

pct_cols = [c for c in tiktok_wide.columns if "TikTok_Percentage_" in c]
for c in pct_cols:
    tiktok_wide[c] = pd.to_numeric(tiktok_wide[c], errors="coerce")
    # if value looks like proportion (<=1), convert to %
    tiktok_wide[c] = np.where(tiktok_wide[c].notna() & (tiktok_wide[c] <= 1.0), tiktok_wide[c]*100, tiktok_wide[c])

# --- Merge all (outer join so you don’t lose countries)
combined = (
    freedom_2024.rename(columns={"Country":"FH_Country"})
    .merge(meta_final, on="ISO3", how="outer")
    .merge(google_final, on="ISO3", how="outer")
    .merge(tiktok_wide, on="ISO3", how="outer")
)

# Choose a preferred country name
combined["Country"] = combined["FH_Country"]
for c in ["Country_x", "Country_y", "Country"]:
    if c in combined.columns:
        combined["Country"] = combined["Country"].fillna(combined.get(c))

combined = combined.drop(columns=[c for c in ["FH_Country","Country_x","Country_y"] if c in combined.columns], errors="ignore")

# Reorder + export
front = ["ISO3","Country","FreedomScore"]
rest = [c for c in combined.columns if c not in front]
combined = combined[front + rest]

combined.to_csv("merged.csv", index=False)

