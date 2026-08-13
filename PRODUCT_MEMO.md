# Product Memo: Ecommerce Funnel & Retention Analysis

**Author:** Amritanshu Shiwanshi
**Date:** July 2026
**Dashboard:** [Live Looker Studio Dashboard](https://datastudio.google.com/reporting/e041eda8-ba27-42f0-966d-4aeb14f21274)
**Data source:** Google Analytics 4 — BigQuery public sample dataset (`bigquery-public-data.ga4_obfuscated_sample_ecommerce`), Google Merchandise Store, Nov 2020–Jan 2021 (92 days)

---

## 1. Business Problem

The Google Merchandise Store has an active ecommerce funnel, but aggregate metrics alone do not show *where* users drop off, *whether* conversion remains stable over time, or *how much* observed activity comes from returning users. This analysis addresses three questions relevant to a product or growth team:

1. Where in the funnel (view → checkout → payment → purchase) are we losing the most users?
2. How much does conversion vary across the observed months?
3. What share of observed users return in later months, and does device type meaningfully relate to purchase conversion?

---

## 2. Key Findings

### Finding 1 — The biggest leak is product view to checkout

| Stage              |  Users | % of Stage 1 | Step-over-step conversion |
| ------------------ | -----: | -----------: | ------------------------: |
| Viewed item        | 61,252 |         100% |                         — |
| Began checkout     |  9,715 |        15.9% |                     15.9% |
| Added payment info |  5,751 |         9.4% |                     59.2% |
| Purchased          |  4,419 |         7.2% |                     76.8% |

Only 15.9% of users who view a product ever start checkout, making the product-view-to-checkout transition the largest observed drop in the funnel. Among users who reach the payment-info stage, 76.8% go on to purchase.

**Recommendation:** prioritize investigation of the product-view-to-checkout transition before optimizing the final payment stage, since the largest observed drop occurs earlier in the funnel. Product-page UX, purchase intent, pricing, navigation, and checkout-entry friction are possible areas for further investigation, but this analysis identifies *where* the drop occurs rather than its cause.

### Finding 2 — Conversion varies materially by month and drops sharply after December

| Month    | Conversion Rate |
| -------- | --------------: |
| Nov 2020 |           7.15% |
| Dec 2020 |           8.62% |
| Jan 2021 |           5.45% |

Conversion peaks at 8.62% in December and falls to 5.45% in January, a relative decline of about 37%. The three-month observation window is too short to establish a recurring seasonal pattern, but it clearly shows that conversion was not stable during the period.

A single blended conversion rate would therefore hide meaningful month-to-month variation.

**Recommendation:** avoid relying only on one aggregate conversion rate for planning. Investigate traffic source, campaign mix, user mix, promotions, and other factors that may explain the December peak and January decline before making budget or forecasting decisions.

### Finding 3 — Returning users represent a small share of observed monthly activity

Excluding November, which is the first month available in the dataset and therefore cannot identify users who may have visited before the observation window, returning users represented approximately **4.2%** of monthly active users across December and January.

This indicates that most observed users in those months were classified as new within the available dataset window.

**Recommendation:** investigate whether lifecycle and retention initiatives such as re-engagement messaging, loyalty incentives, or repeat-purchase campaigns can increase return behavior. The current analysis identifies a low observed returning-user share, but it does not contain marketing-spend data and therefore cannot determine whether retention is currently underfunded relative to acquisition.

### Finding 4 — Device type has a statistically significant but small relationship with conversion

| Device  | Conversion Rate |
| ------- | --------------: |
| Mobile  |           7.42% |
| Desktop |           6.95% |

A chi-square test of independence found a statistically significant association between device category and purchase outcome for the desktop/mobile funnel sample (**p = 0.0306**).

However, the observed conversion-rate difference is only **0.47 percentage points**.

**Recommendation:** treat device type as a secondary optimization signal rather than a primary lever. Although mobile users converted slightly better and the difference is statistically significant at the 5% level, the practical difference is modest compared with the much larger funnel drop-off and month-to-month conversion variation.

---

## 3. How This Was Validated

* **Event vocabulary was checked before building the funnel.** Event names and counts were inspected directly from the raw GA4 data rather than assumed. In the initial validation-day sample (`2020-11-01`), `add_to_cart` appeared far less frequently than `begin_checkout`. Because this produced an unsuitable stage ordering for the intended funnel, the analysis used `view_item` → `begin_checkout` → `add_payment_info` → `purchase` rather than forcing `add_to_cart` into the funnel.

* **The available observation period was verified before analysis.** The public dataset contained 92 days of data, from November 1, 2020 through January 31, 2021.

* **Funnel counts use distinct users rather than raw event counts.** Each `user_pseudo_id` receives a binary flag indicating whether the user reached each funnel stage at least once during the observation window. This prevents users who repeat the same event many times from disproportionately affecting funnel counts.

* **The aggregate conversion result was broken down by month rather than interpreted in isolation.** Monthly conversion was 7.15% in November, 8.62% in December, and 5.45% in January, showing substantial variation across the observation window.

* **The device conversion difference was statistically tested rather than compared only visually.** A chi-square test of independence was run on the desktop/mobile funnel sample, covering **61,133 user-device funnel records**. The result was statistically significant (`p = 0.0306`), while the 0.47 percentage-point difference was separately evaluated for practical significance.

---

## 4. Trade-offs Considered

* **The funnel is user-level rather than strict session-sequence.** A user is counted as reaching a stage if they performed that event at any point during the 92-day observation window. The analysis does not require all stages to occur in one continuous session or verify their exact timestamp order. A more rigorous version would sequence events using `ga_session_id` and `event_timestamp`.

* **`add_to_cart` was excluded as a funnel stage rather than artificially corrected.** The event validation showed an unexpected relationship between cart-add and checkout events in the inspected data. Possible explanations include user flows that bypass a distinct cart-add event or tracking differences, but the underlying cause was not established. Excluding the stage was therefore more defensible than presenting a funnel sequence that the observed events did not support.

* **Device comparison is limited to desktop and mobile.** The Python analysis intentionally uses these two categories for a focused two-group conversion comparison, so the result should not be interpreted as a complete analysis of every device category present in the source data.

* **The returning-user KPI excludes November.** November is the first month in the available dataset. Without data from October or earlier, users observed in November cannot be reliably classified as returning from a prior month. Therefore, November's 0 returning-user count is treated as an observation-window limitation rather than a business finding.

* **The three-month period is too short to establish seasonality.** The analysis supports a finding of month-to-month conversion variation, but additional years or repeated annual periods would be required to demonstrate a recurring seasonal pattern.

---

## 5. Next Steps

1. **Build a strict session-sequenced funnel** using `ga_session_id`, `event_timestamp`, and event ordering to distinguish users who eventually reach a stage from users who progress through the funnel within the same session.

2. **Investigate the product-view-to-checkout drop-off** by segmenting users by product category, traffic source, campaign, geography, and other available dimensions to identify where the largest differences occur.

3. **Run an A/B test on a specific early-funnel intervention**, such as a simplified product-page layout or clearer checkout call-to-action. The current analysis identifies where the largest drop occurs but cannot establish why it occurs.

4. **Segment monthly conversion by traffic source and campaign** to determine whether the December peak and January decline are associated with changes in acquisition mix, promotions, or user behavior.

5. **Build a cohort retention analysis** using weekly or monthly cohorts to measure how many newly observed users return after their first period, rather than relying only on monthly new-vs-returning counts.

6. **Extend the device analysis with additional segmentation**, such as country or traffic source, to determine whether the small mobile-desktop conversion difference is consistent across user groups.
