-- high-volume sellers with high late rates
with main as (
select 
seller_id,
count(distinct a.order_id) as tot_delivered_order,
count(distinct a.order_id) filter (where order_delivered_customer_date::date>order_estimated_delivery_date::date) as late_order
from orders a
inner join order_items b on a.order_id=b.order_id
where order_status='delivered'
and order_purchase_timestamp::date>='2017-02-01'
and order_purchase_timestamp::date<'2018-09-01'
and order_delivered_customer_date is not null
group by 1
)

, late_stats as (
select
*,
100.00*late_order/sum(late_order) over() as pct_all_late,
100.00*sum(late_order) over()/sum(tot_delivered_order) over() as overall_late_delivery_rate
from main
)

select a.seller_id,
b.seller_state,
tot_delivered_order,
late_order,
round(100.00*late_order/tot_delivered_order,2) as seller_late_rate,
round(overall_late_delivery_rate,2) as overall_late_rate,
round(pct_all_late,2) as pct_all_late
from late_stats a
inner join sellers b on a.seller_id=b.seller_id
where tot_delivered_order>100
and 100.00*late_order/tot_delivered_order>overall_late_delivery_rate
order by 4 desc
