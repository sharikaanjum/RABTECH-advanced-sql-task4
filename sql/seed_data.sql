-- Reset so the script can be run again at any time
TRUNCATE order_item, orders, product, customer, employee, department CASCADE;

INSERT INTO department (dept_id, dept_name) VALUES
    (1, 'Sales'), (2, 'Engineering'), (3, 'Marketing'), (4, 'HR'), (5, 'Legal');

INSERT INTO employee (emp_id, emp_name, dept_id, manager_id, salary, hire_date) VALUES
    (1,  'Anita Rao',     NULL, NULL, 250000, '2018-01-15'),
    (2,  'Vikram Shah',   1,    1,    120000, '2019-03-01'),
    (3,  'Neha Gupta',    2,    1,    140000, '2019-06-10'),
    (4,  'Rohan Mehta',   3,    1,    110000, '2020-02-20'),
    (5,  'Sana Khan',     4,    1,     90000, '2020-08-05'),
    (6,  'Arun Kumar',    1,    2,     70000, '2021-01-11'),
    (7,  'Divya Nair',    1,    2,     70000, '2021-04-19'),
    (8,  'Karan Patel',   1,    2,     65000, '2022-02-14'),
    (9,  'Meera Iyer',    2,    3,     95000, '2020-11-23'),
    (10, 'Rahul Verma',   2,    3,     95000, '2021-07-07'),
    (11, 'Pooja Singh',   2,    3,     85000, '2022-05-16'),
    (12, 'Imran Ali',     2,    9,     60000, '2023-01-09'),
    (13, 'Lakshmi Devi',  3,    4,     62000, '2022-09-12'),
    (14, 'Sameer Joshi',  3,    4,     58000, '2023-03-27'),
    (15, 'Tara Bose',     4,    5,     52000, '2023-06-01');

INSERT INTO customer (customer_id, customer_name, city) VALUES
    (1, 'Greenfield Traders', 'Chennai'),
    (2, 'Sunrise Retail',     'Mumbai'),
    (3, 'Blue Ocean Exports', 'Kochi'),
    (4, 'Metro Supplies',     'Delhi'),
    (5, 'Orchid Stores',      'Bengaluru'),
    (6, 'Zenith Mart',        'Hyderabad'),
    (7, 'Lotus Wholesale',    'Pune'),
    (8, 'Pearl Enterprises',  'Chennai');

INSERT INTO product (product_id, product_name, category, unit_price) VALUES
    (1,  'Laptop Pro',          'Electronics', 60000),
    (2,  'Wireless Mouse',      'Electronics',   800),
    (3,  'Mechanical Keyboard', 'Electronics',  3500),
    (4,  'Office Chair',        'Furniture',    7500),
    (5,  'Standing Desk',       'Furniture',   18000),
    (6,  'Notebook Pack',       'Stationery',    250),
    (7,  'Gel Pen Box',         'Stationery',    150),
    (8,  'Desk Lamp',           'Furniture',    1200),
    (9,  'Monitor 27in',        'Electronics', 14000),
    (10, 'Projector',           'Electronics', 32000);

INSERT INTO orders (order_id, customer_id, emp_id, order_date) VALUES
    (1,  1, 6,    '2026-07-05'),
    (2,  2, 7,    '2026-07-12'),
    (3,  3, 6,    '2026-07-25'),
    (4,  1, 8,    '2026-08-03'),
    (5,  4, 7,    '2026-08-14'),
    (6,  2, 6,    '2026-08-21'),
    (7,  5, 8,    '2026-08-29'),
    (8,  3, 7,    '2026-09-02'),
    (9,  1, 6,    '2026-09-10'),
    (10, 6, 8,    '2026-09-18'),
    (11, 4, 7,    '2026-09-27'),
    (12, 2, 6,    '2026-10-04'),
    (13, 5, 7,    '2026-10-15'),
    (14, 1, 8,    '2026-10-23'),
    (15, 6, 6,    '2026-11-06'),
    (16, 3, 7,    '2026-11-13'),
    (17, 1, 6,    '2026-11-20'),
    (18, 4, 8,    '2026-11-28'),
    (19, 2, 7,    '2026-11-30'),
    (20, 5, 6,    '2026-12-02'),
    (21, 1, 7,    '2026-12-08'),
    (22, 3, 8,    '2026-12-10'),
    (23, 6, NULL, '2026-12-11');

INSERT INTO order_item (order_id, product_id, quantity) VALUES
    (1, 1, 2),  (1, 2, 5),
    (2, 4, 4),  (2, 5, 1),
    (3, 6, 20), (3, 7, 30),
    (4, 3, 6),  (4, 2, 10),
    (5, 9, 3),  (5, 8, 5),
    (6, 1, 1),  (6, 3, 2),
    (7, 4, 2),  (7, 8, 4),
    (8, 5, 2),  (8, 6, 40),
    (9, 2, 8),  (9, 9, 2),
    (10, 1, 3), (10, 5, 1),
    (11, 7, 50),(11, 6, 25),
    (12, 4, 3), (12, 3, 4),
    (13, 9, 5), (13, 2, 12),
    (14, 1, 2), (14, 5, 1),
    (15, 8, 10),(15, 4, 2),
    (16, 3, 5), (16, 9, 1),
    (17, 6, 60),(17, 7, 40),
    (18, 1, 1), (18, 2, 6),
    (19, 5, 3), (19, 4, 1),
    (20, 9, 4), (20, 3, 3),
    (21, 1, 2), (21, 8, 6),
    (22, 6, 30),(22, 2, 15),
    (23, 4, 5), (23, 7, 20);
