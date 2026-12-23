-- drop first so new columns can be added anywhere (items depends on orders, so drop it first)
drop view if exists vw_order_items;
drop view if exists vw_orders;

create or replace view vw_orders as (
with latest_review as (
select 
order_id,
review_score,
review_answer_timestamp,
row_number() over (partition by order_id order by review_answer_timestamp desc, review_creation_date desc) as rn
from order_reviews
)

,main as (
select
a.order_id,
a.customer_id,  --new customer id created when same customer purchase
b.customer_unique_id,
a.order_purchase_timestamp,
date_trunc('month',a.order_purchase_timestamp):: date as purchase_mth,
b.customer_state, 
b.customer_city,
a.order_delivered_customer_date,
-- a.order_status,
a.order_estimated_delivery_date,
c.review_score,
c.review_answer_timestamp,

--derived
a.order_delivered_customer_date::date - a.order_purchase_timestamp::date as delivery_days,
case 
when a.order_delivered_customer_date is null then null
when a.order_delivered_customer_date::date> a.order_estimated_delivery_date::date then 1 
else 0 end as is_late,
a.order_delivered_customer_date::date - a.order_estimated_delivery_date::date as late_days,
-- 1 = the (latest) review was answered before the parcel arrived; null if no review or no delivery date
case
when c.review_answer_timestamp is null or a.order_delivered_customer_date is null then null
when c.review_answer_timestamp::date < a.order_delivered_customer_date::date then 1
else 0 end as reviewed_before_delivery
from orders a
left join customers b on a.customer_id=b.customer_id
left join latest_review c on a.order_id=c.order_id and c.rn=1
where order_purchase_timestamp>='2017-02-01'
and order_purchase_timestamp<'2018-09-01'
and order_status='delivered'
)

select
*,
case 
when late_days <=0 then 'On time'
when late_days between 1 and 2 then '1-2'
when late_days between 3 and 5 then '3-5'
when late_days between 6 and 10 then '6-10'
when late_days >10 then '>10'
end as late_bucket,
case 
when late_days <=0 then '0'
when late_days between 1 and 2 then '1'
when late_days between 3 and 5 then '2'
when late_days between 6 and 10 then '3'
when late_days >10 then '4'
end as late_bucket_order,
-- plain date (no time) so a daily Date table in Power BI can link to it
order_purchase_timestamp::date as purchase_date
from main
)
;

create or replace view vw_order_items as (
select
a.order_id,
a.order_item_id,
a.price,
a.freight_value, 
-- readable names for the dashboard: 'health_beauty' -> 'Health Beauty'
initcap(replace(coalesce(c.product_category_name_english, b.product_category_name,'undefined'), '_', ' ')) as product_category,
a.product_id,
a.seller_id,
d.seller_city,
d.seller_state,
e.is_late
from order_items a
inner join vw_orders e on a.order_id=e.order_id
left join products b on a.product_id=b.product_id 
left join product_category_translation c on b.product_category_name=c.product_category_name
left join sellers d on a.seller_id=d.seller_id

)