-- ============================================================
-- Advanced SQL Queries, CTEs & Window Functions
-- RabTech Academy SQL internship, Task 4
-- Database: PostgreSQL
-- Setup: run sql/schema.sql, then sql/seed_data.sql, then run
--   each query below on its own and compare with the expected
--   output in its comment block.
-- ============================================================



-- ============================================================
-- Query 1: Customer revenue share
-- Business question: Which customers generate the most revenue,
--   and what share of total sales does each represent?
-- Techniques: multi-step CTEs, joins, aggregation
-- Expected output:
--   customer_name      | order_count | total_revenue | pct_of_total
--   Greenfield Traders |           6 |     473600.00 |        35.05
--   Zenith Mart        |           3 |     265500.00 |        19.65
--   Sunrise Retail     |           4 |     213000.00 |        15.77
--   Orchid Stores      |           3 |     165900.00 |        12.28
--   Metro Supplies     |           3 |     126550.00 |         9.37
--   Blue Ocean Exports |           4 |     106500.00 |         7.88
-- ============================================================
WITH order_revenue AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * p.unit_price) AS revenue
    FROM orders o
    JOIN order_item oi ON oi.order_id = o.order_id
    JOIN product p     ON p.product_id = oi.product_id
    GROUP BY o.order_id, o.customer_id
),
customer_revenue AS (
    SELECT customer_id,
           COUNT(*)     AS order_count,
           SUM(revenue) AS total_revenue
    FROM order_revenue
    GROUP BY customer_id
),
grand_total AS (
    SELECT SUM(total_revenue) AS amount
    FROM customer_revenue
)
SELECT c.customer_name,
       cr.order_count,
       cr.total_revenue,
       ROUND(100.0 * cr.total_revenue / g.amount, 2) AS pct_of_total
FROM customer_revenue cr
JOIN customer c ON c.customer_id = cr.customer_id
CROSS JOIN grand_total g
ORDER BY cr.total_revenue DESC;

----------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 2: Employees paid above their department average
-- Business question: Which employees earn more than the average
--   salary of their own department, and by how much?
-- Techniques: CTE, aggregation, join back to the detail rows
-- Expected output:
--   emp_name     | dept_name   |    salary | avg_salary | above_avg
--   Neha Gupta   | Engineering | 140000.00 |   95000.00 |  45000.00
--   Vikram Shah  | Sales       | 120000.00 |   81250.00 |  38750.00
--   Rohan Mehta  | Marketing   | 110000.00 |   76666.67 |  33333.33
--   Sana Khan    | HR          |  90000.00 |   71000.00 |  19000.00
-- ============================================================
WITH dept_avg AS (
    SELECT dept_id,
           ROUND(AVG(salary), 2) AS avg_salary
    FROM employee
    WHERE dept_id IS NOT NULL
    GROUP BY dept_id
)
SELECT e.emp_name,
       d.dept_name,
       e.salary,
       da.avg_salary,
       e.salary - da.avg_salary AS above_avg
FROM employee e
JOIN dept_avg da  ON da.dept_id = e.dept_id
JOIN department d ON d.dept_id  = e.dept_id
WHERE e.salary > da.avg_salary
ORDER BY above_avg DESC;

