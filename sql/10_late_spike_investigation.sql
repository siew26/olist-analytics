-- =============================================================
-- 10_late_spike_investigation.sql
-- Why does the late rate jump to 14% in Feb 2018 and 19% in Mar 2018?
--
-- Hypotheses tested:
--   H1 More orders than usual (a demand surge)
--   H2 Promised delivery dates got shorter (tighter estimates)
--   H3 Sellers were slower to hand parcels to the carrier
--   H4 Carriers were slower to deliver after the handover
--   H5 The problem was in some regions only
--
-- Uses vw_orders (08_views.sql) plus orders and order_items for the
-- carrier handover date and the seller's shipping limit date.
-- Run each query separately in pgAdmin (select it, then F5).
-- =============================================================


-- -------------------------------------------------------------
-- Query 1: monthly picture (H1, H2, H3, H4)
-- Medians, because a few very long deliveries would distort averages.
-- -------------------------------------------------------------
select
    v.purchase_mth,
    count(*)                                                    as orders,
    round(avg(v.is_late) * 100, 1)                              as late_pct,
    percentile_cont(0.5) within group (
        order by v.order_estimated_delivery_date::date - v.order_purchase_timestamp::date)
                                                                as median_promised_days,
    percentile_cont(0.5) within group (
        order by o.order_delivered_carrier_date::date - v.order_purchase_timestamp::date)
                                                                as median_seller_days,
    percentile_cont(0.5) within group (
        order by v.order_delivered_customer_date::date - o.order_delivered_carrier_date::date)
                                                                as median_carrier_days
from vw_orders v
join orders o on o.order_id = v.order_id
where v.is_late is not null
group by v.purchase_mth
order by v.purchase_mth;


-- -------------------------------------------------------------
-- Query 2: who caused the late orders? (H3 vs H4)
-- A seller is late if the parcel reached the carrier after the
-- shipping limit date. If the seller was on time but the order was
-- still late, the delay happened with the carrier.
-- -------------------------------------------------------------
with shipping_limit as (
    select order_id, max(shipping_limit_date) as shipping_limit_date
    from order_items
    group by order_id
)
select
    v.purchase_mth,
    count(*)                                                    as late_orders,
    round(100.0 * avg(case when o.order_delivered_carrier_date::date
                               > s.shipping_limit_date::date then 1 else 0 end), 0)
                                                                as pct_seller_handover_late,
    round(100.0 * avg(case when o.order_delivered_carrier_date::date
                               > s.shipping_limit_date::date then 0 else 1 end), 0)
                                                                as pct_seller_on_time
from vw_orders v
join orders o          on o.order_id = v.order_id
join shipping_limit s  on s.order_id = v.order_id
where v.is_late = 1
  and v.purchase_mth between '2017-10-01' and '2018-05-01'
group by v.purchase_mth
order by v.purchase_mth;


-- -------------------------------------------------------------
-- Query 3: week by week, SP vs other states (H5 and timing)
-- -------------------------------------------------------------
select
    date_trunc('week', order_purchase_timestamp)::date          as purchase_week,
    count(*)                                                    as orders,
    round(avg(is_late) filter (where customer_state = 'SP')  * 100, 0) as late_pct_sp,
    round(avg(is_late) filter (where customer_state <> 'SP') * 100, 0) as late_pct_other_states
from vw_orders
where is_late is not null
  and order_purchase_timestamp >= '2018-01-15'
  and order_purchase_timestamp <  '2018-04-16'
group by 1
order by 1;


-- -------------------------------------------------------------
-- Query 4: Feb-Mar 2018 vs normal months, largest states (H5)
-- "Normal" leaves out the two problem periods (Nov-Dec 2017, Feb-Mar 2018).
-- -------------------------------------------------------------
select
    customer_state,
    count(*) filter (where purchase_mth in ('2018-02-01', '2018-03-01'))      as orders_feb_mar,
    round(avg(is_late) filter (where purchase_mth in ('2018-02-01', '2018-03-01')) * 100, 1)
                                                                               as late_pct_feb_mar,
    round(avg(is_late) filter (where purchase_mth not in
          ('2017-11-01', '2017-12-01', '2018-02-01', '2018-03-01')) * 100, 1) as late_pct_normal
from vw_orders
where is_late is not null
group by customer_state
order by orders_feb_mar desc
limit 8;
