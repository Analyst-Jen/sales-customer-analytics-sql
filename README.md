# Sales & Customer Analytics Using SQL

## Overview

This project uses SQL to analyze sales performance, customer behaviour, and product effectiveness from a structured relational database. Each query is written around a specific business question, following the approach a Business Analyst would take when working with a sales dataset.

## Table of Contents

- Database Schema
- Dataset
- Analysis
- Key Findings
- Technologies Used

---

## Database Schema

Four tables in a normalised relational structure:

```
customers ──< orders ──< order_items >── products
```

```sql
customers   (customer_id, customer_name, region)
products    (product_id, product_name, category, price)
orders      (order_id, order_date, customer_id)
order_items (order_item_id, order_id, product_id, quantity)
```

Foreign keys enforce referential integrity across all tables.

---

## Dataset

- 15 customers across 4 regions (North, South, East, West)
- 6 products across 3 categories (Electronics, Stationery, Furniture)
- 30 orders spanning January to April 2024

---

## Analysis

 1. Monthly Sales Trend
Calculates total revenue per month to identify peak and slow periods.

 2. Weekly Sales by Region
Breaks down revenue by region and week within each month to surface geographic performance differences.

 3. Repeat vs One-Time Customers
Segments customers by purchase frequency and calculates each group's share of the customer base and share of total revenue.

 4. Customer Concentration Analysis
Ranks customers by total revenue and calculates each customer's revenue share percentage to assess dependency risk.

 5. Products That Are Not Selling
Uses a LEFT JOIN anti-pattern to identify products with zero sales — candidates for discounting or discontinuation.

 6. Daily Sales with Running Total
Uses a window function to calculate cumulative revenue day by day, enabling progress tracking against targets at any point in time.

---

## Key Findings

- Repeat customers represent a minority of the customer base but contribute a disproportionately high share of total revenue, indicating that retention investment would yield strong     returns.
- Revenue is concentrated among a small number of customers, posing a risk if any high-value account is lost.
- One product (Old Model Printer) has recorded zero sales and represents dead inventory.
- Revenue accumulates consistently across the Jan–Apr 2024 period with no significant gaps in order activity.

---

## Technologies Used

- MySQL 8.0
- MySQL Workbench
