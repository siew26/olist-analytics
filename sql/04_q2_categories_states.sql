-- =============================================================
-- Q2: Which product categories and states drive most revenue?
-- Stakeholder: Commercial Director
-- =============================================================

-- check products without a category and without an English translation
select count(*) filter (where b.product_category_name is null) as no_trans,
count(*) filter (where a.product_category_name is null) as no_category
from products a
left join product_category_translation b on a.product_category_name=b.product_category_name
--623 610
-- finding: 610 products have no category; 623 - 610 = 13 have a category but no translation
;
-- which categories have no English translation?
select distinct a.product_category_name
from products a
left join product_category_translation b on a.product_category_name=b.product_category_name
where a.product_category_name is not null
and b.product_category_name is null
-- "portateis_cozinha_e_preparadores_de_alimentos"
-- "pc_gamer"
-- decision: show English name, else Portuguese name, else 'Undefined'
;

-- check the size of the problem: delivered items with no category (count and revenue share)
select count(*) filter (where b.product_category_name is null) as null_prod_cnt,
round(100.00*(count(*) filter (where b.product_category_name is null))/count(*),2) as pct_null_prod_cnt,
round(100.00*(sum(a.price) filter (where b.product_category_name is null))/sum(a.price),2) as pct_null_prod_rev
from orders c
inner join order_items a on c.order_id=a.order_id
left join products b on a.product_id=b.product_id
where c.order_purchase_timestamp>='2017-02-01'
and c.order_purchase_timestamp<'2018-09-01'
and c.order_status='delivered'
--1523	1.40	1.29
-- finding: 1.4% of items and 1.29% of revenue have no category; too small to change the ranking
;
-- check if all the orders have customer state
select customer_state, count(*)
from orders a
left join customers b on a.customer_id=b.customer_id
group by 1
--no null states
;

-- =============================================================
-- Q2a: top categories by revenue
-- delivered orders; Feb 2017 - Aug 2018 (same period as all v1 pages)
-- note: an order with several categories counts once in each, so tot_order adds up to
--       more than the number of delivered orders (revenue adds up exactly)
-- =============================================================
select
coalesce(d.product_category_name_english, c.product_category_name, 'Undefined') as prod_category,
sum(b.price) as revenue,
round(100.00*sum(b.price)/sum(sum(b.price)) over(),2) as rev_pct,
count(distinct a.order_id) as tot_order
from orders a
inner join order_items b on a.order_id=b.order_id
left join products c on b.product_id=c.product_id
left join product_category_translation d on c.product_category_name=d.product_category_name
where a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
group by 1
order by 2 desc
;

-- =============================================================
-- Q2b: top customer states by revenue
-- each order has one customer state, so tot_order adds up to the delivered-order count
-- =============================================================
select
e.customer_state,
sum(b.price) as revenue,
round(100.00*sum(b.price)/sum(sum(b.price)) over(),2) as rev_pct,
count(distinct a.order_id) as tot_order
from orders a
inner join order_items b on a.order_id=b.order_id
inner join customers e on a.customer_id=e.customer_id
where a.order_status='delivered'
and a.order_purchase_timestamp>='2017-02-01'
and a.order_purchase_timestamp<'2018-09-01'
group by 1
order by 2 desc
;
