/* =====================================================
   SALES & CUSTOMER ANALYTICS -- ANALYSIS QUERIES
   Project : Sales & Customer Analytics Database
   Tool    : MySQL
   ===================================================== */


/* =====================================================
   1. Monthly Sales Trend
   Business Question:
   How does revenue trend month-over-month?

   Why this matters:
   Identifying which months drive the most revenue helps
   the business plan inventory, staffing, and promotions
   around peak and slow periods.
   ===================================================== */

SELECT
    YEAR(o.order_date)          AS year,
    MONTH(o.order_date)         AS month,
    SUM(oi.quantity * p.price)  AS monthly_sales
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p    ON oi.product_id  = p.product_id
GROUP BY year, month
ORDER BY year, month;


/* =====================================================
   2. Weekly Sales by Region
   Business Question:
   How do weekly sales vary by region within each month?

   Why this matters:
   Regional breakdowns let the business spot which
   geographies are underperforming and whether seasonal
   patterns differ across markets.
   ===================================================== */

SELECT
    c.region,
    YEAR(o.order_date)                      AS year,
    MONTH(o.order_date)                     AS month,
    FLOOR((DAY(o.order_date) - 1) / 7) + 1 AS week_of_month,
    SUM(oi.quantity * p.price)              AS weekly_sales
FROM orders o
JOIN customers c   ON o.customer_id  = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p    ON oi.product_id  = p.product_id
GROUP BY c.region, year, month, week_of_month
ORDER BY c.region, year, month, week_of_month;


/* =====================================================
   3. Repeat vs One-Time Customers
   Business Question:
   How many customers are repeat vs one-time buyers,
   what share of the total do they represent,
   and how much revenue does each group generate?

   Why this matters:
   If repeat customers are few but drive a large share
   of revenue, that is a signal to invest in loyalty
   programs. If one-time buyers dominate, the business
   has a retention problem worth prioritising.
   ===================================================== */

SELECT
    customer_type,
    customer_count,
    ROUND(
        customer_count * 100.0 / SUM(customer_count) OVER (),
        1
    )                       AS pct_of_customers,
    total_revenue,
    ROUND(
        total_revenue * 100.0 / SUM(total_revenue) OVER (),
        1
    )                       AS pct_of_revenue
FROM (
    SELECT
        CASE
            WHEN order_count = 1 THEN 'One-Time'
            ELSE 'Repeat'
        END                 AS customer_type,
        COUNT(*)            AS customer_count,
        SUM(revenue)        AS total_revenue
    FROM (
        SELECT
            o.customer_id,
            COUNT(DISTINCT o.order_id)  AS order_count,
            SUM(oi.quantity * p.price)  AS revenue
        FROM orders o
        JOIN order_items oi ON o.order_id    = oi.order_id
        JOIN products p    ON oi.product_id  = p.product_id
        GROUP BY o.customer_id
    ) customer_summary
    GROUP BY customer_type
) grouped
ORDER BY customer_count DESC;


/* =====================================================
   4. Customer Concentration Analysis
   Business Question:
   Are we dependent on a small number of high-value
   customers?

   Why this matters:
   Heavy revenue concentration in a few customers is a
   business risk. Losing one account could significantly
   impact total revenue. This query surfaces that exposure.
   ===================================================== */

SELECT
    o.customer_id,
    c.customer_name,
    c.region,
    COUNT(DISTINCT o.order_id)              AS order_count,
    SUM(oi.quantity * p.price)              AS total_revenue,
    ROUND(
        SUM(oi.quantity * p.price) * 100.0
        / SUM(SUM(oi.quantity * p.price)) OVER (),
        1
    )                                       AS revenue_share_pct
FROM orders o
JOIN customers c   ON o.customer_id  = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p    ON oi.product_id  = p.product_id
GROUP BY o.customer_id, c.customer_name, c.region
ORDER BY total_revenue DESC;


/* =====================================================
   5. Products That Are Not Selling
   Business Question:
   Which products have never been sold?

   Why this matters:
   Unsold products tie up inventory budget and storage
   space. Identifying them enables decisions to discount,
   bundle, or discontinue the item.

   Technique: LEFT JOIN anti-pattern -- joining all
   products to order_items and keeping only rows where
   no match exists (oi.product_id IS NULL). This is the
   correct way to find the absence of data in SQL.
   ===================================================== */

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.price
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;


/* =====================================================
   6. Daily Sales with Running Total
   Business Question:
   How does revenue accumulate over time?

   Why this matters:
   A running total lets stakeholders see whether the
   business is on track to hit a monthly or quarterly
   revenue target at any point -- not just at month-end.

   Technique: Window function -- SUM() OVER() calculates
   a cumulative total across rows ordered by date without
   collapsing the result the way GROUP BY would.
   ===================================================== */

SELECT
    order_date,
    daily_sales,
    SUM(daily_sales) OVER (
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                   AS running_total_sales
FROM (
    SELECT
        o.order_date,
        SUM(oi.quantity * p.price)  AS daily_sales
    FROM orders o
    JOIN order_items oi ON o.order_id    = oi.order_id
    JOIN products p    ON oi.product_id  = p.product_id
    GROUP BY o.order_date
) daily_data
ORDER BY order_date;
