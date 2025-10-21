create database pizzahut;
use pizzahut;

create table orders(
order_id int primary key not null,
order_date date not null,
prder_time time not null
);

create table order_details(
order_details_id int primary key not null,
order_id int not null,
pizza_id text not null,
quantity int not null
);

-- Basic questions--
-- 1) Retrieve the total number of orders placed. --
select count(order_id) as Total_no_orders from orders;

-- 2) Calculate the total revenue generated from pizza sales. --
SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price),
            2) AS total_REVE
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id;
    
-- Identify the highest-priced pizza. --
SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 1;

-- Identify the most common pizza size ordered.--
SELECT p.size, SUM(od.quantity) AS total_ordered
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_ordered DESC
LIMIT 1;

-- List the top 5 most ordered pizza types along with their quantities --
SELECT pt.name, SUM(od.quantity) AS total_ordered
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_ordered DESC
LIMIT 5;

-- Intermediate --
-- 1) Join the necessary tables to find the total quantity of each pizza category ordered. -- 
SELECT pt.category, SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY total_quantity DESC;

-- 2) Determine the distribution of orders by hour of the day. --
SELECT HOUR(o.prder_time) AS order_hour, COUNT(o.order_id) AS total_orders
FROM orders o
GROUP BY HOUR(o.prder_time)
ORDER BY order_hour;

-- 3) Join relevant tables to find the category-wise distribution of pizzas. --
SELECT pt.category, COUNT(DISTINCT p.pizza_id) AS total_pizzas
FROM pizzas p
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY total_pizzas DESC;

-- 4) Group the orders by date and calculate the average number of pizzas ordered per day. --
 SELECT o.order_date, ROUND(AVG(daily.total_pizzas),2) AS avg_pizzas_per_day
FROM (
    SELECT o.order_date, SUM(od.quantity) AS total_pizzas
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.order_date
) daily
JOIN orders o ON daily.order_date = o.order_date
GROUP BY o.order_date
ORDER BY o.order_date;

-- 5) Determine the top 3 most ordered pizza types based on revenue. --
SELECT pt.name, ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 3;

-- Advance --
-- 1) Calculate the percentage contribution of each pizza type to total revenue. --
 SELECT pt.name,
       ROUND(SUM(od.quantity * p.price),2) AS revenue,
       ROUND((SUM(od.quantity * p.price) / 
             (SELECT SUM(od2.quantity * p2.price)
              FROM order_details od2
              JOIN pizzas p2 ON od2.pizza_id = p2.pizza_id)) * 100, 2) AS percentage_contribution
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY percentage_contribution DESC;

-- 2) Analyze the cumulative revenue generated over time. --
 SELECT o.order_date,
       ROUND(SUM(od.quantity * p.price), 2) AS daily_revenue,
       ROUND(SUM(SUM(od.quantity * p.price)) OVER (ORDER BY o.order_date), 2) AS cumulative_revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY o.order_date
ORDER BY o.order_date;

-- 3) Determine the top 3 most ordered pizza types based on revenue for each pizza category. --
SELECT category, name, revenue
FROM (
    SELECT pt.category,
           pt.name,
           ROUND(SUM(od.quantity * p.price), 2) AS revenue,
           RANK() OVER (PARTITION BY pt.category ORDER BY SUM(od.quantity * p.price) DESC) AS rank_in_category
    FROM order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
) ranked
WHERE rank_in_category <= 3
ORDER BY category, revenue DESC;



 






