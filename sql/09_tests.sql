-- =============================================================
-- 09_tests.sql: data tests on the Power BI views
-- Run after 08_views.sql, and again after any change to the views.
--
-- How to read the result: one row per test.
--   failures = 0  -> PASS
--   failures > 0  -> FAIL: run that test's query on its own to see the bad rows
--
-- Tests are on the views (not the raw tables): views have no constraints,
-- so their logic (filters, joins, review dedupe, late flag) can break silently.
-- =============================================================

with

-- ---------- vw_orders: grain and keys ----------
t01 as (  -- order_id unique (one row per order)
    select order_id from vw_orders group by order_id having count(*) > 1
),
t02 as (  -- order_id not null
    select * from vw_orders where order_id is null
),
t03 as (  -- customer_unique_id not null (needed for Total customers)
    select * from vw_orders where customer_unique_id is null
),

-- ---------- vw_orders: allowed values ----------
t04 as (  -- review_score is 1-5 or null
    select * from vw_orders where review_score not between 1 and 5
),
t05 as (  -- is_late is 0, 1 or null
    select * from vw_orders where is_late not in (0, 1)
),

-- ---------- vw_orders: business rules ----------
t06 as (  -- is_late is null exactly when there is no delivered date
    select * from vw_orders
    where (is_late is null) <> (order_delivered_customer_date is null)
),
t07 as (  -- late_bucket matches is_late
    select * from vw_orders
    where (is_late = 1 and (late_bucket is null or late_bucket='On time'))
       or (coalesce(is_late, 0) = 0 and late_bucket <> 'On time')
),
t08 as (  -- no delivery before purchase
    select * from vw_orders
    where order_delivered_customer_date < order_purchase_timestamp
),
t09 as (  -- every order is inside the reporting period
    select * from vw_orders
    where order_purchase_timestamp <  '2017-02-01'
       or order_purchase_timestamp >= '2018-09-01'
),

-- ---------- vw_order_items: grain, keys, values ----------
t10 as (  -- (order_id, order_item_id) unique
    select order_id, order_item_id from vw_order_items
    group by order_id, order_item_id having count(*) > 1
),
t11 as (  -- price present and positive
    select * from vw_order_items where price is null or price <= 0
),
t12 as (  -- seller_id and product_category present
    select * from vw_order_items where seller_id is null or product_category is null
),

-- ---------- relationships between the views ----------
t13 as (  -- every item belongs to an order in vw_orders
    select i.order_id from vw_order_items i
    left join vw_orders o on i.order_id = o.order_id
    where o.order_id is null
),
t14 as (  -- every order in vw_orders has at least one item
    select o.order_id from vw_orders o
    left join vw_order_items i on o.order_id = i.order_id
    where i.order_id is null
),
t15 as (  -- is_late on items matches the order's is_late
    select i.order_id from vw_order_items i
    join vw_orders o on i.order_id = o.order_id
    where i.is_late is distinct from o.is_late
),

-- ---------- reconciliation with the raw tables ----------
-- the views must give the same totals as a direct query on the raw tables
raw_orders as (
    select order_id, order_delivered_customer_date, order_estimated_delivery_date
    from orders
    where order_status = 'delivered'
      and order_purchase_timestamp >= '2017-02-01'
      and order_purchase_timestamp <  '2018-09-01'
),
t16 as (  -- order count matches
    select 1 where (select count(*) from vw_orders) <> (select count(*) from raw_orders)
),
t17 as (  -- revenue matches
    select 1
    where (select sum(price) from vw_order_items)
       <> (select sum(i.price) from order_items i join raw_orders r on i.order_id = r.order_id)
),
t18 as (  -- late order count matches
    select 1
    where (select sum(is_late) from vw_orders)
       <> (select count(*) from raw_orders
           where order_delivered_customer_date::date > order_estimated_delivery_date::date)
),
t19 as (  -- reviewed_before_delivery is 0 or 1, and null only if no review or no delivery date
    select * from vw_orders
    where (reviewed_before_delivery is null)
          <> (review_answer_timestamp is null or order_delivered_customer_date is null)
       or reviewed_before_delivery not in (0, 1)
)

select '01 vw_orders: order_id unique'                     as test, count(*) as failures from t01
union all select '02 vw_orders: order_id not null',                  count(*) from t02
union all select '03 vw_orders: customer_unique_id not null',        count(*) from t03
union all select '04 vw_orders: review_score 1-5 or null',           count(*) from t04
union all select '05 vw_orders: is_late 0, 1 or null',              count(*) from t05
union all select '06 vw_orders: is_late null only if no delivery',  count(*) from t06
union all select '07 vw_orders: late_bucket matches is_late',        count(*) from t07
union all select '08 vw_orders: no delivery before purchase',        count(*) from t08
union all select '09 vw_orders: purchase date in period',            count(*) from t09
union all select '10 vw_order_items: order item unique',             count(*) from t10
union all select '11 vw_order_items: price present and > 0',         count(*) from t11
union all select '12 vw_order_items: seller and category present',   count(*) from t12
union all select '13 items: order exists in vw_orders',              count(*) from t13
union all select '14 orders: has at least one item',                 count(*) from t14
union all select '15 items: is_late matches vw_orders',              count(*) from t15
union all select '16 reconcile: order count = raw',                  count(*) from t16
union all select '17 reconcile: revenue = raw',                      count(*) from t17
union all select '18 reconcile: late orders = raw',                  count(*) from t18
union all select '19 vw_orders: reviewed_before_delivery valid',     count(*) from t19
order by test;
