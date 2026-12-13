# Advanced SQL Queries, CTEs & Window Functions

RabTech Academy SQL internship, Task 4. Twelve analytical queries in PostgreSQL on a sales and employees dataset. Each query states its business question and its expected output in comments.

## Files

| File | Contents |
|---|---|
| `sql/schema.sql` | 6 tables: department, employee, customer, product, orders, order_item |
| `sql/seed_data.sql` | Repeatable sample data (it clears the tables first) |
| `sql/queries.sql` | 12 analytical queries with business questions and expected outputs |

## How to run

Create an empty PostgreSQL database, then run `sql/schema.sql` and `sql/seed_data.sql`. Run each query in `sql/queries.sql` on its own and compare the result with the expected output in the comment above it.

## Query index

| # | Business question | Techniques |
|---|---|---|
| 1 | Customer revenue share | Multi-step CTEs, joins, aggregation |
| 2 | Employees paid above their department average | CTE, aggregation |
| 3 | Company hierarchy (org chart) | Recursive CTE |
| 4 | Salary ranking within each department | ROW_NUMBER, RANK, DENSE_RANK |
| 5 | Top 2 products by revenue per category | RANK, filtering on a rank |
| 6 | Latest order per customer | ROW_NUMBER, COUNT OVER, LEFT JOIN |
| 7 | Monthly revenue trend | LAG, LEAD |
| 8 | Running total and 3-month moving average | SUM OVER and AVG OVER with window frames |
| 9 | Reorder frequency per customer | LAG with PARTITION BY |
| 10 | Customer segments, including customers with no orders | LEFT JOIN to a subquery, CASE |
| 11 | Products that were never sold | NOT EXISTS, correlated and scalar subqueries |
| 12 | Department and employee reconciliation | FULL OUTER JOIN, window over aggregates |
