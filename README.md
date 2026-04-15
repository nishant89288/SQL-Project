# 🍕 Restaurant Operations & Revenue Analysis — MySQL

## 📌 Project Overview

This project performs an end-to-end SQL-based analysis of a pizza restaurant's operations and revenue data. Using **MySQL**, I designed and executed 15+ queries progressing from basic aggregations to advanced window functions and correlated subqueries — uncovering actionable business insights around revenue patterns, demand trends, menu performance, and operational efficiency.

---

## 🎯 Problem Statement

The restaurant needed a structured analytical framework to answer key business questions:
- Which products drive the most revenue?
- When are peak demand periods?
- Which menu categories and sizes perform best?
- How does revenue accumulate over time?
- Where are the opportunities to optimize the menu and operations?

---

## 📊 Dataset Overview

| Table | Records | Description |
|---|---|---|
| `orders` | 21,350 | Order-level data with date and time |
| `order_details` | 48,620 | Line items per order with quantity |
| `pizzas` | 96 SKUs | Pizza sizes and prices |
| `pizza_types` | 32 types | Pizza names, categories, ingredients |

**Key Stats:**
- 💰 Total Revenue: **$817,860**
- 📦 Total Orders: **21,350**
- 🍕 Total Pizzas Sold: **49,574**
- 🛒 Avg Order Value: **$38.31**
- 📐 Avg Pizzas per Order: **2.32**

---

## 🗂️ Database Schema

```
orders
├── order_id (PK)
├── order_date
└── order_time

order_details
├── order_details_id (PK)
├── order_id (FK → orders)
├── pizza_id (FK → pizzas)
└── quantity

pizzas
├── pizza_id (PK)
├── pizza_type_id (FK → pizza_types)
├── size
└── price

pizza_types
├── pizza_type_id (PK)
├── name
├── category
└── ingredients
```

---

## 🔍 Analysis Structure

The project is divided into three levels of analytical complexity:

### 🟢 Basic Analysis
| # | Business Question | SQL Technique |
|---|---|---|
| 1 | Total number of orders placed | COUNT, aggregation |
| 2 | Total revenue generated | SUM with JOIN |
| 3 | Highest-priced pizza | ORDER BY + LIMIT |
| 4 | Most common pizza size ordered | GROUP BY + SUM |
| 5 | Top 5 most ordered pizza types | Multi-table JOIN + GROUP BY |

### 🟡 Intermediate Analysis
| # | Business Question | SQL Technique |
|---|---|---|
| 1 | Total quantity by pizza category | 3-table JOIN + GROUP BY |
| 2 | Order distribution by hour of day | HOUR() time function |
| 3 | Category-wise pizza distribution | DISTINCT + GROUP BY |
| 4 | Average pizzas ordered per day | Derived table subquery |
| 5 | Top 3 pizza types by revenue | Revenue aggregation + LIMIT |

### 🔴 Advanced Analysis
| # | Business Question | SQL Technique |
|---|---|---|
| 1 | % revenue contribution per pizza type | Correlated subquery |
| 2 | Cumulative revenue over time | Window function: SUM() OVER |
| 3 | Top 3 pizzas by revenue per category | Window function: RANK() OVER (PARTITION BY) |

---

## 💡 Key Business Insights

### Revenue & Orders
- Total revenue of **$817.8K** generated from **21,350 orders**
- Average Order Value of **$38.31** with **2.32 pizzas per order** — indicating upselling opportunity

### Peak Demand
- **Busiest hours: 12–1 PM and 5–7 PM** — critical for staffing and inventory planning
- Lunch and dinner rushes account for the majority of daily order volume

### Menu Performance
- **Classic and Supreme categories** are the top revenue drivers
- Top 3 pizzas by revenue identified within each category using `RANK() OVER (PARTITION BY)`
- Several low-performing SKUs identified as candidates for menu rationalization across 96 SKUs

