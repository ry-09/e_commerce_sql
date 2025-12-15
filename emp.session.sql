DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;


CREATE TABLE customers(
  customer_id INT  PRIMARY KEY, 
  name VARCHAR(50), 
  email  VARCHAR(50),
  city VARCHAR(100),  
  signup_date DATE
);


CREATE TABLE order_items(
  order_item_id int PRIMARY KEY, 
  order_id int, 
  product_id int, 
  quantity int,
  item_total int
);

CREATE TABLE orders(
  order_id int PRIMARY KEY, 
  customer_id INT, 
  order_date DATE, 
  total_amount INT,
  payment_method VARCHAR(50)
);



CREATE TABLE products(
  product_id int PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id), 
  product_name VARCHAR(50), 
  category VARCHAR(50), 
  price int,
  stock int
);


COPY customers(customer_id, name, email, city, signup_date)
FROM 'R:/sql_pratice/customers.csv'
DELIMITER ','
CSV HEADER;


COPY order_items(order_item_id, order_id, product_id, quantity, item_total)
FROM 'R:/sql_pratice/order_items.csv'
DELIMITER ',' 
CSV HEADER;


COPY orders(order_id, customer_id, order_date, total_amount, payment_method)
FROM 'R:\sql_pratice\orders.csv'
DELIMITER ','
CSV HEADER;



COPY products(product_id, product_name, category, price, stock)
FROM 'R:\sql_pratice\products.csv'
DELIMITER ','
CSV HEADER;



-- select * from customers;
-- select * from orders;
-- select * from products;
-- select * from order_items;



--  Find the top 5 customers with the highest lifetime purchase value
-- SELECT 
--   c.name,
--   o.total_amount
-- FROM 
--   customers c
-- JOIN orders o 
-- ON 
--   c.customer_id = o.customer_id 
-- ORDER BY total_amount DESC  LIMIT 5; 


-- Retrieve the most frequently purchased product category per city.

-- SELECT  
--   c.city,  
--   p.category,
--   COUNT(*) AS Total_counts 
-- FROM customers c  
-- JOIN orders o 
-- ON 
--   o.customer_id = c.customer_id 
-- JOIN 
--   order_items oi 
-- ON 
--   oi.order_id = o.order_id 
-- JOIN products  p
-- ON 
--   oi.product_id = p.product_id

-- GROUP BY c.city, p.category 
-- ORDER BY Total_counts DESC ;

  
-- 3. Identify customers who have made purchases in at least 3 different months.

-- SELECT 
--   c.name,
--   o.order_date, 
--   COUNT(DISTINCT datetrunc('month', o.order_date)) AS Distinct_date 
-- FROM 
--   customers c 
-- JOIN 
--   orders o   
-- ON  
--   c.customer_id = o.customer_id 
-- GROUP BY 
--   c.customer_id, o.order_date 
-- HAVING
--   COUNT(DISTINCT datetrunc('month', o.order_date)) >= 3;





-- Find the average order value (AOV) for each payment method and compare them.

SELECT 
  payment_method,
  AVG(total_amount) AS average_order_value
FROM
  orders
GROUP BY 
  payment_method;


5. Determine the product that generated the highest revenue per month.
SELECT 
  p.product_name, 
  DATE_TRUNC('month', o.order_date) AS order_month,
  SUM(p.price * oi.quantity) AS highest_revenue_per_month 
FROM 
  order_items oi  
JOIN 
  products p 
ON 
  p.product_id = oi.product_id 
JOIN 
  orders o   
ON 
  o.order_id  = oi.order_id
GROUP BY
    DATE_TRUNC('month', o.order_date), p.product_name 
ORDER BY
   highest_revenue_per_month DESC;







----------------------------------------------------------------------------------------------------------------

