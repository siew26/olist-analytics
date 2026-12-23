# Olist Marketplace: Delivery Performance and Customer Satisfaction

**Do late deliveries hurt customer satisfaction on the Olist marketplace, and where should Olist fix delivery first?**

End-to-end analysis with **SQL (PostgreSQL)**, **Python (pandas, SciPy, pingouin)** and **Power BI**: from raw data to tested views, a statistical analysis and a three-page dashboard.

**Status:** v1 (sales and delivery) complete. v2 (customer health: RFM, cohorts) starts January 2027.

**Short on time?** Read the [one-page summary](docs/summary.md) or open the [dashboard PDF](dashboard/Olist%20dashboard%20-%20executive%20and%20operation%20overview.pdf).

## Project overview

Olist is a Brazilian marketplace that connects small sellers to large online stores. Its public dataset holds 99,441 orders placed between September 2016 and October 2018, across 9 linked tables.

**Decision supported:** where the operations team should spend effort next quarter: which states and sellers need delivery fixes, and when to step in on an order that is running late.

**Analysis scope:** delivered orders purchased from February 2017 to August 2018 (95,461 orders, 92,416 customers, BRL 13.07M revenue). Incomplete months at both ends are excluded (see `docs/data_quality_log.md`, finding 1).

## Key findings

