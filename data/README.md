# data/

This folder is intentionally empty in the repository because local data exports are excluded through `.gitignore`.

The only local data file required by this project is:

```text
data/device_funnel.csv
```

It is used by:

```text
notebooks/device_conversion_analysis.ipynb
```

## Regenerating `device_funnel.csv`

1. Open BigQuery.
2. Run:

```text
sql/05_device_funnel_export.sql
```

3. Download the query result as CSV.
4. Save the file in this folder as:

```text
device_funnel.csv
```

The SQL export is already restricted to:

```text
viewed_item = 1
```

and:

```text
device_category IN ('desktop', 'mobile')
```

so the CSV contains only the desktop/mobile funnel records required for the device-conversion analysis.

The expected export contains approximately:

```text
61,133 rows
```

The Python notebook then compares purchase conversion between desktop and mobile users and performs a chi-square test of independence.

All other analysis in this project queries the BigQuery public GA4 dataset directly and does not require a local data file.
