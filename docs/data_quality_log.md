# Data quality log

Every data issue found in the Olist dataset, how big it is, what it affects, and the decision taken.
Decisions are applied once (mostly in `sql/08_views.sql`) and checked by `sql/09_tests.sql`.

**Reporting scope:** delivered orders purchased Feb 2017 – Aug 2018.
**Last updated:** 23 Dec 2026

## Findings

| # | Table / column | Finding | Size | Impact | Decision | Where applied |
|---|---|---|---|---|---|---|
| 1 | `orders.order_purchase_timestamp` | Partial months at both ends: Sep–Dec 2016 are sparse, Jan 2017 has no orders on 1–4 Jan, and Sep–Oct 2018 are cut off | 1,149 of 99,441 orders (1,129 before Feb 2017, 20 after Aug 2018); 1,017 of them delivered | Monthly trends would show a false rise and drop | Use complete months only: Feb 2017 – Aug 2018 | `08_views.sql` |
| 2 | `orders.order_approved_at` | No approvals after 3 Sep 2018, although purchases run to 17 Oct 2018 | Last ~6 weeks of data | Confirms the last weeks are incomplete | Supports finding 1 | — |
| 3 | `orders.order_status` | 3% of orders are not delivered (shipped, cancelled, unavailable, invoiced, processing, created, approved) | 2,963 of 99,441 orders | Revenue and delivery metrics would include orders that never arrived | Delivered orders only | `08_views.sql` |
| 4 | `orders.order_delivered_customer_date` | Delivered orders with no customer delivery date | 8 orders | Cannot tell whether they were late | `is_late` = null, so they are excluded from late % | `08_views.sql` |
| 5 | `orders.order_status` | Cancelled orders that have a customer delivery date | 6 orders | Would add to delivery metrics | Excluded by the delivered-only rule | `08_views.sql` |
| 6 | `orders` / `order_items` | Orders with no items: mostly unavailable (603) and cancelled (164); also 2 invoiced and 1 shipped | 775 orders; none delivered | None for delivered orders, so the inner join is safe | Note only; 2 invoiced and 1 shipped with no items is a minor anomaly | — |
| 7 | `order_reviews` | Some orders have more than one review | 547 orders (551 extra review rows; at most 3 reviews per order); 517 in scope | Orders double-counted in review metrics and duplicated in joins | Keep the latest answered review per order | `08_views.sql` |
| 8 | `order_reviews` | Delivered orders with no review | 634 orders | Not part of review metrics | `review_score` = null; excluded from review averages | `08_views.sql` |
| 9 | `order_reviews.review_answer_timestamp` | Reviews answered before the parcel was delivered | 4,341 reviews (in scope, answer date before delivery date): 4,091 late orders, 250 on time. So 64% of the 6,357 reviewed late orders were reviewed before arrival. At order level, using the latest review per order (the rule in `vw_orders`), the count is 4,067 of 6,357 (64.0%); the dashboard measure and the README use this figure | Explains most of the gap: using only reviews answered after delivery, late orders score 0.57 stars lower instead of 2.02 (notebook 02, section 6b) | Keep; reported as an insight. Flag `reviewed_before_delivery` added to `vw_orders` | README, notebook 02, `08_views.sql`, dashboard |
| 10 | `products.product_category_name` | Products with no category (610) and categories with no English translation (13 products) | 1.40% of items, 1.29% of revenue | Category charts | Show English name, else Portuguese, else 'undefined' | `08_views.sql` |
| 11 | `order_items.seller_id` | Orders with items from several sellers | 1,268 of 95,461 orders in scope (1.3%) | A late order counts against each seller in it | Count it against every seller in the order | `07_q5_seller_action_list.sql`, `vw_order_items` |
| 12 | `order_reviews.review_creation_date` | Despite its name, this is when the survey was sent, not when the review was written | All reviews | Using it as the review date would be misleading | Use `review_answer_timestamp` for answer timing | `06_q4`, `08_views.sql` |

## Checks that passed (no issue found)

| Check | Result |
|---|---|
| Approval before purchase | 0 orders |
| Delivery before purchase | 0 orders |
| Missing estimated delivery date | 0 orders |
| Review score outside 1–5 | 0 (range 1 to 5; notebook 01, section 6) |
| Price missing or ≤ 0 | 0 (price range BRL 0.85 to 6,735; notebook 01, section 6) |
| Orders with no customer state | 0 |