----------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 3: Company hierarchy (org chart)
-- Business question: What does the full reporting structure look
--   like from the CEO down, and how deep does each person sit?
-- Techniques: recursive CTE (anchor + recursive member), self-join
-- Expected output (15 rows):
--   level | org_chart                  | chain
--       1 | Anita Rao                  | Anita Rao
--       2 |     Vikram Shah            | Anita Rao > Vikram Shah
--       3 |         Arun Kumar         | Anita Rao > Vikram Shah > Arun Kumar
--       3 |         Divya Nair         | Anita Rao > Vikram Shah > Divya Nair
--       3 |         Karan Patel        | Anita Rao > Vikram Shah > Karan Patel
--       2 |     Neha Gupta             | Anita Rao > Neha Gupta
--       3 |         Meera Iyer         | Anita Rao > Neha Gupta > Meera Iyer
--       4 |             Imran Ali      | Anita Rao > Neha Gupta > Meera Iyer > Imran Ali
--       3 |         Rahul Verma        | Anita Rao > Neha Gupta > Rahul Verma
--       3 |         Pooja Singh        | Anita Rao > Neha Gupta > Pooja Singh
--       2 |     Rohan Mehta            | Anita Rao > Rohan Mehta
--       3 |         Lakshmi Devi       | Anita Rao > Rohan Mehta > Lakshmi Devi
--       3 |         Sameer Joshi       | Anita Rao > Rohan Mehta > Sameer Joshi
--       2 |     Sana Khan              | Anita Rao > Sana Khan
--       3 |         Tara Bose          | Anita Rao > Sana Khan > Tara Bose
-- ============================================================
WITH RECURSIVE org AS (
    -- Anchor: the top of the company (no manager)
    SELECT emp_id,
           emp_name,
           1 AS level,
           LPAD(emp_id::text, 3, '0') AS sort_path,
           emp_name::text AS chain
    FROM employee
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive part: everyone who reports to someone already found
    SELECT e.emp_id,
           e.emp_name,
           o.level + 1,
           o.sort_path || '/' || LPAD(e.emp_id::text, 3, '0'),
           o.chain || ' > ' || e.emp_name
    FROM employee e
    JOIN org o ON e.manager_id = o.emp_id
)
SELECT level,
       REPEAT('    ', level - 1) || emp_name AS org_chart,
       chain
FROM org
ORDER BY sort_path;

--------------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 4: Salary ranking within each department
-- Business question: How do employees rank by salary inside their
--   department, and how do the three ranking functions treat ties?
-- Techniques: ROW_NUMBER, RANK, DENSE_RANK with PARTITION BY
-- Expected output (14 rows):
--   dept_name   | emp_name     |    salary | row_num | rnk | dense_rnk
--   Engineering | Neha Gupta   | 140000.00 |       1 |   1 |         1
--   Engineering | Meera Iyer   |  95000.00 |       2 |   2 |         2
--   Engineering | Rahul Verma  |  95000.00 |       3 |   2 |         2
--   Engineering | Pooja Singh  |  85000.00 |       4 |   4 |         3
--   Engineering | Imran Ali    |  60000.00 |       5 |   5 |         4
--   HR          | Sana Khan    |  90000.00 |       1 |   1 |         1
--   HR          | Tara Bose    |  52000.00 |       2 |   2 |         2
--   Marketing   | Rohan Mehta  | 110000.00 |       1 |   1 |         1
--   Marketing   | Lakshmi Devi |  62000.00 |       2 |   2 |         2
--   Marketing   | Sameer Joshi |  58000.00 |       3 |   3 |         3
--   Sales       | Vikram Shah  | 120000.00 |       1 |   1 |         1
--   Sales       | Arun Kumar   |  70000.00 |       2 |   2 |         2
--   Sales       | Divya Nair   |  70000.00 |       3 |   2 |         2
--   Sales       | Karan Patel  |  65000.00 |       4 |   4 |         3
-- ============================================================
SELECT d.dept_name,
       e.emp_name,
       e.salary,
       ROW_NUMBER() OVER (PARTITION BY e.dept_id
                          ORDER BY e.salary DESC, e.emp_name) AS row_num,
       RANK()       OVER (PARTITION BY e.dept_id
                          ORDER BY e.salary DESC)             AS rnk,
       DENSE_RANK() OVER (PARTITION BY e.dept_id
                          ORDER BY e.salary DESC)             AS dense_rnk
FROM employee e
JOIN department d ON d.dept_id = e.dept_id
ORDER BY d.dept_name, row_num;

-------------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 5: Top 2 products by revenue in each category
-- Business question: Which two products earn the most revenue
--   within each product category?
-- Techniques: CTEs, RANK() OVER (PARTITION BY), filtering on a rank
-- Expected output (6 rows):
--   category    | product_name  | units_sold |   revenue | rank_in_category
--   Electronics | Laptop Pro    |         11 | 660000.00 |                1
--   Electronics | Monitor 27in  |         15 | 210000.00 |                2
--   Furniture   | Standing Desk |          8 | 144000.00 |                1
--   Furniture   | Office Chair  |         17 | 127500.00 |                2
--   Stationery  | Notebook Pack |        175 |  43750.00 |                1
--   Stationery  | Gel Pen Box   |        140 |  21000.00 |                2
-- ============================================================
WITH product_sales AS (
    SELECT p.category,
           p.product_name,
           SUM(oi.quantity)                AS units_sold,
           SUM(oi.quantity * p.unit_price) AS revenue
    FROM product p
    JOIN order_item oi ON oi.product_id = p.product_id
    GROUP BY p.product_id, p.category, p.product_name
),
ranked AS (
    SELECT category, product_name, units_sold, revenue,
           RANK() OVER (PARTITION BY category
                        ORDER BY revenue DESC) AS rank_in_category
    FROM product_sales
)
SELECT category, product_name, units_sold, revenue, rank_in_category
FROM ranked
WHERE rank_in_category <= 2
ORDER BY category, rank_in_category;

