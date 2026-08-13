# data/

This folder is intentionally empty in the repository (see `.gitignore`) — raw data
exports are not committed, to keep the repo lightweight and avoid pushing large files.

To regenerate `device_funnel.csv` (needed by `notebooks/device_conversion_analysis.ipynb`):

1. Run `sql/05_device_funnel_export.sql` in BigQuery.
2. Download the results as CSV.
3. Save it here as `data/device_funnel.csv`.

All other analysis in this project queries BigQuery directly and does not require a local data file.
