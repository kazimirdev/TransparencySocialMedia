# Transparency of Social Media Platforms

Statistical analysis of the relationship between government data requests, platform disclosure rates, and country freedom.

This repository contains the complete research pipeline used to analyze the transparency reports published by **Google**, **Meta**, and **TikTok** together with **Freedom House Freedom Score** data. The project investigates whether the percentage of government requests fulfilled by these platforms is associated with the level of political freedom in a country while accounting for the overall volume of requests.

The study was prepared as part of a data analysis course at the **University of Warsaw**.

---

## Research Questions

The project aims to answer the following questions:

- Is the Freedom Score associated with the percentage of requests for which platforms disclose user data?
- Does this relationship remain after accounting for the number of government requests?
- Does request volume influence disclosure rates?
- Are there systematic differences between freer and less free countries?
- Do Google, Meta, and TikTok behave similarly?
- Are the conclusions robust to estimation error?

---

## Methodology

The analysis combines official transparency reports with Freedom House indicators using the following workflow:

```
Official Transparency Reports
            │
            ▼
      Data Cleaning
            │
            ▼
 Country Normalization
            │
            ▼
Merge with Freedom House
            │
            ▼
 Statistical Analysis
            │
            ▼
 Visualization & Presentation
```

Large differences in the number of requests between countries are reduced using the transformation:

```
ln(requests + 1)
```

The following statistical methods are used:

- Spearman rank correlation
- Partial Spearman correlation
- Ordinary Least Squares (OLS) regression
- Student's t-test
- Margin of Error (95%)

---

## Repository Structure

```
.
├── raw
│   ├── facebook
│   ├── google
│   ├── tiktok
│   └── freedom-score-fh
│
├── processed
│   ├── dane
│   │   ├── facebook
│   │   ├── google
│   │   ├── tiktok
│   │   └── merger.py
│   │
│   └── obliczenia
│       ├── *.R
│       ├── merged.csv
│       └── analysis outputs
│
├── transparency_presentation.pdf
└── transparency_presentation.odp
```

---

## Data Sources

The project uses only publicly available datasets.

### Google

Official Google Transparency Report

https://transparencyreport.google.com/

### Meta

Meta Transparency Center

https://transparency.meta.com/

### TikTok

TikTok Transparency Center

https://www.tiktok.com/transparency/

### Freedom House

Freedom in the World

https://freedomhouse.org/

---

## Technologies

- R
- RStudio
- Python
- LibreOffice Calc
- LibreOffice Impress

---

## Main Findings

The analysis demonstrates that:

- Countries with higher Freedom Scores generally receive higher disclosure rates from Google and Meta.
- Google exhibits the strongest positive association between freedom and disclosure.
- Meta also shows a statistically significant relationship.
- TikTok demonstrates substantially weaker dependence on country freedom.
- After controlling for request volume, the relationship remains significant for Google and Meta but largely disappears for TikTok.
- The results remain robust under estimated confidence intervals.

---

## Reproducing the Analysis

1. Download the official transparency reports from each platform.
2. Place the datasets inside the `raw/` directory.
3. Execute the preprocessing scripts.
4. Merge datasets with Freedom House indicators.
5. Run the statistical analysis in R.
6. Generate the figures and presentation.

---

## Presentation

The complete presentation describing the methodology, statistical models, and conclusions is available in:

- `transparency_presentation.pdf`
- `transparency_presentation.odp`

---

## License

This repository is intended for research and educational purposes.

All original datasets remain the property of their respective publishers.

---

## Author

**Kazimir Shkirtovsky**

University of Warsaw  
Faculty of Political Science and International Studies
