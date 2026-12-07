# Project overview
This project finds out whether late deliveries are hurting customer satisfaction on the Olist marketplace, and which regions and sellers to fix first. Version 2 then asks which customers come back and how to keep more of them.
Olist is a Brazilian marketplace that connects small sellers to large online stores. Its public dataset holds about 100,000 orders from 2016 to 2018 across 9 linked tables (approximate figures; confirm on Kaggle).
Decision supported: where the operations and CRM teams should spend effort next quarter: which states and sellers need delivery fixes, and which customer segments to target for repeat purchases.
Portfolio purpose: show SQL, Python, analysis and a dashboard working together end to end on one business problem.

# Business questions
The headline question for v1: how much do late deliveries lower review scores, and where should Olist fix delivery first?
## sales and delivery
1.	How have revenue, orders and average order value changed month by month?
2.	Which product categories and states drive most revenue?
3.	What share of orders arrive after the estimated delivery date, and how does that vary by state and seller?
4.	Do late orders get lower review scores than on-time orders, and is the difference statistically significant?
5.	Which sellers have both high volume and a high late-delivery rate?

## Metric definitions
Every number in the dashboard and write-up uses these definitions. Change them here first if they change.

## Metric definitions

Every number in the dashboard and write-up uses these definitions.

| Metric | Definition | Notes |
|---|---|---|
| Order | One row in `orders` with status `delivered` | Cancelled and unavailable orders are excluded from sales and delivery metrics |
| Revenue (BRL) | Sum of item `price` per order, excluding `freight_value` | Freight reported separately; no product cost, so no margin |
| Average order value | Revenue ÷ number of orders | |
| Late order | `order_delivered_customer_date` after `order_estimated_delivery_date` | Compared by date, not timestamp |
| Late-delivery rate | Late orders ÷ delivered orders with both dates present | |
| Delivery days | Days from `order_purchase_timestamp` to `order_delivered_customer_date` | |
| Review score | 1–5 score in `order_reviews`; one review per order | Duplicate reviews: keep the latest |
| Customer | One `customer_unique_id` | `customer_id` changes with every order, so never count customers with it |


## Scope

v1 is finished and published before v2 starts; v2 adds files and dashboard pages without changing v1 work.

| | v1: sales and delivery | v2: customer health |
|---|---|---|
| Questions | 1–5 | 6–10 |
| SQL | Schema for all 9 tables, load scripts, `vw_monthly_sales`, `vw_delivery_performance`, `vw_seller_performance` | `vw_customer_rfm`, `vw_cohort_retention` |
| Python | Cleaning notebook; delivery-vs-review analysis with a significance test | RFM scoring, k-means segmentation, cohort heatmap |
| Dashboard | Executive overview + Operations pages | Customer page |

**Out of scope for both versions:** margin and profit analysis, demand forecasting, live data refresh, and review-text sentiment analysis.