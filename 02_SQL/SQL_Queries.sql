USE Primeor_Solutions_Project;

-- 1) Top 10 profitable products
SELECT	TOP 10
		product_name , 
		CAST(SUM(profit) AS decimal(10,2)) AS Total_profit
FROM Orders
GROUP BY product_name 
ORDER BY Total_profit DESC;

-- 2) Top 10 customers by sales 
SELECT	TOP 10
		customer_name , 
		SUM(sales) AS Total_sales
FROM Orders
GROUP BY customer_name 
ORDER BY Total_sales DESC;

-- 3) Region-wise total sales 
SELECT	region , 
		SUM(sales) AS Total_sales
FROM Orders
GROUP BY region 
ORDER BY Total_sales DESC;

-- 4) Category-wise average profit 
SELECT	category,
		CAST(AVG(profit) AS decimal(10,2)) AS average_profit
FROM Orders
GROUP BY category
ORDER BY average_profit DESC;

-- 5) Highest discount category 
SELECT	category,
		CAST(AVG(discount)*100 AS decimal(10,2)) AS average_discount
FROM Orders
GROUP BY category
ORDER BY average_discount DESC;

-- 6) Orders with negative profit 
SELECT order_id , product_name,category , sub_category , sales , profit
FROM Orders
WHERE profit < 0
ORDER BY profit ASC;

SELECT	COUNT(*) AS number_of_negative_rows,
		COUNT(DISTINCT order_id) AS number_of_negative_orders
FROM orders WHERE profit < 0;

-- 7) Monthly sales trend 
SELECT	FORMAT(order_date,'MMMM yyy') AS month,
		SUM(sales) AS total_sales
FROM orders
GROUP BY YEAR(order_date),
		MONTH(order_date),
		FORMAT(order_date,'MMMM yyy')
ORDER BY YEAR(order_date),
		MONTH(order_date);

-- 8) Market-wise revenue analysis
SELECT market , SUM(SALES) AS revenue
FROM orders
GROUP BY market
ORDER BY revenue DESC;

-- 9) Top-performing sub-categories
SELECT	sub_category ,
		SUM(sales) AS total_sales,
		SUM(profit) AS total_profit ,
		COUNT(DISTINCT(order_id)) AS total_orders
FROM Orders
GROUP BY sub_category
ORDER BY total_sales DESC , total_profit DESC; 

-- 10) Ship mode usage analysis
SELECT	ship_mode,
		COUNT(*)                 AS rows_count,
		COUNT(DISTINCT order_id) AS orders_count,
		CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders) AS decimal(10,1)) AS pct_of_rows,
		CAST(AVG(shipping_cost) AS decimal(10,2)) AS average_shipping_cost
FROM orders
GROUP BY ship_mode
ORDER BY rows_count DESC;

--------------------- short insights -------------------------------------
--1) Top products
--	 Cisco Smart Phone Full Size, Motorola Smart Phone Full Size,
--	 Nokia Smart Phone Full Size and Canon imageCLASS 2200 Advanced Copier
--	 are in the top 5 by sales and the top 10 by profit.
--	 Apple Smart Phone Full Size is #1 in sales but only #26 in profit
WITH p AS (
    SELECT product_name, SUM(sales) AS total_sales, SUM(profit) AS total_profit
    FROM orders GROUP BY product_name
)
SELECT TOP 5 product_name, total_sales,
       CAST(total_profit AS decimal(12,2)) AS total_profit,
       RANK() OVER (ORDER BY total_sales  DESC) AS sales_rank,
       RANK() OVER (ORDER BY total_profit DESC) AS profit_rank
FROM p
ORDER BY sales_rank;

--------------------------------------------------------------------------
--2) Loss-making sub-category
--	Tables is the only loss-making sub-category (about -64,113 total profit)

--------------------------------------------------------------------------
--3) Least profitable category
--	 Furniture has the lowest total profit (about 286K) and the lowest
--	 profit margin (6.97%), while it also has the highest average
--	 discount (16.80%)

SELECT category, SUM(sales) AS total_sales,
       CAST(SUM(profit) AS decimal(12,2)) AS total_profit,
       CAST(100.0 * SUM(profit) / SUM(sales) AS decimal(5,2)) AS margin_pct,
       CAST(AVG(profit) AS decimal(10,2)) AS avg_profit,
       CAST(AVG(discount) * 100 AS decimal(10,2)) AS avg_discount_pct
FROM orders GROUP BY category ORDER BY total_profit;

--------------------------------------------------------------------------
--4) Market revenue
--	 APAC is the highest market with 3,581,785 revenue (28.3% of total)
--	 and 29.8% of total profit

SELECT market, SUM(sales) AS revenue,
       CAST(100.0 * SUM(sales)  / (SELECT SUM(sales)  FROM orders) AS decimal(5,1)) AS pct_of_sales,
       CAST(SUM(profit) AS decimal(12,2)) AS total_profit,
       CAST(100.0 * SUM(profit) / (SELECT SUM(profit) FROM orders) AS decimal(5,1)) AS pct_of_profit
FROM orders GROUP BY market ORDER BY revenue DESC;
--------------------------------------------------------------------------
--5) Segment
--	 Consumer makes the most profit, sales and number of orders, but average
--	 sales (about 496) and profit (about 57) per order are almost the same
--	 across all segments

--------------------------------------------------------------------------
--6) Most used shipping mode
--   Standard Class is the most used shipping mode (30,764 rows, 60.0%)
--------------------------------------------------------------------------