| # | Finding | Evidence |
|---|---|---|
| 1 | **6.82% of orders arrive late:** 6,509 of the 95,453 delivered orders that have a delivery date | `vw_orders`; dashboard, Operation Overview |
| 2 | **Late orders score 2.0 stars lower:** 2.27 vs 4.29 for on-time orders. 62% of late orders get a 1–2 star review, against 9% of on-time orders (6.8 times more likely) | Notebook 02, sections 3 and 5 |
| 3 | **The gap is real and large:** Mann-Whitney U p < 0.001; rank-biserial r = 0.64 and Cohen's d = 1.71 (large effects) | Notebook 02, sections 4 and 5 |
| 4 | **It is not a location effect:** the gap appears in all 21 states with 30+ late orders, from 1.6 to 2.6 stars | Notebook 02, section 6 |
| 5 | **Most of the damage happens while the customer is waiting:** 64% of reviewed late orders (4,067 of 6,357) were reviewed before the parcel arrived. Using only reviews made after delivery, the gap is **0.57 stars, not 2.02**, and 1–2 star reviews are about twice as common (19% vs 9%) | Notebook 02, section 6b |
| 6 | **The damage starts early:** 1–2 days late already nearly triples the low-review rate; by 6+ days late, about 77% of reviews are 1–2 stars | Notebook 02, section 7 |
| 7 | **Revenue is concentrated:** SP, RJ and MG make up 63% of revenue (SP alone 38%); the top 10 categories make up 62%, led by health & beauty (9%) | Dashboard, Executive Overview |
| 8 | **Growth came from more orders, not bigger baskets:** monthly revenue grew from BRL 0.23M (Feb 2017) to about BRL 0.9M a month in 2018, while average order value stayed between BRL 124 and 148 | Dashboard, Executive Overview |
| 9 | **The late-rate spike in early 2018 was a carrier problem:** the late rate hit 14.1% in Feb and 19.0% in Mar 2018 (normally 3–7%). Order volume was flat and sellers shipped on time (89% of March's late orders left the seller on time), but median carrier time rose from 7 to 10–11 days. RJ reached 34% late (normally 5%). It cleared by mid-April. These two months hold 35% of all late orders | `sql/10_late_spike_investigation.sql`; data quality log, finding 23 |

## Dashboard

Three Power BI pages, built on the tested SQL views. All numbers below cover the full period (no filters).

**Executive Overview:** revenue, orders, customers and average order value over time, and where revenue comes from.

![Executive Overview](dashboard/screenshots/01_executive_overview.png)

**Operation Overview:** how often orders are late, how much it costs in review scores, and where.

![Operation Overview](dashboard/screenshots/02_operation_overview.png)

**Seller action list:** sellers with 100+ orders and an above-average late rate, sorted by late orders.

![Seller action list](dashboard/screenshots/03_seller_action_list.png)

## Recommendations

For the Head of Operations:

1. **Prevent small delays first.** Each extra day late in the first week costs reviews, so keeping orders within the estimate, or a day or two of it, protects most of the score.
2. **Act before the estimated date passes.** Most low reviews are written while the customer is still waiting, so proactive updates (or a goodwill gesture) on orders that are running late should go out before the promised date, not after delivery.
3. **Start with the seller action list.** The dashboard lists sellers with 100+ orders and an above-average late rate, sorted by late orders, so the team can contact the sellers with the biggest impact first.
4. **Focus on high-volume states with large gaps,** such as RJ (1,453 late orders, a 2.3-star gap).
5. **Watch carrier time, not only seller time.** The worst month (March 2018) was caused by slower carriers, not slower sellers. A weekly alert on median carrier days by state would have flagged it about two weeks before it peaked, and spreading volume across carriers would reduce the risk.

*These are suggested actions. The data shows when and where the damage happens, not whether these steps work; an A/B test of proactive updates would confirm it.*

## Limitations

- **Association, not proof of cause.** Other factors that affect reviews (such as product quality) are not measured.
- **Late includes carrier delays.** The data can separate seller delays (handover after `shipping_limit_date`) from carrier delays; this is a planned improvement.
- **Reviews are self-selected.** Only customers who chose to leave a review are included (634 delivered orders have none).
- **The size of the gap depends on when the review was written:** 2.0 stars using all reviews, 0.6 stars using only reviews made after delivery (finding 5).
- **Generous delivery estimates.** Orders arrive about 12 days early at the median, so "on time" does not necessarily mean fast.
- **No cost data,** so margin and profit cannot be calculated.
- **28 orders recorded as delivered on 19 Sep 2017** after 60+ days need confirmation from operations; their effect on the results is negligible.
- **Historical data** (Brazil, 2016–2018): the results illustrate the method rather than current behaviour.

Full list with sizes and decisions: `docs/data_quality_log.md`.

## Business questions

The headline question for v1: how much do late deliveries lower review scores, and where should Olist fix delivery first?

### v1: sales and delivery

1. How have revenue, orders and average order value changed month by month?
2. Which product categories and states drive most revenue?
3. What share of orders arrive after the estimated delivery date, and how does that vary by state and seller?
4. Do late orders get lower review scores than on-time orders, and is the difference statistically significant?
5. Which sellers have both high volume and a high late-delivery rate?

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
| SQL | Schema for all 9 tables, load scripts, data checks and Q1–Q5 queries, views `vw_orders` and `vw_order_items`, data tests | `vw_customer_rfm`, `vw_cohort_retention` |
| Python | Validation and exploration notebook; delivery-vs-review analysis with significance tests and effect sizes | RFM scoring, k-means segmentation, cohort heatmap |
| Dashboard | Executive Overview, Operation Overview and Seller action list pages | Customer page |

**Out of scope for both versions:** margin and profit analysis, demand forecasting, live data refresh, and review-text sentiment analysis.

## Project structure

| File | What it does |
|---|---|
| `sql/01_schema.sql` | Creates the 9 tables with keys |
| `sql/02_load.sql` | Loads the Kaggle CSVs (run in psql) and checks row counts |
| `sql/03_q1_revenue_trend.sql` | Data checks + Q1: revenue, orders and AOV by month |
| `sql/04_q2_categories_states.sql` | Data checks + Q2: top categories and states |
| `sql/05_q3_late_delivery_rate.sql` | Data checks + Q3: late-delivery rate overall, by state and by seller |
| `sql/06_q4_late_vs_reviews.sql` | Data checks + Q4: review scores for late vs on-time orders |
| `sql/07_q5_seller_action_list.sql` | Q5: high-volume sellers with above-average late rates |
| `sql/08_views.sql` | Views for Power BI and Python: `vw_orders` (one row per delivered order) and `vw_order_items` (one row per order item); holds every business rule (scope, late flag, latest review, reviewed before delivery) |
| `sql/09_tests.sql` | 19 data tests on the views; every test should show 0 failures |
| `sql/10_late_spike_investigation.sql` | Why the late rate spiked in Feb–Mar 2018: volume, promised days, seller and carrier time, by week and state |
| `notebooks/01_validation_eda.ipynb` | Loads the views in Python, checks types and totals, explores distributions and outliers |
| `notebooks/02_delivery_vs_reviews.ipynb` | Q4 in depth: compares review scores for late and on-time orders, with significance tests, effect sizes, a within-state check, a robustness check and the score by days late |
| `dashboard/Olist dashboard - executive and operation overview.pbix` | Power BI dashboard: Executive Overview, Operation Overview and Seller action list |
| `dashboard/Olist dashboard - executive and operation overview.pdf` | PDF export of the dashboard, for readers without Power BI |
| `dashboard/screenshots/` | One PNG per dashboard page, as shown in this README |
| `docs/summary.md` | One-page summary for a manager: the answer, the evidence and the actions |
| `docs/ERD.pgerd.png` | Entity-relationship diagram |
| `docs/data_quality_log.md` | Every data issue found, its size, and the decision taken |
| `data/README.md` | Where to download the Kaggle CSVs |
| `environment.yml` | Conda environment with the Python packages used |

## How to reproduce

**You need:** PostgreSQL, Anaconda (or Miniconda), and Power BI Desktop (Windows) for the dashboard.

1. **Get the data.** Download the CSVs from [Kaggle: Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and put them in `data/`.
2. **Create the database.** In pgAdmin, create a database called `olist`.
3. **Build the tables.** In pgAdmin's Query Tool, run `sql/01_schema.sql`.
4. **Load the data.** In SQL Shell (psql), connect to `olist`, move to the repo folder with `\cd 'C:/path/to/olist-analytics'` (forward slashes), then run `\i sql/02_load.sql`.
5. **Create the views.** Run `sql/08_views.sql` (`sql/03` to `07` and `10` hold the analysis queries and can be run in any order after the views).
6. **Test the views.** Run `sql/09_tests.sql`. Every test should show 0 failures.
7. **Set up Python.** Run `conda env create -f environment.yml`, then `conda activate olist`.
8. **Run the notebooks.** Open them in VS Code or Jupyter with the `olist` kernel, then Restart and Run All. Each notebook asks for your PostgreSQL password in a pop-up; it is never stored in the code.
9. **Open the dashboard.** Open the `.pbix` file. If the data does not load, go to Transform data → Data source settings, set the server to `127.0.0.1` and the database to `olist`, then Refresh.

**Check:** with no filters, the dashboard should show BRL 13,069,228.77 revenue, 95,461 orders, 92,416 customers, AOV 136.91 and a late rate of 6.82%.
