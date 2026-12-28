
-- name: price_returned
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_purchase_timestamp + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id  from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date> fo.order_purchase_timestamp::date
and o.order_purchase_timestamp<=fo.order_purchase_timestamp+interval '30 days'
and order_status='delivered'))
select customer_unique_id, avg(price) as avg_price from returned re
join orders o on o.customer_id=re.customer_id
join order_items oi on oi.order_id=o.order_id
group by re.customer_unique_id, o.order_id

-- name: price_not_returned
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_purchase_timestamp + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id  from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date> fo.order_purchase_timestamp::date
and o.order_purchase_timestamp<=fo.order_purchase_timestamp+interval '30 days'
and order_status='delivered'))
select customer_unique_id, avg(price) as avg_price from first_order fo
join orders o on o.customer_id=fo.customer_id
join order_items oi on oi.order_id=o.order_id
group by fo.customer_unique_id, o.order_id
except
select customer_unique_id, avg(price) as avg_price from returned re
join orders o on o.customer_id=re.customer_id
join order_items oi on oi.order_id=o.order_id
group by re.customer_unique_id, o.order_id

-- name: delivery_returned
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_purchase_timestamp + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id  from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date> fo.order_purchase_timestamp::date
and o.order_purchase_timestamp<=fo.order_purchase_timestamp+interval '30 days'
and order_status='delivered'))
select re.customer_unique_id, round(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date,2) as avg_deliv_time  from returned re
join orders o on o.customer_id=re.customer_id

-- name: delivery_returned_30
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, order_delivered_customer_date, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, order_delivered_customer_date, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_delivered_customer_date + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date>fo.order_purchase_timestamp::date
and o.order_purchase_timestamp>=fo.order_delivered_customer_date
and o.order_purchase_timestamp<=fo.order_delivered_customer_date+interval '30 days'
and order_status='delivered'))
select re.customer_unique_id, round(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date,2) as avg_deliv_time from returned re
join orders o on o.customer_id=re.customer_id

-- name: delivery_not_returned
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_purchase_timestamp + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id  from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date> fo.order_purchase_timestamp::date
and o.order_purchase_timestamp<=fo.order_purchase_timestamp+interval '30 days'
and order_status='delivered'))
select  fo.customer_unique_id, round(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date,2) as avg_deliv_time  from first_order fo
join orders o on o.customer_id=fo.customer_id
except
select re.customer_unique_id, round(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date,2) as avg_deliv_time  from returned re
join orders o on o.customer_id=re.customer_id

-- name: delivery_not_returned_30
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, order_delivered_customer_date, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, order_delivered_customer_date, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_delivered_customer_date + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date>fo.order_purchase_timestamp::date
and o.order_purchase_timestamp>=fo.order_delivered_customer_date
and o.order_purchase_timestamp<=fo.order_delivered_customer_date+interval '30 days'
and order_status='delivered'))
select fo.customer_unique_id, round(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date,2) as avg_deliv_time from first_order fo
join orders o on o.customer_id=fo.customer_id
except
select re.customer_unique_id, round(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date,2) as avg_deliv_time from returned re
join orders o on o.customer_id=re.customer_id

-- name: delivery_returned_price
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_purchase_timestamp + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id  from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date> fo.order_purchase_timestamp::date
and o.order_purchase_timestamp<=fo.order_purchase_timestamp+interval '30 days'
and order_status='delivered'))
select customer_unique_id, round(100*sum(oi.freight_value)/sum(price),2) as freight_share from returned re
join orders o on o.customer_id=re.customer_id
join order_items oi on oi.order_id=o.order_id
group by re.customer_unique_id

-- name: delivery_not_returned_price
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_purchase_timestamp + interval '30 days'<=date '2018-10-17'),
returned as(select fo.customer_unique_id, order_purchase_timestamp, fo.customer_id  from first_order fo
where customer_unique_id in (select customer_unique_id from orders o
join customers c on c.customer_id=o.customer_id
where o.order_purchase_timestamp::date> fo.order_purchase_timestamp::date
and o.order_purchase_timestamp<=fo.order_purchase_timestamp+interval '30 days'
and order_status='delivered'))
select customer_unique_id, round(100*sum(oi.freight_value)/sum(price),2) as freight_share from first_order fo
join orders o on o.customer_id=fo.customer_id
join order_items oi on oi.order_id=o.order_id
group by fo.customer_unique_id
except
select customer_unique_id, round(100*sum(oi.freight_value)/sum(price),2) as freight_share from returned re
join orders o on o.customer_id=re.customer_id
join order_items oi on oi.order_id=o.order_id
group by re.customer_unique_id

-- name: delivery_all
with first_order as(select customer_unique_id, customer_id, order_purchase_timestamp, date_trunc('month',order_purchase_timestamp)::date as cohort from (
select customer_unique_id, c.customer_id, order_purchase_timestamp, row_number() over(partition by customer_unique_id order by order_purchase_timestamp) as order_rank from orders o
join customers c on c.customer_id=o.customer_id
where order_status='delivered')
where order_rank=1
and order_purchase_timestamp + interval '30 days'<=date '2018-10-17')
select fo.customer_unique_id, round(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date,2) as avg_deliv_time  from first_order fo
join orders o on o.customer_id=fo.customer_id