## Findings from notebook `01_validation_eda.ipynb` (14–15 Dec)

| # | Table / column | Finding | Size | Impact | Decision | Where applied |
|---|---|---|---|---|---|---|
| 13 | `vw_orders.late_days` | Deliveries usually arrive well before the estimated date | Median 12 days early (mean 11.7) | The late rate (6.8%) is low partly because the estimates are generous | Report as an insight; use the median | README |
| 14 | `vw_orders.delivery_days` | Long tail of delivery times | 289 orders over 60 days (0.3%); maximum 210 days | Real delays; they raise the average | Kept; report medians alongside averages | — |
| 15 | `vw_orders.order_delivered_customer_date` | 28 orders over 60 days all recorded as delivered on 19 Sep 2017 (8 of the 10 longest deliveries, between 14:00 and 17:15, to different states). Largest cluster of any date; the next highest is 10. May be a backlog delivered at once or a bulk status update | 28 orders | Negligible: about +0.05 days on the average delivery time; late rate unchanged (late either way) | Kept as recorded. **Open question for operations:** confirm the actual delivery dates | — |
| 16 | `vw_orders.order_estimated_delivery_date` | Estimated dates 3–5 months after purchase, while the delivery itself was normal | 28 orders arrived 60+ days early; most extreme 147 days | Pulls the mean of `late_days` down | Kept; use the median | — |
| 17 | `vw_order_items.price` | Very expensive items, up to BRL 6,735 (computers, appliances, art, instruments, consoles) | Top 10 checked | None; plausible | Kept | — |
| 18 | `vw_order_items.freight_value` | Items with zero freight | 381 items (0.3%) | None; likely free-shipping promotions | Kept | — |
| 19 | `vw_orders.late_bucket` | The ">10 days" bucket spans 11 to 188 days | Late orders | Hides the most serious delays | To consider: split into 11–30 and >30 days | `08_views.sql` |
| 20 | `vw_order_items.product_category` | Category names in snake_case (e.g. `bed_bath_table`) | All categories | Hard to read on the dashboard | Done (23 Dec): underscores replaced and words capitalised in `vw_order_items` (e.g. Health Beauty) | `08_views.sql` |
| 21 | `customer_city` | Top 20 cities checked: consistent lowercase, no accents, no near-duplicates | Top 20 cities | None | No action | — |
| 22 | `vw_orders.delivery_days` | One order delivered on the day of purchase | 1 order | None | Kept (plausible local delivery) | — |

## Finding from `sql/10_late_spike_investigation.sql` (23 Dec)

| # | Table / column | Finding | Size | Impact | Decision | Where applied |
|---|---|---|---|---|---|---|
| 23 | `vw_orders.is_late` by purchase month | Late rate jumps to 14.1% for orders bought in Feb 2018 and 19.0% in Mar 2018 (normal months: 3–7%). Order volume was flat (about 1,500–1,850 a week, the same as January), and sellers handed parcels to the carrier as fast as usual (median 2–3 days; 89% of March's late orders left the seller on time). The extra time was on the carrier side: median carrier time rose from 7 to 10–11 days, while the median promised time fell to 22 days in March. It started with orders bought around Carnival (12–18 Feb), peaked for orders bought 26 Feb – 18 Mar (33% late outside SP, 15% in SP), and was back to normal by mid-April. Worst outside SP: RJ 34% (normally 5%), BA 26%, SC 22% | 2,254 late orders in Feb–Mar 2018 | Explains the spike on the Late % by month chart; these two months hold 35% of all late orders in the 19-month scope | Kept: real delays, not a data error. Reported as an insight. A national postal strike on 11–13 Mar 2018 falls inside the peak, but the rise began about three weeks earlier, so it can only be part of the cause. **Open question for operations:** which carriers and routes were delayed (the dataset does not name the carrier) | README, dashboard |

## Data limitations (for the README)

- No product cost in the data, so margin and profit cannot be calculated.
- Data is from Brazil, 2016–2018; results illustrate the method rather than current behaviour.
- Partial months are excluded, so all figures cover Feb 2017 – Aug 2018 only.
- About 1% of revenue has no product category.
- 28 orders recorded as delivered on 19 Sep 2017 after 60+ days need confirmation from operations; their effect on the results is negligible.
- Delivery estimates are generous (orders arrive about 12 days early at the median), so "on time" does not necessarily mean fast.
