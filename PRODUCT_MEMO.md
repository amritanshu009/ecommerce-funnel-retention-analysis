# Product Memo: Ecommerce Funnel & Retention Analysis

**Author:** Amritanshu Shiwanshi
**Date:** July 2026
**Dashboard:** [Live Looker Studio Dashboard](https://datastudio.google.com/reporting/e041eda8-ba27-42f0-966d-4aeb14f21274)
**Data source:** Google Analytics 4 — BigQuery public sample dataset (`bigquery-public-data.ga4_obfuscated_sample_ecommerce`), Google Merchandise Store, Nov 2020–Jan 2021 (92 days)

---

## 1. Business Problem

The Google Merchandise Store has a working purchase funnel and an active user base, but no visibility into *where* users drop off, *whether* conversion is stable over time, and *whether* the business is retaining customers or relying entirely on new-visitor acquisition. This analysis answers three concrete questions a growth or product team would ask:

1. Where in the funnel (view → checkout → payment → purchase) are we losing the most users?
2. Is our conversion rate stable, or does it swing with seasonality — and if so, by how much?
3. How much of our traffic is repeat business vs. one-time visitors, and does device type meaningfully affect conversion?

---

## 2. Key Findings

### Finding 1 — The biggest leak is discovery-to-checkout, not checkout itself
| Stage | Users | % of Stage 1 | Step-over-step conversion |
|---|---|---|---|
| Viewed item | 61,252 | 100% | — |
| Began checkout | 9,715 | 15.9% | 15.9% |
| Added payment info | 5,751 | 9.4% | 59.2% |
| Purchased | 4,419 | 7.2% | 76.8% |

Only 15.9% of users who view a product ever start checkout — this is the largest single drop in the funnel by far. Once a user reaches checkout, they complete it at a strong rate (76.8% of payment-info entrants go on to purchase). **Recommendation:** prioritize product page and cart-entry UX investment over checkout-flow optimization — the checkout flow itself is not the bottleneck.

### Finding 2 — Conversion is seasonal, not stable, and drops sharply after December
| Month | Conversion Rate |
|---|---|
| Nov 2020 | 7.15% |
| Dec 2020 | 8.62% |
| Jan 2021 | 5.45% |

Conversion peaks in December and falls ~37% (relative) by January. Any single blended conversion number (e.g., a flat "7.2% average") would be misleading if used for forecasting or budget planning outside this window. **Recommendation:** marketing spend and inventory planning should weight December disproportionately; January needs a dedicated re-engagement push to counter the seasonal drop, rather than assuming flat demand.

### Finding 3 — This business is acquisition-heavy; repeat customers are a small share of traffic
Excluding November (the dataset's first month, where a 0% returning rate is a structural artifact, not a finding), returning users made up **~4.2%** of monthly active users across December and January. **Recommendation:** retention/lifecycle marketing appears underinvested relative to acquisition spend — worth testing whether a modest shift toward retention (email re-engagement, loyalty incentives) improves long-term revenue per user more efficiently than incremental acquisition spend.

### Finding 4 — Device type has a real but small effect on conversion; not a priority lever
| Device | Conversion Rate |
|---|---|
| Mobile | 7.52% |
| Desktop | 6.95% |

A chi-square test of independence confirms this difference is unlikely to be random (p = 0.028), but the effect size is small (0.57 percentage points) relative to the seasonal swing (Finding 2) and the funnel leak (Finding 1). **Recommendation:** do not prioritize a device-specific redesign based on this alone; monitor it, but treat Findings 1 and 2 as the higher-leverage opportunities. No tablet traffic was present in the funnel-entrant population in this sample.

---

## 3. How This Was Validated

- **Event vocabulary was profiled before building any funnel** — event names and counts were checked directly against the raw data rather than assumed, which surfaced that `add_to_cart` (4 events) fires less often than `begin_checkout` (127 events) in this dataset — a known instrumentation quirk, not a data error. The funnel was built starting at `view_item` → `begin_checkout` rather than including `add_to_cart` as a stage, to avoid a structurally broken funnel.
- **Funnel counts distinct users, not raw events**, to avoid a small number of highly active users distorting the drop-off rates.
- **The overall 7.2% conversion rate was checked against typical ecommerce benchmarks (~2–3%)** and found unusually high — this led directly to the monthly breakdown (Finding 2), which explained the gap as holiday-period concentration in the sample window, rather than reporting the aggregate number uncritically.
- **The device conversion difference was tested for statistical significance (chi-square)**, not just eyeballed from percentages, and the result was explicitly checked for practical significance given the large sample size (50,280 users) before being treated as actionable.

---

## 4. Trade-offs Considered

- **Funnel is user-level, not strict session-sequence.** A user is counted as reaching a stage if they did so *at any point* in the 92-day window, not necessarily in one continuous session in the correct order. A fully rigorous version would sequence events by `ga_session_id` and `event_timestamp` within a session — meaningfully more complex SQL, deferred given project scope.
- **`add_to_cart` was excluded as a funnel stage** rather than "corrected," since the underlying data genuinely shows more checkouts than cart-adds (likely due to buy-now paths bypassing a distinct cart-add event). Documenting this openly was judged more valuable than silently building a funnel that appears clean but misrepresents the entry point.
- **Device comparison covers only desktop and mobile** — no tablet users appeared in the funnel-entrant population in this sample; this is stated rather than implied to be a complete device breakdown.
- **The returning-user KPI explicitly excludes the dataset's first month (November)**, since a 0% returning rate in the first month of any dataset is guaranteed by definition, not a business signal.

---

## 5. Next Steps (With Another Month)

1. Build a strict session-sequenced funnel using `ga_session_id` and event ordering, to distinguish "reached checkout eventually" from "reached checkout in the same session as the product view."
2. Run a real (or properly simulated and clearly labeled) A/B test on a specific discovery-stage intervention — e.g., testing a simplified product page or an earlier checkout prompt — since Finding 1 identifies *where* the leak is but not *why*.
3. Segment the seasonal conversion analysis by traffic source and campaign, to see whether the December peak is organic or paid-acquisition driven, which changes the budget recommendation in Finding 2.
4. Build a cohort retention curve (week-over-week, not just monthly new-vs-returning) to understand how quickly new users churn, not just what share return in a given month.
5. Extend the device analysis with country/geo segmentation to check whether the small device effect (Finding 4) is consistent globally or concentrated in specific markets.