❗ Agar tumhe per month top product only chahiye
WITH revenue_per_month AS (
    SELECT 
        p.product_name,
        DATE_TRUNC('month', o.order_date) AS order_month,
        SUM(oi.quantity * p.price) AS monthly_revenue
    FROM 
        order_items oi
    JOIN 
        products p 
            ON oi.product_id = p.product_id
    JOIN 
        orders o 
            ON oi.order_id = o.order_id
    GROUP BY 
        p.product_name,
        DATE_TRUNC('month', o.order_date)
),
ranked AS (
    SELECT 
        product_name,
        order_month,
        monthly_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY order_month 
            ORDER BY monthly_revenue DESC
        ) AS rn
    FROM 
        revenue_per_month
)
SELECT 
    product_name,
    order_month,
    monthly_revenue
FROM 
    ranked
WHERE 
    rn = 1
ORDER BY 
    order_month;



delete table 
ALTER TABLE orders  
DROP COLUMN customer_id; 

select * from orders;



-- List customers who never ordered any product after their signup month.


SELECT 
    c.name, 
    c.customer_id
FROM 
    customers c 
LEFT JOIN 
    products p 
ON 
    c.customer_id = p.customer_id  
LEFT JOIN order_items oi
ON 
    p.product_id = oi.product_id  
LEFT JOIN orders o
ON 
    o.order_id = oi.order_id  
    AND DATE_TRUNC('month', o.order_date) > DATE_TRUNC('month', c.signup_date)
WHERE 
    o.order_id is NULL;


    
    
--  Find which city contributes the maximum total sales revenue.

SELECT 
  c.name,
  c.city,
  SUM(oi.quantity *p.price ) AS Revenue 
FROM 
  customers c 
JOIN  
  orders o 
ON 
  c.customer_id= o.customer_id 
JOIN  
  order_items oi
ON  
  oi.order_id  = o.order_id
JOIN products p
 ON p.product_id = oi.product_id

GROUP BY  
  c.name, c.city
ORDER BY Revenue DESC limit 1;


-- Calculate customer retention rate month-over-month using order_date and signup_date.

-- WITH base AS (
--     SELECT
--         c.customer_id,
--         DATE_TRUNC('month', c.signup_date) AS cohort_month,
--         DATE_TRUNC('month', o.order_date) AS order_month
--     FROM customers c
--     JOIN orders o
--         ON c.customer_id = o.customer_id
-- ),
-- diff AS(
--     SELECT
--         customer_id,
--         cohort_month,
--         order_month,
--         EXTRACT(MONTH FROM age(order_month, cohort_month)) AS month_diff
--     FROM base
-- )

-- SELECT
--     cohort_month,
--     month_diff,
--     COUNT(DISTINCT customer_id) AS active_customers
-- FROM diff
-- GROUP BY cohort_month, month_diff
-- ORDER BY cohort_month, month_diff;




-- Detect duplicate customers by email or name similarity (advanced string matching).

-- SELECT *
-- FROM customers c1
-- JOIN customers c2
--   ON c1.customer_id <> c2.customer_id
--  AND (c1.email = c2.email OR c1.name = c2.name);



-- Select * 
--  FROM customers c1 
--  JOIN customers c2 
--    ON c1.customer_id <> c2.customer_id  
--    AND (c1.email = c2.email OR c1.name = c2.name);


-- 10. Find the most profitable product category overall.

SELECT 
  p.category, 
  SUM(p.price * oi.quantity) AS profit 
  FROM products p 
  JOIN order_items oi 
  ON p.product_id = oi.product_id 
  GROUP BY p.category
  ORDER BY profit DESC LIMIT 1;



-- 11. Identify customers who have purchased both Electronics and Fashion products.

-- SELECT 
--   c.customer_id,
--   c.name
-- FROM customers c 
-- JOIN  orders o 
-- ON 
--   c.customer_id = o.customer_id  
-- JOIN  order_items oi
--   ON 
--   o.order_id = oi.order_id 
-- JOIN products p
-- ON 
--   oi.product_id = p.product_id
-- GROUP BY c.customer_id, c.name 
-- HAVING COUNT(DISTINCT p.category) >= 2;
  



