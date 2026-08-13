-- =====================================================================
-- 03. Monthly Conversion Trend
-- =====================================================================
-- Purpose: Break the overall view-to-purchase conversion rate down by
-- month to determine whether conversion remained stable throughout the
-- 92-day observation window.
--
-- Finding: conversion varies materially across the three observed
-- months. It rises from 7.15% in November to 8.62% in December, then
-- falls to 5.45% in January. The three-month window is too short to
-- establish a recurring seasonal pattern, so this analysis describes
-- month-to-month variation rather than claiming seasonality.
--
-- Result:
--   Nov 2020   7.15%
--   Dec 2020   8.62%
--   Jan 2021   5.45%
--
-- month_label is formatted for dashboard readability (e.g. "Nov 2020").
-- year_month_raw is retained for correct chronological sorting because
-- month_label is text and would otherwise sort alphabetically.
-- =====================================================================

WITH user_funnel AS (
  SELECT
    user_pseudo_id,
    SUBSTR(event_date, 1, 6) AS year_month_raw,
    MAX(CASE WHEN event_name = 'view_item' THEN 1 ELSE 0 END) AS viewed_item,
    MAX(CASE WHEN event_name = 'purchase' THEN 1 ELSE 0 END) AS purchased
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id, year_month_raw
)
SELECT
  FORMAT_DATE('%b %Y', PARSE_DATE('%Y%m', year_month_raw)) AS month_label,
  year_month_raw,
  SUM(viewed_item) AS viewed_item,
  SUM(purchased) AS purchased,
  ROUND(SAFE_DIVIDE(SUM(purchased), SUM(viewed_item)) * 100, 2) AS conversion_rate_pct
FROM user_funnel
GROUP BY year_month_raw
ORDER BY year_month_raw;
