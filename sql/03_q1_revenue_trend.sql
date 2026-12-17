-- =============================================================
-- Q1: How have revenue, orders and AOV changed month by month?
-- Stakeholder: Commercial Director
-- =============================================================

-- check min / max of orders date
select min(order_purchase_timestamp), max(order_purchase_timestamp) from public.orders
--"2016-09-04 21:15:19"	"2018-10-17 17:30:18"
;
-- check min / max of approval date
select min(order_approved_at), max(order_approved_at) from public.orders
--"2016-09-15 12:16:38"	"2018-09-03 17:40:06"
-- finding: no approvals after 3 Sep 2018 although purchases run to 17 Oct 2018,
--          so the last weeks are incomplete (orders never approved)
;
-- check if any order was approved before it was purchased (expect 0)
select count(*) from public.orders
where order_approved_at < order_purchase_timestamp
-- 0
;
-- check order status, with pct to judge the size
select order_status, count(*),
round(100.00*count(*)/sum(count(*)) over (),2) as pct
from public.orders
group by 1
order by 2 desc
-- "delivered"	96478
-- "shipped"	1107
-- "canceled"	625
-- "unavailable"	609
-- "invoiced"	314
-- "processing"	301
-- "created"	5
-- "approved"	2
-- decision: Q1-Q5 use delivered orders only
;
-- orders with no items (the inner join in Q1 would drop these)
select order_status, count(*) from public.orders a
left join public.order_items b on a.order_id=b.order_id
where b.order_id is null
group by 1
-- "unavailable"	603
-- "canceled"	164
-- "created"	5
-- "invoiced"	2
-- "shipped"	1
-- finding: no delivered orders are missing items, so the inner join is safe;
--          invoiced (2) and shipped (1) with no items is a minor anomaly
;
-- how many days in each month have orders, and how many orders?
select date_trunc('month',order_purchase_timestamp)::date as month,
       count(distinct order_purchase_timestamp::date)     as days_with_orders,
       count(*)                                            as orders
from public.orders
group by 1
order by 1
-- finding: Sep-Dec 2016 are sparse; Jan 2017 has no orders on 1-4 Jan (data restarts 5 Jan);
--          Sep-Oct 2018 are cut off
-- Aug 2018 days with orders: (record after running)
-- decision: monthly trends use complete months only, Feb 2017 - Aug 2018
;
-- check missing or non-positive prices (expect 0 and 0)
select count(*) filter (where price is null) as null_price,
count(*) filter (where price<=0) as non_positive_price
from public.order_items
-- 0	0
;

-- =============================================================
-- Q1: revenue, orders and AOV by month
-- delivered orders only; complete months only (Feb 2017 - Aug 2018); revenue excludes freight
-- =============================================================
with main as (
select
date_trunc('month', a.order_purchase_timestamp)::date as order_month,
count(distinct a.order_id) as total_order,
sum(b.price) as revenue
from public.orders a
inner join public.order_items b on a.order_id=b.order_id
where a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
group by 1
)

select
order_month,
total_order,
revenue,
round(revenue/total_order,2) as aov
from main
order by 1
;
select
count(distinct a.order_id) as total_order,
sum(b.price) as revenue,
sum(b.price)/count(distinct a.order_id) as aov
from public.orders a
inner join public.order_items b on a.order_id=b.order_id
where a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
-- 95461	13069228.77	136.9064724861461749
;
-- reconciliation: should equal the sum of total_order in Q1
select count(*)
from public.orders
where order_status='delivered'
and order_purchase_timestamp>='2017-02-01'
and order_purchase_timestamp<'2018-09-01'
-- 95461
;
