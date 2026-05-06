# Amazon Last Mile Delivery Analyse — Dortmund

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=flat&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)

## Übersicht

Ein Data-Analytics-Portfolioprojekt zur Analyse der Dortmunder Stadtbezirke mit dem Ziel, optimale Zonen für Amazons Last-Mile-Delivery-Operationen zu identifizieren. Das Projekt kombiniert öffentliche Stadtdaten mit eigenen analytischen Metriken zur Unterstützung logistischer Entscheidungen.

## Geschäftliche Fragestellung

**Welche Stadtbezirke in Dortmund eignen sich am besten für Amazons Last-Mile-Delivery-Expansion?**

- Wie beeinflussen Baustellen die Lieferleistung?
- Welche Bezirke bieten die beste Bevölkerungsdichte bei gleichzeitig niedrigem Lieferrisiko?
- Wo sollte Amazon Logistik-Hubs priorisieren?

---

## Dashboard

Interaktives Power BI Dashboard mit 3 Seiten im Amazon-Farbschema.

### Seite 1 — Übersicht

KPI-Karten (604K Bevölkerung, 12 Bezirke, 28 aktive Baustellen), Bevölkerungsdiagramm nach Bezirk, Baustellenrisikodiagramm mit farbcodierter Risikobewertung, Lieferscore-Ranking und vollständige Bezirksübersichtstabelle.

![Übersicht Dashboard](Screenshots/screenshot_overview.png)

### Seite 2 — Baustellen

Detaillierte Baustellenanalyse mit vollständigen Adress- und Zeitraumdaten. Jeder Eintrag zeigt Bezirk, Straßenname, Art der Maßnahme und Sperrungstyp (z. B. Vollsperrung, halbseitige Sperrung, Spursperrung).

![Baustellen Dashboard](Screenshots/screenshot_baustellen.png)

### Seite 3 — Lieferscore

Benutzerdefiniertes Lieferscore-Ranking mit Best/Worst-Bezirks-KPIs (grün/rot hervorgehoben) und vollständiger Risikoübersichtstabelle, sortiert nach Baustellenanzahl.

![Lieferscore Dashboard](Screenshots/screenshot_lieferscore.png)

---

## Wichtigste Erkenntnisse

| Bezirk | Bevölkerung | Baustellen | Risiko | Lieferscore |
|---|---|---|---|---|
| Hombruch | 56.280 | 0 | Niedrig | 56.280 |
| Scharnhorst | 46.725 | 0 | Niedrig | 46.725 |
| Innenstadt-Ost | 57.445 | 8 | Hoch | 6.383 |
| Innenstadt-West | 53.500 | 6 | Hoch | 7.643 |

**Empfehlung:** Hombruch und Scharnhorst für Lieferhub-Standorte priorisieren. Innenstadt-Ost und Innenstadt-West bis zum Abschluss der Bauarbeiten meiden.

---

## Eigene Metrik — Lieferscore

```
Lieferscore = Bevölkerung ÷ (Anzahl Baustellen + 1)
```

Höherer Score = besseres Lieferpotenzial. Normalisiert die Bevölkerungszahl gegen aktive Störungen. Das `+1` verhindert Division durch Null und belohnt Bezirke ohne Baustellen zusätzlich.

**Score-Spanne in diesem Datensatz:** 6.383 (Innenstadt-Ost) → 56.280 (Hombruch)

---

## Tech Stack

| Schicht | Tool |
|---|---|
| Datenquelle | Open Data Dortmund (open-data.dortmund.de) |
| Datenladen | Python 3 + pandas + psycopg2 |
| Datenbank | PostgreSQL 18 |
| Datenbereinigung | SQL (DDL/DML) |
| Visualisierung | Microsoft Power BI Desktop |

---

## Projektstruktur

```
├── README.md
├── README_DE.md                   # Deutsche Version
├── amazon_dortmund_analysis.sql   # Vollständiges SQL: Schema, Bereinigung, Analyse, View
├── load_data.py                   # Python-Datenlade-Skript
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

## Kontakt

- **E-Mail:** [n.denysiuk@outlook.com](mailto:n.denysiuk@outlook.com)
- **LinkedIn:** [linkedin.com/in/nikitadenysiuk](https://www.linkedin.com/in/nikitadenysiuk/)
