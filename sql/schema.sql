CREATE TABLE department (
    dept_id    integer PRIMARY KEY,
    dept_name  text NOT NULL UNIQUE
);

CREATE TABLE employee (
    emp_id      integer PRIMARY KEY,
    emp_name    text NOT NULL,
    dept_id     integer REFERENCES department (dept_id),
    manager_id  integer REFERENCES employee (emp_id),
    salary      numeric(10,2) NOT NULL CHECK (salary > 0),
    hire_date   date NOT NULL
);

CREATE TABLE customer (
    customer_id    integer PRIMARY KEY,
    customer_name  text NOT NULL,
    city           text NOT NULL
);

CREATE TABLE product (
    product_id    integer PRIMARY KEY,
    product_name  text NOT NULL,
    category      text NOT NULL,
    unit_price    numeric(10,2) NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE orders (
    order_id     integer PRIMARY KEY,
    customer_id  integer NOT NULL REFERENCES customer (customer_id),
    emp_id       integer REFERENCES employee (emp_id),
    order_date   date NOT NULL
);

CREATE TABLE order_item (
    order_id    integer NOT NULL REFERENCES orders (order_id),
    product_id  integer NOT NULL REFERENCES product (product_id),
    quantity    integer NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);
