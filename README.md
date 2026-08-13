# Ecommerce Funnel & Retention Analysis

Analysis of purchase funnel drop-off, seasonal conversion trends, retention, and device
behavior using real Google Analytics 4 (GA4) event data from the Google Merchandise Store,
built with BigQuery, Python, and Looker Studio.

**Live dashboard:** [Looker Studio Report](https://datastudio.google.com/reporting/e041eda8-ba27-42f0-966d-4aeb14f21274)
**Full findings & recommendations:** [PRODUCT_MEMO.md](./PRODUCT_MEMO.md)

---

## Business Case

An ecommerce team needs to know three things to act: where in the buying journey users
are being lost, whether conversion performance is stable enough to plan against, and
whether growth is coming from new customers or repeat business. Without this, marketing
spend, UX investment, and retention efforts get allocated on guesswork rather than
evidence.

This project answers those questions directly using real GA4 production-schema event
data (the same event structure used across real GA4 properties), and turns the findings
into specific, prioritized recommendations rather than just descriptive statistics — see
[PRODUCT_MEMO.md](./PRODUCT_MEMO.md) for the full reasoning and trade-offs behind each one.

**Note on data source:** this analysis uses Google's public GA4 sample dataset for the
Google Merchandise Store (`bigquery-public-data.ga4_obfuscated_sample_ecommerce`), not
YouTube data — YouTube does not publish user-level clickstream data publicly. This
dataset was chosen because it is real, Google-published, production-schema event data,
which allows the same funnel/cohort/statistical techniques to be demonstrated without
fabricating or simulating data.

---

## Data Architecture

```
Data Sourcing          →  Cleaning & Modeling        →  Analysis                    →  Visualization
─────────────────         ──────────────────             ────────                       ──────────────
GA4 public dataset        SQL: event validation,         SQL: funnel, cohort,           Looker Studio
in BigQuery                UNNEST of nested event         monthly trend queries          dashboard (KPI
(92 days, Nov              params, user-level                                           scorecards +
2020–Jan 2021)              aggregation                  Python: data cleaning,          3 charts)
                                                            chi-square significance
                                                            test on device conversion
```

- **Sourcing:** BigQuery, querying `events_*` wildcard tables directly (no data pipeline/ETL needed — GA4 public dataset is pre-loaded).
- **Cleaning/Modeling:** SQL handles nested/repeated `event_params` fields via `UNNEST`, and aggregates event-level data up to user-level and month-level grain.
- **Analysis:** SQL for funnel and cohort logic; Python (pandas + scipy) for a chi-square test of independence on device-level conversion.
- **Visualization:** Looker Studio dashboard connected via custom BigQuery SQL data sources, refreshable independent of this repo.

---

## Key Insights & Metrics

| # | Metric | Finding |
|---|---|---|
| 1 | Funnel drop-off (view → checkout) | Only **15.9%** of users who view a product ever start checkout — the largest leak in the funnel. Checkout-to-purchase completion is strong (76.8%). |
| 2 | Monthly conversion rate | **Nov 7.15% → Dec 8.62% → Jan 5.45%** — conversion is seasonal, not stable; ~37% relative drop from December's peak. |
| 3 | Returning user rate | **~4.2%** of monthly active users (Dec–Jan) are returning visitors — this business is acquisition-heavy. |
| 4 | Device effect on conversion | Mobile (7.52%) vs. Desktop (6.95%), statistically significant (p=0.028) but practically small — not a priority lever. |

Full reasoning, validation approach, and business recommendations for each finding are in **[PRODUCT_MEMO.md](./PRODUCT_MEMO.md)**.

---

## Folder Structure

```
ecommerce-funnel-retention-analysis/
├── README.md                          # This file
├── PRODUCT_MEMO.md                    # Full findings, recommendations, trade-offs, next steps
├── Product_Memo.docx                  # Word version of the memo (same content)
├── requirements.txt                   # Python dependencies
├── .gitignore
│
├── sql/                                # All BigQuery SQL, in the order they were run
│   ├── 01_event_validation.sql
│   ├── 02_purchase_funnel.sql
│   ├── 03_monthly_conversion_trend.sql
│   ├── 04_new_vs_returning_users.sql
│   └── 05_device_funnel_export.sql
│
├── notebooks/
│   └── device_conversion_analysis.ipynb   # Python: cleaning + chi-square test
│
├── data/
│   └── README.md                      # Explains how to regenerate the (gitignored) CSV export
│
└── assets/                            # Dashboard screenshots (optional, for README preview)
```

---

## Reproducibility Guide (Run Anywhere)

### Prerequisites
- A Google account (free) — no credit card required
- Python 3.9+ installed locally
- `git` installed locally

### 1. BigQuery Setup (no cost — public dataset + free sandbox tier)
1. Go to [console.cloud.google.com](https://console.cloud.google.com), sign in, create a new project.
2. Decline/skip any billing account prompt — this keeps you on the free **BigQuery Sandbox** tier (10GB storage, 1TB query/month, no card needed). Querying the public dataset below does not count against your storage quota.
3. Navigate to **BigQuery** in the console.
4. Run any query in `sql/` directly against `bigquery-public-data.ga4_obfuscated_sample_ecommerce` — no data loading or credentials setup required, since this is a public dataset.

### 2. Python Environment (for the notebook)
Works identically on Windows, macOS, and Linux:

```bash
# Clone the repo
git clone https://github.com/<your-username>/ecommerce-funnel-retention-analysis.git
cd ecommerce-funnel-retention-analysis

# Create a virtual environment
python -m venv venv

# Activate it
# macOS/Linux:
source venv/bin/activate
# Windows:
venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Launch Jupyter
jupyter notebook notebooks/device_conversion_analysis.ipynb
```

Before running the notebook, export `sql/05_device_funnel_export.sql` from BigQuery as
CSV and save it to `data/device_funnel.csv` (see `data/README.md` — this file is
gitignored and not included in the repo since it's a raw data export).

### 3. Dashboard
The Looker Studio dashboard is pre-built and linked at the top of this README — no
setup required to view it. To rebuild it yourself: create a new BigQuery custom-SQL
data source in Looker Studio for each query in `sql/`, then connect charts/scorecards
to the resulting fields.

---

## Data Storage Notes

- Raw and processed data files are **not** committed to this repo (`data/` is gitignored) — BigQuery is queried live instead of storing static exports, and the one CSV export used locally (for the Python notebook) is small enough to regenerate on demand rather than version-control.
- No credentials, API keys, or `.env` files are required anywhere in this project, since BigQuery's public dataset and sandbox tier need no authentication beyond a standard Google sign-in.

---

## Tech Stack

- **SQL:** BigQuery (GoogleSQL dialect) — CTEs, window-style aggregation via `MAX(CASE...)`, `UNNEST` for nested/repeated fields, date parsing/formatting
- **Python:** pandas (data cleaning), scipy (chi-square statistical test)
- **Visualization:** Looker Studio (Google Data Studio)
- **Version control:** Git / GitHub
