# Olist Marketplace: one-page summary (v1)

**Question:** Do late deliveries hurt customer satisfaction, and where should Olist fix delivery first?
**Data:** 95,461 delivered orders from Brazil's Olist marketplace, purchased Feb 2017 – Aug 2018 (BRL 13.07M revenue, 92,416 customers).
**Prepared for:** Head of Operations.

## The answer

**Yes. Late orders score 2 stars lower on average, and most of the damage happens while the customer is still waiting.**

| | On time | Late |
|---|---|---|
| Share of orders | 93.2% | **6.8%** (6,509 orders) |
| Average review score | 4.29 | **2.27** |
| 1–2 star reviews | 9% | **62%** |

- **The gap is real and large:** statistically significant (p < 0.001) with a large effect size, and it appears in all 21 states tested.
- **Most bad reviews are written before the parcel arrives:** 64% of reviewed late orders were reviewed while the customer was still waiting. Using only reviews made after delivery, the gap shrinks from 2.0 to 0.6 stars.
- **Even small delays hurt:** 1–2 days late nearly triples the share of 1–2 star reviews; by 6+ days late, about 77% of reviews are 1–2 stars.
- **The worst period was a carrier problem:** the late rate hit 19% in March 2018. Sellers shipped on time, but carrier time rose from 7 to 10–11 days, worst in RJ (34% late).
- **A short list of sellers drives a large share:** 86 sellers with 100+ orders and an above-average late rate account for 38% of all late orders.

## What to do

1. **Act before the promised date passes.** Send proactive updates on orders that are running late, because that is when customers write their reviews.
2. **Prevent small delays first.** Keeping orders within the estimate, or a day or two of it, protects most of the score.
3. **Work through the seller action list,** starting with the sellers with the most late orders, and check carrier time before contacting a seller.
4. **Monitor carrier time weekly by state.** It would have flagged the March 2018 spike about two weeks before it peaked.

*These are suggested actions: the data shows where and when the damage happens, not whether these steps work. A small A/B test of proactive updates would confirm the effect.*

## How it was done

SQL (PostgreSQL) views with 19 automated data tests; Python (pandas, SciPy) for the statistical tests and effect sizes; Power BI for a three-page dashboard. Every number here is reproducible from the repository.

## Limitations

The analysis shows association, not proof of cause; "late" includes carrier delays; reviews come only from customers who chose to leave one; the data covers 2017–2018 only.

**More detail:** [README](../README.md) · [Dashboard (PDF)](../dashboard/Olist%20dashboard%20-%20executive%20and%20operation%20overview.pdf) · [Analysis notebook](../notebooks/02_delivery_vs_reviews.ipynb) · [Data quality log](data_quality_log.md)
