-- =============================================================
-- Q3: What share of orders arrive late, by state and by seller?
-- Stakeholder: Head of Operations
-- late = delivered date after estimated date, compared by date (not timestamp)
-- =============================================================

-- check if all orders have a delivered date and an estimated delivery date
select count(*) filter (where order_delivered_customer_date is null and order_status='delivered') as null_delivered_dt,
count(*) filter (where order_estimated_delivery_date is null) as est_delivered_dt
from orders
--8	0
;
-- check the data of those 8 orders without a delivered date
select *
from orders
where order_delivered_customer_date is null
and order_status='delivered'
-- finding: (record what you saw, e.g. whether they have a carrier date)
-- decision: exclude these 8 from late-rate metrics (cannot tell if they were late)
;
-- check whether estimated dates carry a time (expect 0: always midnight)
select count(*) from orders
where order_estimated_delivery_date::time <> '00:00:00'
-- result: (record after running)
-- decision: compare both sides as dates either way
;
-- check which status has a delivered date
select order_status,
count(*)
from orders
where order_delivered_customer_date is not null
group by 1
-- "delivered"	96470
-- "canceled"	6
-- finding: 6 canceled orders have a delivery date; excluded by the status filter
;
-- check any order delivered before purchase (expect 0)
select count(*) from orders
where order_delivered_customer_date<order_purchase_timestamp
--0
;

-- =============================================================
-- Q3 overall: the benchmark for the state and seller rates
-- =============================================================
select
count(*) as tot_delivered_order,
count(*) filter (where order_delivered_customer_date::date>order_estimated_delivery_date::date) as late_order,
round(100.00*count(*) filter (where order_delivered_customer_date::date>order_estimated_delivery_date::date)/count(*),2) as overall_late_rate
from orders
where order_status='delivered'
and order_delivered_customer_date is not null
and order_purchase_timestamp>='2017-02-01'
and order_purchase_timestamp<'2018-09-01'
-- result: (record after running)
;

-- =============================================================
-- Q3a: late delivery rate by customer state (excludes the 8 orders with no delivered date)
-- =============================================================
select
b.customer_state,
count(*) as tot_delivered_order,
count(*) filter (where a.order_delivered_customer_date::date>a.order_estimated_delivery_date::date) as late_order,
round(100.00*count(*) filter (where a.order_delivered_customer_date::date>a.order_estimated_delivery_date::date)/count(*),2) as late_delivery_rate
from orders a
inner join customers b on a.customer_id=b.customer_id
where a.order_delivered_customer_date is not null
and a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
group by 1
order by 4 desc
;

-- =============================================================
-- Q3b: late delivery rate by seller (sellers with more than 30 delivered orders)
-- counts distinct orders, not item rows; a late order counts against every seller in it
-- =============================================================
select
b.seller_id,
count(distinct a.order_id) as tot_delivered_order,
count(distinct a.order_id) filter (where a.order_delivered_customer_date::date>a.order_estimated_delivery_date::date) as late_order,
round(100.00*count(distinct a.order_id) filter (where a.order_delivered_customer_date::date>a.order_estimated_delivery_date::date)/count(distinct a.order_id),2) as late_delivery_rate
from orders a
inner join order_items b on a.order_id=b.order_id
where a.order_delivered_customer_date is not null
and a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
group by 1
having count(distinct a.order_id)>30
order by 4 desc, 2 desc
;
