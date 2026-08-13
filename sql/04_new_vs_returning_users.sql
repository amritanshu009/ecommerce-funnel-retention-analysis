-- =====================================================================
-- 04. New vs. Returning Users by Month
-- =====================================================================
-- Purpose: Measure what share of each month's active users are
-- first-time visitors vs. users who had already visited in a prior month.
--
-- Important caveat (do not misread this): November will always show
-- 0 returning users, because November is the first month in this
-- 92-day dataset — no user could possibly have a "first seen" date
-- before the dataset begins. This is a structural artifact of the data
-- window, not a real retention signal, and is excluded when computing
-- the returning-user rate KPI (see PRODUCT_MEMO.md, Finding 3).
--
-- Result:
--   Nov 2020: 79,421 new / 0 returning       (structural, see above)
--   Dec 2020: 99,664 new / 4,651 returning    (~4.46% returning)
--   Jan 2021: 91,069 new / 3,721 returning    (~3.93% returning)
--   -> ~4.2% average returning rate across the two valid months
-- =====================================================================

WITH first_seen AS (
  SELECT
    user_pseudo_id,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS first_date
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
),
monthly_activity AS (
  SELECT DISTINCT
    user_pseudo_id,
    SUBSTR(event_date, 1, 6) AS year_month_raw
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
)
SELECT
  FORMAT_DATE('%b %Y', PARSE_DATE('%Y%m', ma.year_month_raw)) AS month_label,
  ma.year_month_raw,
  COUNT(DISTINCT CASE
    WHEN SUBSTR(FORMAT_DATE('%Y%m%d', fs.first_date), 1, 6) = ma.year_month_raw
    THEN ma.user_pseudo_id END) AS new_users,
  COUNT(DISTINCT CASE
    WHEN SUBSTR(FORMAT_DATE('%Y%m%d', fs.first_date), 1, 6) != ma.year_month_raw
    THEN ma.user_pseudo_id END) AS returning_users
FROM monthly_activity ma
JOIN first_seen fs ON ma.user_pseudo_id = fs.user_pseudo_id
GROUP BY ma.year_month_raw
ORDER BY ma.year_month_raw;
