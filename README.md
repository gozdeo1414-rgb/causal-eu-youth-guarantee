# Did the EU's Reinforced Youth Guarantee Reduce Youth NEET Rates? A Trend-Adjusted Causal Evaluation

## Executive Summary & Key Findings
In October 2020, the European Union adopted the **Reinforced Youth Guarantee** (enforced across member states in 2021) to combat youth unemployment and inactivity. Using official **World Bank / ILOSTAT** panel data (`2013–2024`) comparing 12 EU member states against non-EU European peers (`CHE`, `GBR`, `ISL`, `NOR`), this study demonstrates why accounting for pre-existing trends is essential in policy journalism:

* **Naive vs. Trend-Adjusted Causal Estimates:** A standard Two-Way Fixed Effects Difference-in-Differences (DiD) specification suggests that youth NEET rates dropped by **-1.36 percentage points** (`p = 0.0035`) in EU member states after 2021. However, a **2017 placebo test** reveals a nearly identical pre-trend gap (**-1.34 percentage points**, `p = 0.0005`), indicating that EU countries were already on a steeper downward trajectory since 2013.
* **Isolating the True Policy Acceleration:** Once **country-specific linear time trends** are controlled for, the estimated additional causal impact of the 2021 reform shrinks to **-0.39 percentage points (`p = 0.441`)**—statistically indistinguishable from zero.
* **Journalistic Takeaway:** While Southern European states (`ITA`, `ESP`, `GRC`) achieved substantial post-2021 reductions in youth inactivity, econometric evidence indicates these gains largely reflect the continuation of a decade-long structural recovery rather than a sharp, standalone policy shock from the 2021 revision.

---

## Visual Evidence

### 1. EU Member States vs. Non-EU Peers (2013–2024)
![EU NEET Trends](visuals/01_eu_neet_trends_main.png)

### 2. Annual Event Study Estimates (Reference Year: 2020)
![Event Study](visuals/02_eu_neet_event_study.png)

### 3. Country-by-Country Trajectories
![Country Grid](visuals/03_country_comparison_grid.png)

---

## Methodology & Identification Strategy

To separate genuine policy acceleration from pre-existing secular trends, we estimate a Two-Way Fixed Effects DiD model augmented with unit-specific linear time trends:

$$Y_{it} = \alpha_i + \lambda_t + \gamma_i t + \beta (\text{EU}_i \times \text{Post2021}_t) + \epsilon_{it}$$

* **Treatment Group (n = 12):** `AUT`, `BEL`, `DEU`, `ESP`, `FIN`, `FRA`, `GRC`, `ITA`, `NLD`, `POL`, `PRT`, `SWE`
* **Control Group (n = 4):** `CHE` (Switzerland), `GBR` (United Kingdom), `ISL` (Iceland), `NOR` (Norway). *(Note: `TUR` is excluded from the primary specification due to distinct macroeconomic volatility, though retained in the raw dataset).*
* **Data Source:** World Bank Open Data / ILOSTAT indicator `SL.UEM.NEET.ZS` (Share of youth aged 15–24 not in education, employment, or training).

---

## Repository Structure
```text
├── data/
│   ├── raw/          # Unmodified World Bank / ILOSTAT bulk CSV & metadata files
│   └── processed/    # Cleaned country-year panel (eu_neet_panel_2013_2024.csv)
├── scripts/
│   ├── 01_eurostat_veri_cekme.R                      # Automated API data ingestion
│   ├── 02_nedensel_analiz.R                          # Baseline TWFE DiD & 2017 placebo test
│   └── 03_trend_duzeltmeli_analiz_ve_grafikler.R     # Country-trend DiD, Event Study & visuals
└── visuals/          # Publication-ready PNG charts
```

## Reproducibility
All scripts use **Base R** with direct API ingestion and zero external binary dependencies.
 
