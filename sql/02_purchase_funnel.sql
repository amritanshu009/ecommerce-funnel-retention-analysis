-- =====================================================================
-- 02. Purchase Funnel (User-Level, Full 92-Day Range)
-- =====================================================================
-- Purpose: Measure how many distinct users reach each stage of the
-- purchase funnel: view_item -> begin_checkout -> add_payment_info -> purchase.
--
-- Design decisions:
-- - Counts DISTINCT USERS per stage, not raw events. A single user can
--   fire many page_view/user_engagement events; counting events instead
--   of users would distort true drop-off rates.
-- - add_to_cart is deliberately excluded as a funnel stage. See
--   01_event_validation.sql: add_to_cart fires far less often than
--   begin_checkout in this dataset, so a funnel that includes it as a
--   required step would be structurally broken (checkout > cart-adds).
-- - This is a "user ever reached this stage" funnel, not a strict
--   same-session sequential funnel. A user counts as reaching
--   begin_checkout if they did so at any point in the 92-day window,
--   not necessarily right after viewing an item in the same session.
--   A stricter version would sequence by ga_session_id + event_timestamp.
--
-- Result (as of this analysis):
--   Viewed item        61,252  (100%)
--   Began checkout       9,715  (15.9%)
--   Added payment info    5,751  (9.4%  | 59.2% of prior stage)
--   Purchased             4,419  (7.2%  | 76.8% of prior stage)
-- =====================================================================

WITH user_funnel AS (
  SELECT
    user_pseudo_id,
    MAX(CASE WHEN event_name = 'view_item' THEN 1 ELSE 0 END) AS viewed_item,
    MAX(CASE WHEN event_name = 'begin_checkout' THEN 1 ELSE 0 END) AS began_checkout,
    MAX(CASE WHEN event_name = 'add_payment_info' THEN 1 ELSE 0 END) AS added_payment_info,
    MAX(CASE WHEN event_name = 'purchase' THEN 1 ELSE 0 END) AS purchased
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT
  SUM(viewed_item)         AS stage1_viewed_item,
  SUM(began_checkout)      AS stage2_began_checkout,
  SUM(added_payment_info)  AS stage3_added_payment,
  SUM(purchased)           AS stage4_purchased
FROM user_funnel;
