# Amazon Last Mile Delivery Analysis — Dortmund

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=flat&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)

## Overview

A data analytics portfolio project analyzing Dortmund's city districts to identify optimal zones for Amazon's Last Mile Delivery operations. The project combines open public data with custom analytical metrics to support logistics decision-making.

## Business Question

**Which districts in Dortmund are best suited for Amazon's last-mile delivery expansion?**

- How do construction sites affect delivery performance?
- Which districts offer the best population density vs. lowest delivery risk?
- Where should Amazon prioritize logistics hubs?

---

## Dashboard

3-page interactive Power BI dashboard in Amazon brand colors.

### Page 1 — Übersicht (Overview)

KPI cards (604K population, 12 districts, 28 active construction sites), population bar chart by district, construction site risk chart with color-coded risk levels, delivery score ranking, and a full district summary table.

![Overview Dashboard](Screenshots/screenshot_overview.png)

### Page 2 — Baustellen (Construction Sites)

Detailed construction site analysis with full address and timeline data. Each entry shows the district, street name, type of work, and closure type (e.g. Vollsperrung = full closure, halbseitige Sperrung = partial closure).

![Construction Sites Dashboard](Screenshots/screenshot_baustellen.png)

### Page 3 — Lieferscore (Delivery Score)

Custom delivery score ranking with best/worst district KPIs highlighted in green/red, and a full risk overview table sorted by construction site count.

![Delivery Score Dashboard](Screenshots/screenshot_lieferscore.png)

---

## Key Findings

| District | Population | Construction Sites | Risk | Delivery Score |
|---|---|---|---|---|
| Hombruch | 56,280 | 0 | Low | 56,280 |
| Scharnhorst | 46,725 | 0 | Low | 46,725 |
| Innenstadt-Ost | 57,445 | 8 | High | 6,383 |
| Innenstadt-West | 53,500 | 6 | High | 7,643 |

**Recommendation:** Prioritize Hombruch and Scharnhorst for delivery hub placement. Avoid Innenstadt-Ost and Innenstadt-West until construction activity decreases.

---

## Custom Metric — Lieferscore

```
Lieferscore = Population ÷ (Number of Construction Sites + 1)
```

Higher score = better delivery potential. Normalizes population against active disruptions. The `+1` prevents division by zero and ensures districts with no construction sites are rewarded, not penalized.

**Score range in this dataset:** 6,383 (Innenstadt-Ost) → 56,280 (Hombruch)

---

## Tech Stack

| Layer | Tool |
|---|---|
| Data Source | Open Data Dortmund (open-data.dortmund.de) |
| Data Loading | Python 3 + pandas + psycopg2 |
| Database | PostgreSQL 18 |
| Data Cleaning | SQL (DDL/DML) |
| Visualization | Microsoft Power BI Desktop |

---

## Project Structure

```
├── README.md
├── README_DE.md                   # German version
├── amazon_dortmund_analysis.sql   # Full SQL: schema, cleaning, analysis, view
├── load_data.py                   # Python data loading script
├── screenshots/
│   ├── screenshot_overview.png
│   ├── screenshot_baustellen.png
│   └── screenshot_lieferscore.png
└── Data/
    ├── fb62-stadtbezirke.csv
    ├── fb62-strassen.csv
    ├── fb66-baustellen-geplant-flachen.csv
    └── hauptwohnbevolkerung-nach-haushaltstypen-2023.csv
```

---


## Contact

- **Email:** [n.denysiuk@outlook.com](mailto:n.denysiuk@outlook.com)
- **LinkedIn:** [linkedin.com/in/nikitadenysiuk](https://www.linkedin.com/in/nikitadenysiuk/)
