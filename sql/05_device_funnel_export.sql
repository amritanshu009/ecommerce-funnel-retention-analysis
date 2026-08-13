-- =====================================================================
-- 05. Device-Level Funnel Export (for Python statistical analysis)
-- =====================================================================
-- Purpose: Export one row per (user, device) with view/purchase flags,
-- to test in Python whether conversion rate differs significantly by
-- device category (see notebooks/device_conversion_analysis.ipynb).
--
-- This query's output was downloaded as a CSV and analyzed with a
-- chi-square test of independence, restricted to users who actually
-- viewed a product (viewed_item = 1) — testing users who never entered
-- the funnel at all would dilute the comparison.
-- =====================================================================

WITH device_funnel AS (
  SELECT
    device.category AS device_category,
    user_pseudo_id,
    MAX(CASE WHEN event_name = 'view_item' THEN 1 ELSE 0 END) AS viewed_item,
    MAX(CASE WHEN event_name = 'purchase' THEN 1 ELSE 0 END) AS purchased
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY device_category, user_pseudo_id
)

SELECT *
FROM device_funnel
WHERE viewed_item = 1
  AND device_category IN ('desktop', 'mobile');