--------------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 6: Latest order per customer
-- Business question: What was each customer's most recent order,
--   who handled it, and how much was it worth?
-- Techniques: ROW_NUMBER() OVER (PARTITION BY), COUNT() OVER,
--   LEFT JOIN, COALESCE, filtering on a row number
-- Expected output (6 rows):
--   customer_name      | order_id | order_date | sales_rep   | order_value | orders_placed
--   Zenith Mart        |       23 | 2026-12-11 | Unassigned  |    40500.00 |             3
--   Blue Ocean Exports |       22 | 2026-12-10 | Karan Patel |    19500.00 |             4
--   Greenfield Traders |       21 | 2026-12-08 | Divya Nair  |   127200.00 |             6
--   Orchid Stores      |       20 | 2026-12-02 | Arun Kumar  |    66500.00 |             3
--   Sunrise Retail     |       19 | 2026-11-30 | Divya Nair  |    61500.00 |             4
--   Metro Supplies     |       18 | 2026-11-28 | Karan Patel |    64800.00 |             3
-- ============================================================
WITH order_value AS (
    SELECT o.order_id, o.customer_id, o.emp_id, o.order_date,
           SUM(oi.quantity * p.unit_price) AS order_value
    FROM orders o
    JOIN order_item oi ON oi.order_id = o.order_id
    JOIN product p     ON p.product_id = oi.product_id
    GROUP BY o.order_id, o.customer_id, o.emp_id, o.order_date
),
numbered AS (
    SELECT order_id, customer_id, emp_id, order_date, order_value,
           ROW_NUMBER() OVER (PARTITION BY customer_id
                              ORDER BY order_date DESC) AS rn,
           COUNT(*)     OVER (PARTITION BY customer_id) AS orders_placed
    FROM order_value
)
SELECT c.customer_name,
       n.order_id,
       n.order_date,
       COALESCE(e.emp_name, 'Unassigned') AS sales_rep,
       n.order_value,
       n.orders_placed
FROM numbered n
JOIN customer c       ON c.customer_id = n.customer_id
LEFT JOIN employee e  ON e.emp_id = n.emp_id
WHERE n.rn = 1
ORDER BY n.order_date DESC;

-----------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 7: Monthly revenue trend (month-over-month change)
-- Business question: How does monthly revenue change compared
--   with the previous month, in amount and in percent?
-- Techniques: CTE, LAG(), LEAD(), OVER (ORDER BY)
-- Expected output (6 rows; the first and last have NULLs because
--   there is no previous / next month):
--   month   | orders |   revenue | prev_month | next_month | mom_change | mom_pct
--   2026-07 |      3 | 181500.00 |       NULL |  163800.00 |       NULL |    NULL
--   2026-08 |      4 | 163800.00 |  181500.00 |  292150.00 |  -17700.00 |   -9.75
--   2026-09 |      4 | 292150.00 |  163800.00 |  254100.00 |  128350.00 |   78.36
--   2026-10 |      3 | 254100.00 |  292150.00 |  205800.00 |  -38050.00 |  -13.02
--   2026-11 |      5 | 205800.00 |  254100.00 |  253700.00 |  -48300.00 |  -19.01
--   2026-12 |      4 | 253700.00 |  205800.00 |       NULL |   47900.00 |   23.28
-- ============================================================
WITH monthly AS (
    SELECT TO_CHAR(o.order_date, 'YYYY-MM')    AS month,
           COUNT(DISTINCT o.order_id)          AS orders,
           SUM(oi.quantity * p.unit_price)     AS revenue
    FROM orders o
    JOIN order_item oi ON oi.order_id = o.order_id
    JOIN product p     ON p.product_id = oi.product_id
    GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
)
SELECT month,
       orders,
       revenue,
       LAG(revenue)  OVER (ORDER BY month) AS prev_month,
       LEAD(revenue) OVER (ORDER BY month) AS next_month,
       revenue - LAG(revenue) OVER (ORDER BY month) AS mom_change,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 2) AS mom_pct