### Revenue Trends
- Cumulative revenue analysis using `SUM() OVER (ORDER BY date)` reveals consistent growth with identifiable seasonal spikes
- Percentage contribution analysis shows revenue is **not evenly distributed** — top 20% of pizza types drive ~60% of revenue

### Size Preferences
- Clear size preference patterns identified — actionable for promotional pricing strategy

---

## 🛠️ Advanced SQL Techniques Used

### 1. Window Function — Cumulative Revenue
```sql
SELECT o.order_date,
       ROUND(SUM(od.quantity * p.price), 2) AS daily_revenue,
       ROUND(SUM(SUM(od.quantity * p.price)) OVER (ORDER BY o.order_date), 2) AS cumulative_revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY o.order_date
ORDER BY o.order_date;
```
> Tracks how revenue accumulates day by day — useful for identifying growth trends and seasonal patterns.

---

### 2. Window Function — RANK() OVER PARTITION BY
```sql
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
```
> Ranks top 3 revenue-generating pizzas within each category independently — enables targeted menu optimization.

---

### 3. Correlated Subquery — Revenue Contribution %
```sql
SELECT pt.name,
       ROUND(SUM(od.quantity * p.price), 2) AS revenue,
       ROUND((SUM(od.quantity * p.price) /
             (SELECT SUM(od2.quantity * p2.price)
              FROM order_details od2
              JOIN pizzas p2 ON od2.pizza_id = p2.pizza_id)) * 100, 2) AS percentage_contribution
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY percentage_contribution DESC;
```
> Calculates each pizza type's share of total revenue — identifies high-impact SKUs vs underperformers.

---

### 4. Derived Table Subquery — Avg Pizzas Per Day
```sql
SELECT o.order_date, ROUND(AVG(daily.total_pizzas), 2) AS avg_pizzas_per_day
FROM (
    SELECT o.order_date, SUM(od.quantity) AS total_pizzas
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.order_date
) daily
JOIN orders o ON daily.order_date = o.order_date
GROUP BY o.order_date
ORDER BY o.order_date;
```
> Uses a derived table to first aggregate daily totals, then computes the average — a two-step analytical pattern.

---

## 📁 Project Structure

```
restaurant-sql-analysis/
│
├── README.md                  ← You are here
├── schema/
│   └── create_tables.sql      ← Database and table creation scripts
├── queries/
│   ├── basic_analysis.sql     ← Questions 1–5 (Basic)
│   ├── intermediate_analysis.sql  ← Questions 1–5 (Intermediate)
│   └── advanced_analysis.sql  ← Questions 1–3 (Advanced)
└── insights/
    └── key_findings.md        ← Summary of business insights
```

---

## ⚙️ How to Run

1. **Clone the repository**
```bash
git clone https://github.com/nishant89288/restaurant-sql-analysis.git
```

2. **Open MySQL Workbench** or any MySQL client

3. **Create the database and tables**
```sql
CREATE DATABASE pizzahut;
USE pizzahut;
-- Run schema/create_tables.sql
```

4. **Import the data** into `orders`, `order_details`, `pizzas`, and `pizza_types` tables

5. **Run queries** from the `/queries` folder in order:
   - `basic_analysis.sql`
   - `intermediate_analysis.sql`
   - `advanced_analysis.sql`

---

## 🧰 Tools & Technologies

| Tool | Purpose |
|---|---|
| MySQL 8.0 | Database engine and query execution |
| MySQL Workbench | Query development and schema visualization |
| Excel | Initial data review and validation |

---

## 👤 Author

**Nishant Kulkarni**
📧 nishantkul571@gmail.com
🔗 [LinkedIn](http://www.linkedin.com/in/nishant-kulkarni-271a7a313)
🐙 [GitHub](https://github.com/nishant89288)

---

## 📌 Note on Dataset

This project uses a publicly available pizza restaurant dataset for analytical and learning purposes. All insights and techniques demonstrated are applied to industry-representative data structures commonly found in restaurant operations and retail analytics.

---

*If you found this project useful, feel free to ⭐ star the repository.*