-- 12. Calculate reorder rate - how many customers placed more than one order


-- ++++



-- 13. Find average number of items per order across all cities

WITH avg_items_cities AS(
  SELECT
  o.order_id,
  o.customer_id,
  SUM(oi.quantity) AS item_total  
  FROM orders o 
  JOIN order_items oi 
  ON o.order_id = oi.order_id
  GROUP BY o.order_id, o.customer_id 
)

SELECT 
  c.city,
  AVG(item_total) AS item_total 
  FROM avg_items_cities atc 
  JOIN customers c 
  ON c.customer_id = atc.customer_id 
  GROUP BY c.city;


-- . Determine which products have been purchased in all cities.



SELECT 
    p.product_id,
    p.product_name,
    p.category
FROM orders o
JOIN customers c 
    ON c.customer_id = o.customer_id
JOIN order_items oi 
    ON oi.order_id = o.order_id
JOIN products p 
    ON p.product_id = oi.product_id
GROUP BY 
    p.product_id,
    p.product_name,
    p.category
HAVING 
    COUNT(DISTINCT c.city) = (
        SELECT COUNT(DISTINCT city) 
        FROM customers
    );



-- Identify high-value customers (90th percentile spenders)


WITH customer_spend AS (
    SELECT 
        c.customer_id,
        c.name,
        SUM(oi.quantity * p.price) AS total_spend
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    GROUP BY c.customer_id, c.name
),
percentile_calc AS (
    SELECT 
        total_spend,
        PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY total_spend) 
            OVER () AS p90
    FROM customer_spend
)
SELECT 
    cs.customer_id,
    cs.name,
    cs.total_spend
FROM customer_spend cs
JOIN percentile_calc pc
    ON cs.total_spend = pc.total_spend
WHERE cs.total_spend >= pc.p90
ORDER BY cs.total_spend DESC;




---- Find average signup-to-first-order gap per city.

WITH first_order AS (
  SELECT 
    o.customer_id,
    MIN(o.order_date) AS first_order_date
  FROM orders o
  GROUP BY o.customer_id
),

signup AS (
  SELECT
    c.customer_id,
    c.city,
    c.signup_date
  FROM customers c
)

SELECT 
  s.city,
  ROUND(AVG(f.first_order_date - s.signup_date), 2) AS avg_days_to_first_order,
  COUNT(*) AS users_count_with_first_order
FROM signup s
JOIN first_order f
  ON s.customer_id = f.customer_id
GROUP BY s.city
ORDER BY s.city;


--  List the top 3 cities with the fastest-growing number of customers year-over-year



WITH yearly AS (
  SELECT 
    city,
    EXTRACT(YEAR FROM signup_date) AS yr,
    COUNT(DISTINCT customer_id) AS customer_count
  FROM customers
  GROUP BY city, EXTRACT(YEAR FROM signup_date)
), 


growth AS (
  SELECT 
    y1.city,
    (y1.customer_count - y0.customer_count) AS yoy_growth
  FROM yearly y1
  JOIN yearly y0
    ON y1.city = y0.city
   AND y1.yr = y0.yr + 1
)

SELECT city, yoy_growth
FROM growth
ORDER BY yoy_growth DESC
LIMIT 3;

-- For each category, find total quantity sold and average price per unit sold.
SELECT 
  p.category, 
  SUM(oi.quantity) AS total_quantiity,
  AVG(oi.item_total * 1.0 / oi.quantity) AS avg_price_per_unit 
FROM 
  products p  
JOIN 
  order_items oi 
ON 
  p.product_id = oi.product_id 
GROUP BY
  p.category

--  Find products that were never ordered.

SELECT 
p.product_name
FROM products p 
WHERE  p.product_id NOT IN (
  SELECT product_id FROM order_items 
)

-- . Calculate profit margin if each product has a 30% cost ratio.


SELECT 
item_total * 70 / 100 
FROM order_items;










  



















