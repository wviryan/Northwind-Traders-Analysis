
--------- SCHEMA CREATION ---------
CREATE TABLE Orders(
	order_id INT PRIMARY KEY,
	customer_id VARCHAR(50),
	employee_id INT,
	order_date DATE,
	required_date DATE,
	shipped_date DATE,
	shipper_id INT,
	freight DECIMAL(10,2)
);

CREATE TABLE Products (
	product_id INT PRIMARY KEY,
	product_name VARCHAR(50),
	quantity_per_unit VARCHAR(50),
	unit_price DECIMAL(10,2),
	discontinued INT,
	category_id INT
);

CREATE TABLE Shippers(
	shipper_id INT PRIMARY KEY,
	company_name VARCHAR(50)
);

CREATE TABLE Customers(
	customer_id VARCHAR(50) PRIMARY KEY,
	company_name VARCHAR(50),
	contact_name VARCHAR(50),
	contact_title VARCHAR(50),
	city VARCHAR(50),
	country VARCHAR(50)
);

CREATE TABLE Order_Details(
	order_id INT,
	product_id INT,
	unit_price DECIMAL(10,2),
	quantity INT,
	discount DECIMAL(10,2)
);

CREATE TABLE Employees(
	employee_id INT PRIMARY KEY,
	employee_name VARCHAR(50),
	title VARCHAR(50),
	city VARCHAR(50),
	country VARCHAR(50),
	reports_to INT
);

CREATE TABLE Categories(
	category_id INT PRIMARY KEY,
	category_name VARCHAR(50),
	description TEXT
);

--------- DATA LOADING ---------
/*
	Update file paths below to match your local directory
*/
COPY Orders
FROM 'C:\mobdata\orders.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252');

COPY Products
FROM 'C:/mobdata/products.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252');

COPY Shippers
FROM 'C:\mobdata\shippers.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252');

COPY Customers
FROM 'C:\mobdata\customers.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252');

COPY Order_Details
FROM 'C:\mobdata\order_details.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252');

COPY Employees
FROM 'C:\mobdata\employees.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252');

COPY Categories
FROM 'C:\mobdata\categories.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252');

