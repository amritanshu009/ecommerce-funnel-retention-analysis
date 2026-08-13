# Ecommerce Funnel & Retention Analysis

Analysis of ecommerce purchase funnel drop-off, monthly conversion trends, returning-user behavior, and device-level conversion using the Google Analytics 4 (GA4) public sample dataset for the Google Merchandise Store.

Built with **BigQuery, Python, and Looker Studio**.

**Live dashboard:** [Looker Studio Report](https://datastudio.google.com/reporting/e041eda8-ba27-42f0-966d-4aeb14f21274/page/ESq4F)
**Full findings & recommendations:** [PRODUCT_MEMO.md](./PRODUCT_MEMO.md)

---

## Business Case

An ecommerce team needs visibility into where users leave the buying journey, whether conversion remains stable over time, and how much observed activity comes from returning users.

This project analyzes those questions using Google's public GA4 ecommerce event dataset and translates the results into prioritized product and growth recommendations.

The analysis focuses on four questions:

1. Where is the largest user drop-off in the purchase funnel?
2. How does view-to-purchase conversion vary across the observed months?
3. What share of observed monthly users are returning users?
4. Does purchase conversion differ meaningfully between desktop and mobile users?

### Data Source

The project uses Google's public GA4 sample dataset:

```text
bigquery-public-data.ga4_obfuscated_sample_ecommerce
```

The dataset represents Google Merchandise Store ecommerce activity and covers the analysis window from **November 1, 2020 through January 31, 2021**, a total of **92 days**.

Because the data is hosted as a BigQuery public dataset, no local raw-data upload is required for the SQL analysis.

---

## Data Architecture

```text
Data Source
    │
    ▼
Google GA4 Public Dataset
BigQuery events_* tables
    │
    ▼
SQL Validation & Modeling
    ├── Event validation
    ├── User-level funnel
    ├── Monthly conversion
    ├── New vs. returning users
    └── Device-level export
    │
    ├─────────────────────────────┐
    ▼                             ▼
Looker Studio                 Python / pandas
Dashboard                     + scipy
                                  │
                                  ▼
                           Chi-square test
```

### Workflow

* **Sourcing:** BigQuery public GA4 `events_*` tables.
* **Validation:** event names and the available date range are checked before analysis.
* **Modeling:** SQL converts event-level activity into user-level and month-level metrics.
* **Analysis:** SQL handles funnel, monthly conversion, and new-vs-returning logic; Python performs device-level conversion analysis and a chi-square test of independence.
* **Visualization:** Looker Studio presents the funnel, monthly conversion trend, new-vs-returning users, and KPI scorecards.

---

## Key Insights & Metrics

| # | Metric              | Finding                                                                                                                                                                            |
| - | ------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1 | Funnel drop-off     | Only **15.9%** of users who viewed a product reached `begin_checkout`, making this the largest observed funnel drop.                                                               |
| 2 | Final funnel stage  | **76.8%** of users who reached the payment-info stage went on to purchase.                                                                                                         |
| 3 | Monthly conversion  | **Nov 7.15% → Dec 8.62% → Jan 5.45%**, showing substantial month-to-month variation.                                                                                               |
| 4 | Returning-user rate | Returning users represented approximately **4.2%** of observed monthly active users across December and January.                                                                   |
| 5 | Device conversion   | Mobile converted at **7.42%** versus Desktop at **6.95%**.                                                                                                                         |
| 6 | Statistical test    | Device and purchase outcome showed a statistically significant association at the 5% level (**p = 0.0306**), although the conversion-rate gap was only **0.47 percentage points**. |

Full reasoning, limitations, validation decisions, and business recommendations are documented in **[PRODUCT_MEMO.md](./PRODUCT_MEMO.md)**.

---

## Purchase Funnel

The user-level funnel produced:

| Stage              |  Users | Step Conversion |
| ------------------ | -----: | --------------: |
| Viewed Item        | 61,252 |               — |
| Began Checkout     |  9,715 |           15.9% |
| Added Payment Info |  5,751 |           59.2% |
| Purchased          |  4,419 |           76.8% |

The largest observed drop occurs between **product view and checkout initiation**.

The funnel is intentionally user-level rather than a strict within-session sequence. A user is counted as reaching a stage if the event occurred at least once during the 92-day observation window.

---

## Monthly Conversion Trend

View-to-purchase conversion varied across the three observed months:

| Month    | Viewed Users | Purchased Users | Conversion Rate |
| -------- | -----------: | --------------: | --------------: |
| Nov 2020 |       21,440 |           1,532 |           7.15% |
| Dec 2020 |       22,906 |           1,975 |           8.62% |
| Jan 2021 |       19,629 |           1,069 |           5.45% |

December recorded the highest conversion rate, followed by a substantial decline in January.

The observation window contains only three months, so this project treats the pattern as **month-to-month variation rather than evidence of recurring seasonality**.

---

## New vs. Returning Users

The monthly analysis produced:

| Month    | New Users | Returning Users |
| -------- | --------: | --------------: |
| Nov 2020 |    79,421 |               0 |
| Dec 2020 |    99,664 |           4,651 |
| Jan 2021 |    91,069 |           3,721 |

November is the first month available in the dataset, so users observed during that month cannot be reliably identified as returning from an earlier period.

For that reason, the returning-user KPI uses **December and January**, where returning users represent approximately **4.2%** of observed monthly active users.

---

## Device Conversion Analysis

The device-level BigQuery export was analyzed in Python using `pandas` and `scipy`.

The analysis intentionally compares **desktop and mobile users who entered the funnel by viewing a product**.

| Device  | Funnel Records | Purchases | Conversion Rate |
| ------- | -------------: | --------: | --------------: |
| Desktop |         36,323 |     2,526 |           6.95% |
| Mobile  |         24,810 |     1,840 |           7.42% |

Total desktop/mobile funnel records analyzed:

```text
61,133
```

A chi-square test of independence returned:

```text
Chi-square statistic: 4.68
p-value: 0.0306
```

Since:

```text
p < 0.05
```

the observed relationship between device category and purchase outcome is statistically significant at the 5% level.

However, the difference between mobile and desktop conversion is only:

```text
7.42% - 6.95% = 0.47 percentage points
```

so the result is statistically significant but modest in practical magnitude.

---

## Folder Structure

```text
ecommerce-funnel-retention-analysis/
│
├── README.md
├── PRODUCT_MEMO.md
├── Product_Memo.docx
├── requirements.txt
├── .gitignore
│
├── sql/
│   ├── 01_event_validation.sql
│   ├── 02_purchase_funnel.sql
│   ├── 03_monthly_conversion_trend.sql
│   ├── 04_new_vs_returning_users.sql
│   └── 05_device_funnel_export.sql
│
├── notebooks/
│   └── device_conversion_analysis.ipynb
│
└── data/
    └── README.md
```

`data/device_funnel.csv` is generated locally from BigQuery and is intentionally excluded from version control.

---

## Reproducibility Guide

### Prerequisites

* Google account
* Python 3.9+
* Git

---

### 1. Download the Repository

```bash
git clone https://github.com/amritanshu009/ecommerce-funnel-retention-analysis.git
cd ecommerce-funnel-retention-analysis
```

If you already have the project locally, you can skip this step.

---

### 2. Set Up BigQuery

Create or select a Google Cloud project and open **BigQuery Studio**.

The SQL files query:

```text
bigquery-public-data.ga4_obfuscated_sample_ecommerce
```

No raw GA4 dataset needs to be uploaded locally.

Run the SQL files in order:

```text
01_event_validation.sql
02_purchase_funnel.sql
03_monthly_conversion_trend.sql
04_new_vs_returning_users.sql
05_device_funnel_export.sql
```

#### `01_event_validation.sql`

Validates:

* available GA4 event names
* event counts
* dataset date range

#### `02_purchase_funnel.sql`

Builds the overall user-level purchase funnel.

#### `03_monthly_conversion_trend.sql`

Calculates monthly view-to-purchase conversion.

#### `04_new_vs_returning_users.sql`

Classifies users as new or returning within the available observation window.

#### `05_device_funnel_export.sql`

Produces the desktop/mobile funnel dataset used by the Python statistical analysis.

---

### 3. Export the Device Dataset

Run:

```text
sql/05_device_funnel_export.sql
```

in BigQuery.

Download the query result as CSV and save it as:

```text
data/device_funnel.csv
```

The export is already restricted to:

```text
viewed_item = 1
```

and:

```text
device_category IN ('desktop', 'mobile')
```

so the resulting file contains only the records required for the Python comparison.

---

### 4. Create the Python Environment

#### macOS / Linux

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

#### Windows

```bash
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

---

### 5. Run the Notebook

Start Jupyter:

```bash
jupyter notebook
```

Then open:

```text
notebooks/device_conversion_analysis.ipynb
```

Alternatively, open the notebook directly in VS Code and select the virtual environment as the notebook kernel.

Run all cells.

Expected final results are approximately:

```text
Total funnel records: 61,133

Desktop conversion: 6.95%
Mobile conversion:  7.42%

Chi-square statistic: 4.68
p-value: 0.0306
```

---

## Looker Studio Dashboard

The project includes a live Looker Studio dashboard linked at the top of this README.

The dashboard visualizes:

* overall purchase funnel
* monthly conversion rate
* new vs. returning users
* conversion and funnel KPI scorecards

The dashboard data should be consistent with the SQL definitions documented in this repository.

---

## Data & Security Notes

* The original GA4 dataset is not stored in this repository.
* `device_funnel.csv` is generated locally from BigQuery and excluded from Git.
* No API keys are required by the SQL or notebook.
* No Google service-account credentials are stored in this repository.
* `.env`, credential files, local virtual environments, editor settings, and macOS `.DS_Store` files are excluded through `.gitignore`.

---

## Tech Stack

* **BigQuery / GoogleSQL:** event validation, user-level aggregation, funnel analysis, monthly conversion analysis, new-vs-returning logic
* **Python:** pandas
* **Statistics:** scipy chi-square test of independence
* **Notebook:** Jupyter
* **Visualization:** Looker Studio
* **Version Control:** Git / GitHub

---

## Key Limitation

The funnel is based on whether a user reached each event at least once during the full observation window. It does not enforce strict event order within the same session.

A more rigorous future version would construct session-level sequences using fields such as `event_timestamp` and session identifiers before measuring stage-to-stage progression.

See **[PRODUCT_MEMO.md](./PRODUCT_MEMO.md)** for the complete limitations, recommendations, and next steps.