FROM monthly
ORDER BY month;

-------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 8: Running total and 3-month moving average of revenue
-- Business question: How much revenue have we accumulated since
--   July, and what is the smoothed 3-month trend?
-- Techniques: SUM() OVER with a frame, AVG() OVER with a frame,
--   SUM() OVER () for a grand total
-- Expected output (6 rows):
--   month   |   revenue | running_total | cum_pct | moving_avg_3m
--   2026-07 | 181500.00 |     181500.00 |   13.43 |     181500.00
--   2026-08 | 163800.00 |     345300.00 |   25.56 |     172650.00
--   2026-09 | 292150.00 |     637450.00 |   47.18 |     212483.33
--   2026-10 | 254100.00 |     891550.00 |   65.99 |     236683.33
--   2026-11 | 205800.00 |    1097350.00 |   81.22 |     250683.33
--   2026-12 | 253700.00 |    1351050.00 |  100.00 |     237866.67
-- ============================================================
WITH monthly AS (
    SELECT TO_CHAR(o.order_date, 'YYYY-MM') AS month,
           SUM(oi.quantity * p.unit_price)  AS revenue
    FROM orders o
    JOIN order_item oi ON oi.order_id = o.order_id
    JOIN product p     ON p.product_id = oi.product_id
    GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
)
SELECT month,
       revenue,
       SUM(revenue) OVER (ORDER BY month
                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS running_total,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY month
                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(revenue) OVER (), 2) AS cum_pct,
       ROUND(AVG(revenue) OVER (ORDER BY month
                          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2)
           AS moving_avg_3m
FROM monthly
ORDER BY month;

--------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 9: Reorder frequency per customer
-- Business question: How many days pass between a customer's
--   orders on average, what is their longest gap, and how long
--   since their last order?
-- Techniques: LAG() OVER (PARTITION BY ... ORDER BY), date
--   arithmetic, aggregation over window results
-- Note: "today" is fixed at 2026-12-13 so the output is repeatable.
-- Expected output (6 rows):
--   customer_name      | orders_placed | avg_gap_days | longest_gap_days | days_since_last_order
--   Greenfield Traders |             6 |         31.2 |               43 |                     5
--   Zenith Mart        |             3 |         42.0 |               49 |                     2
--   Blue Ocean Exports |             4 |         46.0 |               72 |                     3
--   Sunrise Retail     |             4 |         47.0 |               57 |                    13
--   Orchid Stores      |             3 |         47.5 |               48 |                    11
--   Metro Supplies     |             3 |         53.0 |               62 |                    15
-- ============================================================
WITH order_dates AS (
    SELECT customer_id,
           order_date,
           LAG(order_date) OVER (PARTITION BY customer_id
                                 ORDER BY order_date) AS prev_order_date
    FROM orders
),
gaps AS (
    SELECT customer_id,
           order_date,
           order_date - prev_order_date AS gap_days
    FROM order_dates
    WHERE prev_order_date IS NOT NULL
)
SELECT c.customer_name,
       COUNT(*) + 1                              AS orders_placed,
       ROUND(AVG(g.gap_days), 1)                 AS avg_gap_days,
       MAX(g.gap_days)                           AS longest_gap_days,
       DATE '2026-12-13' - MAX(g.order_date)     AS days_since_last_order
FROM gaps g
JOIN customer c ON c.customer_id = g.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY avg_gap_days;

------------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 10: Customer segments including customers with no orders
-- Business question: How does every customer compare, including
--   those who have never ordered, and which segment is each in?
-- Techniques: LEFT JOIN to a subquery (derived table), COALESCE,
--   CASE expression
-- Expected output (8 rows):
--   customer_name      | city      | order_count |   revenue | segment
--   Greenfield Traders | Chennai   |           6 | 473600.00 | Key account
--   Zenith Mart        | Hyderabad |           3 | 265500.00 | Key account
--   Sunrise Retail     | Mumbai    |           4 | 213000.00 | Key account
--   Orchid Stores      | Bengaluru |           3 | 165900.00 | Regular
--   Metro Supplies     | Delhi     |           3 | 126550.00 | Regular
--   Blue Ocean Exports | Kochi     |           4 | 106500.00 | Regular
--   Lotus Wholesale    | Pune      |           0 |      0.00 | Never ordered
--   Pearl Enterprises  | Chennai   |           0 |      0.00 | Never ordered
-- ============================================================
SELECT c.customer_name,
       c.city,
       COALESCE(s.order_count, 0)    AS order_count,
       COALESCE(s.revenue, 0.00)     AS revenue,
       CASE
           WHEN s.customer_id IS NULL THEN 'Never ordered'
           WHEN s.revenue >= 200000   THEN 'Key account'
           ELSE 'Regular'
       END AS segment
FROM customer c
LEFT JOIN (
    SELECT o.customer_id,
           COUNT(DISTINCT o.order_id)      AS order_count,
           SUM(oi.quantity * p.unit_price) AS revenue
    FROM orders o
    JOIN order_item oi ON oi.order_id = o.order_id
    JOIN product p     ON p.product_id = oi.product_id
    GROUP BY o.customer_id
) s ON s.customer_id = c.customer_id
ORDER BY revenue DESC, c.customer_name;

-----------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 11: Products that have never been sold
-- Business question: Which products have never been sold, and how
--   are they priced compared with the rest of their category?
-- Techniques: NOT EXISTS (correlated subquery), scalar subquery
-- Equivalent anti-join: FROM product p LEFT JOIN order_item oi
--   ON oi.product_id = p.product_id WHERE oi.product_id IS NULL
-- Expected output (1 row):
--   product_name | category    | unit_price | category_avg_price | diff_from_avg
--   Projector    | Electronics |   32000.00 |           22060.00 |       9940.00
-- ============================================================
SELECT p.product_name,
       p.category,
       p.unit_price,
       (SELECT ROUND(AVG(p2.unit_price), 2)
        FROM product p2
        WHERE p2.category = p.category) AS category_avg_price,
       p.unit_price - (SELECT ROUND(AVG(p2.unit_price), 2)
                       FROM product p2
                       WHERE p2.category = p.category) AS diff_from_avg
FROM product p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_item oi
    WHERE oi.product_id = p.product_id
)
ORDER BY p.product_name;