--------- FOREIGN KEYS ---------
ALTER TABLE Orders
    ADD CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_employee FOREIGN KEY (employee_id) REFERENCES Employees(employee_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_shipper FOREIGN KEY (shipper_id) REFERENCES Shippers(shipper_id) ON DELETE CASCADE;

ALTER TABLE Order_Details
    ADD CONSTRAINT fk_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE;

--------- DATA CLEANING ---------
/*
	Duplicate check not required due to existence of primary keys.
	Postgres enforces uniqueness at insert time.
*/

--------- DATA CLEANING: ORDERS ---------
SELECT COUNT(*) AS number_of_entries
FROM Orders;

SELECT *
FROM Orders
WHERE  customer_id IS NULL
	OR employee_id IS NULL
	OR order_date IS NULL
	OR shipped_date IS NULL
	OR required_date IS NULL
	OR shipper_id IS NULL
	OR freight IS NULL;

-- Removing orders that are not shipped yet
DELETE
FROM Orders
WHERE shipped_date IS NULL;

--------- DATA CLEANING: ORDER DETAILS ---------
SELECT COUNT(*) AS number_of_entries
FROM Order_Details;

SELECT *
FROM Order_Details
WHERE  order_id IS NULL
	OR product_id IS NULL
	OR unit_price IS NULL
	OR quantity IS NULL
	OR discount IS NULL;

--------- DATA CLEANING: CUSTOMERS ---------
SELECT COUNT(*) AS number_of_entries
FROM Customers;

SELECT *
FROM Customers
WHERE  company_name IS NULL
	OR contact_name IS NULL
	OR contact_title IS NULL
	OR city IS NULL
	OR country IS NULL;

--------- DATA CLEANING: PRODUCTS ---------
SELECT COUNT(*) AS number_of_entries
FROM Products;

SELECT *
FROM Products
WHERE  product_name IS NULL
	OR quantity_per_unit IS NULL
	OR unit_price IS NULL
	OR discontinued IS NULL
	OR category_id IS NULL;

--------- DATA CLEANING: CATEGORIES ---------
SELECT COUNT(*) AS number_of_entries
FROM Categories;

SELECT *
FROM Categories
WHERE  category_name IS NULL
	OR description IS NULL;

--------- DATA CLEANING: EMPLOYEES ---------
SELECT COUNT(*) AS number_of_entries
FROM Employees;

/*
	reportsTo IS NULL means the employee is a manager.
	Therefore, it is not included.
*/
SELECT *
FROM Employees
WHERE  employee_name IS NULL
	OR title IS NULL
	OR city IS NULL
	OR country IS NULL;

--------- DATA CLEANING: SHIPPERS ---------
SELECT COUNT(*) AS number_of_entries
FROM Shippers;

SELECT *
FROM Shippers
WHERE company_name IS NULL;

--------- ANALYSIS ---------
-- Q1: What percentage of orders were shipped late?
SELECT
	ROUND(
		100.00 * COUNT(*) FILTER(WHERE shipped_date > required_date) / COUNT(*),
		2
	) AS percentage_of_late_shipped_orders
FROM Orders;

-- Q2: Which employees generated the highest total revenue?
WITH Revenue AS (
	SELECT
		order_id,
		SUM(unit_price * quantity * (1 - discount)) AS revenue_per_order
	FROM Order_Details
	GROUP BY order_id
)
SELECT
	o.employee_id,
	e.employee_name,
	ROUND(SUM(r.revenue_per_order), 2) AS revenue_generated
FROM Orders o
LEFT JOIN Revenue r 
	ON o.order_id = r.order_id
LEFT JOIN Employees e
	ON o.employee_id = e.employee_id
GROUP BY o.employee_id, e.employee_name
ORDER BY revenue_generated DESC
LIMIT 5;

-- Q3: Which product categories generated the most revenue?
WITH PerProduct AS (
	SELECT
		d.product_id,
		p.category_id,
		SUM(d.unit_price * quantity * (1 - discount)) AS revenue_per_product
	FROM Order_Details d
	JOIN Products p
		ON d.product_id = p.product_id
	GROUP BY d.product_id, p.category_id
)
SELECT
	c.category_name AS category,
	ROUND(SUM(revenue_per_product), 2) AS revenue_generated
FROM PerProduct p
LEFT JOIN Categories c
	ON p.category_id = c.category_id
GROUP BY p.category_id, c.category_name
ORDER BY revenue_generated DESC
LIMIT 5;

-- Q4: Which shipper has the highest average transit time for late deliveries?
SELECT
	o.shipper_id,
	s.company_name,
	ROUND(AVG(shipped_date - required_date) FILTER (WHERE shipped_date > required_date), 2) AS average_days_late,
	ROUND(
		100.0 * COUNT(*) FILTER (WHERE required_date < shipped_date) / COUNT(shipped_date),
		2) AS percentage_of_fail,
	COUNT(*) AS total_operations
FROM Orders o
LEFT JOIN Shippers s
	ON o.shipper_id = s.shipper_id 
GROUP BY o.shipper_id, s.company_name;

-- Q5: Who are the top 5 customers by total revenue?
SELECT
	o.customer_id,
	c.company_name,
	ROUND(SUM(unit_price * quantity * (1 - discount)), 2) AS revenue
FROM Orders o
LEFT JOIN Order_Details d
	ON o.order_id = d.order_id
LEFT JOIN Customers c
	ON o.customer_id = c.customer_id
GROUP BY o.customer_id, c.company_name
ORDER BY revenue DESC
LIMIT 5;

-- Bonus: How much discounts affect sales?
SELECT
	ROUND(
		COUNT(*) FILTER(WHERE d.discount > 0) * 100.00 / COUNT(*),
		2
	) AS percentage_of_discounted_sales
FROM Order_Details d;

-- Q6: What is the total net revenue?
/*
	Products table has a unit price feature
	However, whether it's a production cost or constant price is not defined in the data dictionary
	Therefore, total profit can't be calculated
*/
WITH RevByOrder AS (
	SELECT
		-- Note: freight in this dataset represents shipping cost
		SUM(d.unit_price * quantity * (1 - discount)) - o.freight AS net_revenue_after_freight
	FROM Orders o
	LEFT JOIN Order_Details d
		ON o.order_id = d.order_id
	GROUP BY o.order_id
)
SELECT
	ROUND(SUM(net_revenue_after_freight), 2) AS total_net_revenue_after_freight
FROM RevByOrder;

-- Q7: What is the overall late shipment rates for shippers?
SELECT
	s.company_name,
	ROUND(100.00 * COUNT(*) FILTER(WHERE o.required_date < o.shipped_date) / COUNT(o.order_id), 2) AS delay_rate
FROM Orders o
LEFT JOIN Shippers s
	ON o.shipper_id = s.shipper_id
GROUP BY o.shipper_id, s.company_name
ORDER BY delay_rate DESC;

-- Q8: What is the average lead time of shippers for successfully fulfilled orders?
-- Assumption: Shipped date is the delivery date
-- Assumption: no production time
SELECT
	company_name,
	ROUND(
		AVG(shipped_date - order_date) FILTER(WHERE shipped_date <= required_date),
		2
	) AS lead_time
FROM Orders o
LEFT JOIN Shippers s
	ON o.shipper_id = s.shipper_id
GROUP BY o.shipper_id, company_name;