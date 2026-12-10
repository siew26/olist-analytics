-- =============================================================
-- Q4: Do late orders get lower review scores?
-- Stakeholder: Head of Operations
-- =============================================================

-- not needed for Q4 (it filters by purchase date, not review date); kept as profiling only
-- --check when review start and end
-- select min(review_creation_date) as min_review_creation_dt,
-- max(review_creation_date) as max_review_creation_dt,
-- min(review_answer_timestamp) as min_review_answer_dt,
-- max(review_answer_timestamp) as max_review_answer_dt
-- from order_reviews
-- ;

-- check review score range (expect 1 and 5)
select
min(review_score),
max(review_score)
from order_reviews
-- 1	5
;
-- orders with more than 1 review
select
order_id,
count(review_score) as cnt
from order_reviews
group by 1
having count(review_score)>1
-- result: (record number of rows)
-- decision: keep one review per order, the most recently answered
;
-- example of an order with several reviews
select * from order_reviews
where order_id='565b0bdb5bfef65df5a23890967586f6'
;
-- delivered orders with no review
select count(*)
from orders a
left join order_reviews b on a.order_id=b.order_id
where b.review_score is null
and a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
--634
-- decision: exclude from Q4 (no score to compare)
;
-- reviews answered before the parcel was delivered
-- (review_creation_date is when the survey was sent; review_answer_timestamp is when the customer answered)
select count(*)
from orders a
inner join order_reviews b on a.order_id=b.order_id
where a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
and a.order_delivered_customer_date::date>b.review_answer_timestamp::date
--4341
;
-- same, split by late vs on time
select
case when a.order_delivered_customer_date::date>a.order_estimated_delivery_date::date then 'late' else 'on time' end as delivery_sts,
count(*) as answered_before_delivery
from orders a
inner join order_reviews b on a.order_id=b.order_id
where a.order_status='delivered'
and a.order_delivered_customer_date is not null
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
and a.order_delivered_customer_date::date>b.review_answer_timestamp::date
group by 1
-- "late"	4091
-- "on time"	250
;

-- =============================================================
-- Q4: late vs on time, one review per order (the latest answered)
-- delivered orders with a delivered date and a review; Feb 2017 - Aug 2018
-- =============================================================
with latest_review as (
select
order_id,
review_score,
row_number() over (partition by order_id order by review_answer_timestamp desc, review_creation_date desc) as rn
from order_reviews
)

, base as (
select
a.order_id,
b.review_score,
case when a.order_delivered_customer_date::date>a.order_estimated_delivery_date::date then 1 else 0 end as late_flag
from orders a
inner join latest_review b on b.order_id=a.order_id and b.rn=1
where a.order_status='delivered'
and a.order_delivered_customer_date is not null
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
)

select
case when late_flag=1 then 'late' else 'on time' end as delivery_sts,
count(distinct order_id) as tot_order,
round(avg(review_score),2) as avg_review_score,
round(100.00*(count(*) filter (where review_score<3))/count(*),2) as pct_low_review,
round(100.00*(count(*) filter (where review_score=3))/count(*),2) as pct_med_review,
round(100.00*(count(*) filter (where review_score>3))/count(*),2) as pct_hi_review
from base
group by 1
order by 1
-- result: re-run and record
-- "late"	6357	2.27	62.39	10.89	26.73
-- "on time"	88462	4.29	9.24	8.07	82.69
;