-------------------------------------------------------------------------------------------------------------------------

-- ============================================================
-- Query 12: Department / employee reconciliation and payroll share
-- Business question: How is payroll distributed across departments,
--   and are there gaps on either side: a department with no
--   employees, or an employee with no department?
-- Techniques: FULL OUTER JOIN, aggregation, COALESCE, CASE,
--   window function over aggregated results (SUM(SUM(...)) OVER ())
-- Expected output (6 rows):
--   dept_name        | headcount | total_salary | avg_salary | pct_of_payroll | check_status
--   Engineering      |         5 |    475000.00 |   95000.00 |          33.40 | OK
--   Sales            |         4 |    325000.00 |   81250.00 |          22.86 | OK
--   (no department)  |         1 |    250000.00 |  250000.00 |          17.58 | Employees without a department
--   Marketing        |         3 |    230000.00 |   76666.67 |          16.17 | OK
--   HR               |         2 |    142000.00 |   71000.00 |           9.99 | OK
--   Legal            |         0 |         0.00 |       NULL |           0.00 | Department without employees
-- ============================================================
SELECT COALESCE(d.dept_name, '(no department)')      AS dept_name,
       COUNT(e.emp_id)                               AS headcount,
       COALESCE(SUM(e.salary), 0.00)                 AS total_salary,
       ROUND(AVG(e.salary), 2)                       AS avg_salary,
       COALESCE(ROUND(100.0 * SUM(e.salary)
                      / SUM(SUM(e.salary)) OVER (), 2), 0.00) AS pct_of_payroll,
       CASE
           WHEN d.dept_id IS NULL     THEN 'Employees without a department'
           WHEN COUNT(e.emp_id) = 0   THEN 'Department without employees'
           ELSE 'OK'
       END                                           AS check_status
FROM department d
FULL OUTER JOIN employee e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY total_salary DESC, dept_name;

------------------------------------------------------------------------------------------------------------------------
