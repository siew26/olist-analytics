# Data quality log

Every data issue found in the Olist dataset, how big it is, what it affects, and the decision taken.
Decisions are applied once (mostly in `sql/08_views.sql`) and checked by `sql/09_tests.sql`.

**Reporting scope:** delivered orders purchased Feb 2017 – Aug 2018.
**Last updated:** 11 Dec 2026

## Findings

| # | Table / column | Finding | Size | Impact | Decision | Where applied |
|---|---|---|---|---|---|---|
| 1 | `orders.order_purchase_timestamp` | Partial months at both ends: Sep–Dec 2016 are sparse, Jan 2017 has no orders on 1–4 Jan, and Sep–Oct 2018 are cut off | _(orders excluded: TBC)_ | Monthly trends would show a false rise and drop | Use complete months only: Feb 2017 – Aug 2018 | `08_views.sql` |
| 2 | `orders.order_approved_at` | No approvals after 3 Sep 2018, although purchases run to 17 Oct 2018 | Last ~6 weeks of data | Confirms the last weeks are incomplete | Supports finding 1 | — |
| 3 | `orders.order_status` | 3% of orders are not delivered (shipped, cancelled, unavailable, invoiced, processing, created, approved) | 2,963 of 99,441 orders | Revenue and delivery metrics would include orders that never arrived | Delivered orders only | `08_views.sql` |
| 4 | `orders.order_delivered_customer_date` | Delivered orders with no customer delivery date | 8 orders | Cannot tell whether they were late | `is_late` = null, so they are excluded from late % | `08_views.sql` |
| 5 | `orders.order_status` | Cancelled orders that have a customer delivery date | 6 orders | Would add to delivery metrics | Excluded by the delivered-only rule | `08_views.sql` |
| 6 | `orders` / `order_items` | Orders with no items: mostly unavailable (603) and cancelled (164); also 2 invoiced and 1 shipped | 775 orders; none delivered | None for delivered orders, so the inner join is safe | Note only; 2 invoiced and 1 shipped with no items is a minor anomaly | — |
| 7 | `order_reviews` | Some orders have more than one review | _(TBC: orders with more than 1 review)_ | Orders double-counted in review metrics and duplicated in joins | Keep the latest answered review per order | `08_views.sql` |
| 8 | `order_reviews` | Delivered orders with no review | 634 orders | Not part of review metrics | `review_score` = null; excluded from review averages | `08_views.sql` |
| 9 | `order_reviews.review_answer_timestamp` | Reviews answered before the parcel was delivered | 4,341 reviews _(late vs on time: TBC)_ | Explains part of the low scores for late orders | Keep; reported as an insight | README |
| 10 | `products.product_category_name` | Products with no category (610) and categories with no English translation (13 products) | 1.40% of items, 1.29% of revenue | Category charts | Show English name, else Portuguese, else 'undefined' | `08_views.sql` |
| 11 | `order_items.seller_id` | Orders with items from several sellers | _(TBC: number of orders)_ | A late order counts against each seller in it | Count it against every seller in the order | `07_q5_seller_action_list.sql`, `vw_order_items` |
| 12 | `order_reviews.review_creation_date` | Despite its name, this is when the survey was sent, not when the review was written | All reviews | Using it as the review date would be misleading | Use `review_answer_timestamp` for answer timing | `06_q4`, `08_views.sql` |

## Checks that passed (no issue found)

| Check | Result |
|---|---|
| Approval before purchase | 0 orders |
| Delivery before purchase | 0 orders |
| Missing estimated delivery date | 0 orders |
| Review score outside 1–5 | _(TBC)_ |
| Price missing or ≤ 0 | _(TBC)_ |
| Orders with no customer state | 0 |

## To add on Mon 14 Dec (notebook `01_validation_eda.ipynb`)

| # | Table / column | Finding | Size | Impact | Decision | Where applied |
|---|---|---|---|---|---|---|
| 13 | `vw_orders.delivery_days` | _(outliers, e.g. very long deliveries)_ | | | | |
| 14 | `vw_order_items.price` | _(outliers, e.g. very high prices)_ | | | | |
| 15 | `customer_city` / `seller_city` | _(spelling or accent differences)_ | | | | |
| 16 | `product_category` | _(naming, e.g. underscores)_ | | | | |

## Data limitations (for the README)

- No product cost in the data, so margin and profit cannot be calculated.
- Data is from Brazil, 2016–2018; results illustrate the method rather than current behaviour.
- Partial months are excluded, so all figures cover Feb 2017 – Aug 2018 only.
- About 1% of revenue has no product category.
