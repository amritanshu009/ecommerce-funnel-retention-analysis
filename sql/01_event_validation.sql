-- =====================================================================
-- 01. Event Vocabulary Validation
-- =====================================================================
-- Purpose: Before building any funnel, confirm which GA4 event names
-- actually exist in this dataset and how often they fire. Assuming an
-- event name (e.g. "add_to_cart") without checking is a common source
-- of silently broken funnels.
--
-- Finding: add_to_cart (4 events) fires far less often than
-- begin_checkout (127 events) across a single day of data — this led
-- to excluding add_to_cart as a funnel stage (see 02_purchase_funnel.sql)
-- =====================================================================

SELECT
  event_name,
  COUNT(*) AS event_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20201101`
GROUP BY event_name
ORDER BY event_count DESC;


-- Confirm the full date range available before running any multi-day analysis
SELECT
  MIN(event_date) AS earliest_date,
  MAX(event_date) AS latest_date,
  COUNT(DISTINCT event_date) AS days_available
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;
