-- ==================================================
-- ========= SQL Project : Retail Sales
-- ==================================================

-- Creating a duplicate blank table with similar structure
CREATE TABLE retail_sales_staging
LIKE retail_sales;

SELECT *
FROM retail_sales_staging;

-- Copying and adding data from original table into our staging table

INSERT retail_sales_staging
SELECT *
FROM retail_sales;

-- Lets Run few exploratory queries

SELECT COUNT(*)
FROM retail_sales_staging;

SELECT MIN(order_date), MAX(order_date)
FROM retail_sales_staging;

SELECT COUNT(DISTINCT customer_name)
FROM retail_sales_staging;

SELECT category, ROUND(SUM(sales)) AS Total_Sales
FROM retail_sales_staging
GROUP BY category;

-- ===========================================================
-- Step 1: Data Quality Check 
-- ===========================================================

-- Checking Total rows
SELECT COUNT(*)
FROM retail_sales_staging;

-- Lets analyze the data
SELECT *
FROM retail_sales_staging
LIMIT 10;

-- Checking for Null values
SELECT *
FROM retail_sales_staging
WHERE order_id IS NULL;

SELECT *
FROM retail_sales_staging
WHERE order_date IS NULL;

SELECT *
FROM retail_sales_staging
WHERE customer_id IS NULL;

SELECT *
FROM retail_sales_staging
WHERE customer_name IS NULL;

SELECT *
FROM retail_sales_staging
WHERE category IS NULL;

SELECT *
FROM retail_sales_staging
WHERE sales IS NULL;

SELECT *
FROM retail_sales_staging
WHERE profit IS NULL;

SELECT *
FROM retail_sales_staging
WHERE quantity IS NULL;

-- Checking for negative values
SELECT *
FROM retail_sales_staging
WHERE quantity < 0 OR unit_price < 0 OR sales < 0;

-- Lets Check for duplicate Order IDs

SELECT order_id, COUNT(*)
FROM retail_sales_staging
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT *
FROM retail_sales_staging;


-- Checking unique payment methods
SELECT DISTINCT payment_method
FROM retail_sales_staging;

-- Checking unique states
SELECT DISTINCT state
FROM retail_sales_staging;

-- Check date range
SELECT MIN(order_date) AS earliest_order,
MAX(order_date) AS latest_order
FROM retail_sales_staging;


-- ===============================================
-- Exploratory Data Analysis
-- ===============================================

-- Business Question 1. Which category generated the highest total sales and profit

SELECT category, ROUND(SUM(sales), 2) AS Total_Sales, ROUND(SUM(profit), 2) AS Total_Profit
FROM retail_sales_staging
GROUP BY category
ORDER BY Total_sales DESC;


-- Business Question 2. Which are the Top 10 products by Total Sales

SELECT product_name, ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY product_name
ORDER BY Total_Sales DESC LIMIT 10;


-- Business Question 3. Which state generated the highest revenue and profit

SELECT state, ROUND(SUM(sales), 2) AS Total_Revenue, ROUND(SUM(profit), 2) AS Total_Profit
FROM retail_sales_staging
GROUP BY state
ORDER BY Total_Revenue DESC
LIMIT 1;

-- Business Question 4. Which payment method is the most popular, and what are the total sales through each payment method?

SELECT payment_method, COUNT(*) AS Total_Orders, ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY payment_method
ORDER BY Total_Sales DESC;


-- Business Question 5. Rank all products based on total sales (highest sales gets Rank 1).

SELECT product_name, ROUND(SUM(sales), 2) AS Total_Sales, 
RANK() OVER(ORDER BY SUM(sales) DESC) AS Sales_Rank
FROM retail_sales_staging
GROUP BY product_name;


-- Business Question 6. Find the top-selling product in each category

WITH Product_Sales AS
(
SELECT category, product_name, SUM(sales) AS Total_Sales
FROM retail_sales_staging
GROUP BY category, product_name
),
Ranked_Products AS
(
SELECT category, product_name, ROUND(Total_Sales, 2) AS Total_Sales,
RANK() OVER(PARTITION BY category ORDER BY Total_Sales DESC) AS Sales_Rank
FROM Product_Sales
)
SELECT *
FROM Ranked_Products
WHERE Sales_Rank = 1;


-- Business Question 7. Monthly Sales Trend

SELECT 	YEAR(order_date) AS Year, MONTH(order_date) AS Month, COUNT(*) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales, ROUND(SUM(profit), 2) AS Total_Profit
FROM retail_sales_staging
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY Year, Month;


-- Business Question 8. Month-over-Month (MoM) Sales Growth

WITH MonthlySales AS
(
SELECT DATE_FORMAT(order_date, '%Y-%m') AS Order_Month,
ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY Order_Month 
),
MonthlyGrowth AS
(
SELECT Order_Month, Total_Sales,
LAG(Total_Sales) OVER(ORDER BY Order_Month) AS Previous_Month_Sales
FROM MonthlySales
)
SELECT Order_Month, Total_Sales, Previous_Month_Sales,
ROUND(Total_Sales - Previous_Month_Sales, 2) AS Sales_Difference,
ROUND(((Total_Sales - Previous_Month_Sales)/Previous_Month_Sales)*100, 2)
AS Growth_Percentage
FROM MonthlyGrowth
ORDER BY Order_Month;


-- Business Question 9. Rolling (cumulative) Revenue

WITH MonthlySales AS
(
SELECT
DATE_FORMAT(order_date, '%Y-%m') AS Order_Month,
ROUND(SUM(sales), 2) AS Monthly_Sales
FROM retail_sales_staging
GROUP BY  Order_Month
)
SELECT Order_Month, Monthly_Sales,
ROUND(SUM(Monthly_Sales) OVER (ORDER BY Order_Month), 2) AS Running_Total_Sales
FROM MonthlySales
ORDER BY order_month;


-- Business Question 10. Identify Top 3 customers (by total sales) in every state

WITH CustomerSales AS
(
SELECT state, customer_id, customer_name,
ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY state, customer_id, customer_name
), RankedCustomers AS
(
SELECT state, customer_id, customer_name, Total_Sales,
RANK() OVER(PARTITION BY state ORDER BY Total_Sales DESC) AS Customer_Rank
FROM CustomerSales
)
SELECT state, customer_id, customer_name, Total_Sales, Customer_Rank
FROM RankedCustomers
WHERE Customer_Rank <= 3
ORDER BY state, Customer_Rank;


-- Business Question 11. Customer Segmentation based on spending (High, medium and low)

WITH CustomerSales AS
(
SELECT customer_id, customer_name, 
ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY customer_id, customer_name
)
SELECT customer_id, customer_name, Total_Sales,
CASE
	WHEN  Total_Sales >= 50000 THEN 'High Value'
	WHEN Total_Sales >= 20000 THEN 'Medium Value'
	ELSE 'Low Value'
END AS Customer_Segment
FROM CustomerSales
ORDER BY Total_Sales DESC;


-- Business Question 12. Top 5 most profitable products

SELECT product_name, SUM(quantity) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales,
ROUND(SUM(profit), 2) AS Total_Profit,
ROUND((SUM(profit)/SUM(sales))*100, 2) AS Profit_Margin
FROM retail_sales_staging
GROUP BY product_name
ORDER BY Total_Profit DESC
LIMIT 5;


-- Business Question 13. Most Profitable city based on Total Profit and Profit Margin

SELECT city, COUNT(*) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales,
ROUND(SUM(profit), 2) AS Total_Profit,
ROUND((SUM(profit)/SUM(sales))*100, 2) AS Profit_Margin
FROM retail_sales_staging
GROUP BY city
ORDER BY Profit_Margin DESC;


-- Business Question 14. Top selling product in each city

WITH ProductSales AS
(
SELECT city, product_name, COUNT(*) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY city, product_name
), RankedProducts AS
(
SELECT city, product_name, Total_Orders, Total_Sales,
RANK() OVER(PARTITION By city ORDER BY Total_Sales DESC) AS Product_Rank
FROM ProductSales
)
SELECT city, product_name, Total_Orders, Total_Sales
FROM RankedProducts
WHERE Product_Rank = 1
ORDER BY city;


-- Business Question 15. Average Order Value by category

SELECT category, 
COUNT(*) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales,
ROUND(SUM(profit), 2) AS Total_Profit,
ROUND(SUM(sales)/COUNT(*), 2) AS Average_Order_Value,
ROUND((SUM(profit)/SUM(sales))*100, 2) AS Profit_Margin
FROM retail_sales_staging
GROUP BY category
ORDER BY Average_Order_Value DESC;


-- Business Question 16. Find the customers who haven't made a purchase for more than 90 days before the
--                       latest order date in the dataset

WITH CustomerActivity AS
(
SELECT customer_id, customer_name,
MAX(order_date) AS Last_Order_Date,
ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY customer_id, customer_name
),
LatestDate AS
(
SELECT MAX(order_date) AS Latest_Order_Date
FROM retail_sales_staging
)
SELECT customer_id, customer_name,
Last_Order_Date,
DATEDIFF(Latest_Order_Date, Last_Order_Date) AS Days_Since_Last_Order,
Total_Sales
FROM CustomerActivity
CROSS JOIN LatestDate
WHERE DATEDIFF(Latest_Order_Date, Last_Order_Date) > 90
ORDER BY Days_Since_Last_Order DESC;


-- Business Question 17. Classify products based on their contribution to Total Revenue

WITH ProductSales AS
(
SELECT product_name, ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
GROUP BY product_name
),
SalesPercentage AS
(
SELECT product_name, Total_Sales,
ROUND((Total_Sales/SUM(Total_Sales) OVER())*100, 2) AS Sales_Percentage
FROM ProductSales
),
CumulativeSales AS
(
SELECT product_name, Total_Sales, Sales_Percentage,
ROUND(SUM(Sales_Percentage) OVER(ORDER BY Total_Sales DESC
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS Cumulative_Sales_Pecentage
FROM SalesPercentage
)
SELECT product_name, Total_Sales, Sales_Percentage, Cumulative_Sales_Pecentage,
CASE
	WHEN Cumulative_Sales_Pecentage <= 70 THEN 'A'
    WHEN Cumulative_Sales_Pecentage <= 90 THEN 'B'
    ELSE 'C'
END AS ABC_Category
FROM CumulativeSales
ORDER BY Total_Sales DESC;



-- Business Question 18. Which Products collectively generate the first 80% of total sales
--                       Pareto Analysis (80/20 Rule)


WITH ProductSales AS
(
SELECT product_name, ROUND(SUM(sales), 2) AS Total_Sales
FROM retail_sales_staging
 GROUP BY product_name
),
SalesPercentage AS
(
SELECT product_name, Total_Sales,
ROUND((Total_Sales/SUM(Total_Sales) OVER())*100, 2) AS Sales_Percentage
FROM ProductSales
),
CumulativeSales AS
(
SELECT product_name, Total_Sales, Sales_Percentage,
ROUND(SUM(Sales_Percentage) OVER(ORDER BY Total_Sales DESC
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS Cumulative_Sales_Pecentage
FROM SalesPercentage
)
SELECT product_name, Total_Sales, Sales_Percentage,
Cumulative_Sales_Pecentage,
CASE
	WHEN Cumulative_Sales_Pecentage <= 80 THEN 'Yes'
    ELSE 'No'
END AS Top_80
FROM CumulativeSales
ORDER BY Total_Sales DESC;


-- Business Question 19. 3 Months moving average Sales
--  Management wants to smooth out short-term fluctuations and understand the underlying sales trend

WITH MonthlySales AS
(
SELECT DATE_FORMAT(order_date, '%Y-%m') AS Order_Month,
ROUND(SUM(sales), 2) AS Monthly_Sales
FROM retail_sales_staging
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT Order_Month, Monthly_Sales,
ROUND(AVG(Monthly_Sales)
OVER(ORDER BY Order_Month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS Moving_3_Month_Avg
FROM MonthlySales
ORDER BY Order_Month; 



-- Business Question 20. Month-Over-Month Sales Growth
-- Understanding how sales growth or decline compared with the previous month

WITH MonthlySales AS
(
SELECT DATE_FORMAT(order_date, '%Y-%m') AS Order_Month,
ROUND(SUM(sales), 2) AS Monthly_Sales
FROM retail_sales_staging
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
PreviousMonthSales AS
(
SELECT Order_Month, Monthly_Sales,
LAG(Monthly_Sales) OVER(ORDER BY Order_Month) AS Previous_Month_Sales
FROM MonthlySales
)
SELECT Order_Month, Monthly_Sales, Previous_Month_Sales,
ROUND((Monthly_Sales - Previous_Month_Sales)/ NULLIF(Previous_Month_Sales, 0)*100, 2) AS MoM
FROM PreviousMonthSales
ORDER BY Order_Month;


-- Business Question 21. Repeat Customer Analysis
-- How many are repeat customers and what % of the customer base has purchased more than once

WITH CustomerOrders AS
(
SELECT customer_id, customer_name,
COUNT(DISTINCT order_id) AS Total_Orders
FROM retail_sales_staging
GROUP BY customer_id, customer_name
),
CustomerSummary AS
(
SELECT COUNT(*) AS Total_Customers,
SUM(CASE WHEN Total_Orders >= 2 THEN 1 ELSE 0 END) AS Repeat_Customers
FROM CustomerOrders
)
SELECT Total_Customers, Repeat_Customers,
ROUND((Repeat_Customers/Total_Customers)*100, 2) AS Repeat_Customer_Percentage
FROM CustomerSummary;


-- Business Question 22. Does giving larger discounts reduce profit margins?

SELECT discount, COUNT(*) AS Total_Orders, ROUND(SUM(sales), 2) AS Total_Sales,
ROUND(SUM(profit), 2) AS Total_Profit,
ROUND((SUM(profit)/SUM(sales))*100, 2) AS Profit_Margin
FROM retail_sales_staging
GROUP BY discount
ORDER BY Profit_Margin DESC;


-- Business Question 23.  Which product generates the most sales and profit

SELECT product_name, COUNT(*) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales, ROUND(SUM(profit), 2) AS Total_Profit,
ROUND((SUM(profit)/SUM(sales))*100, 2) AS Profit_Margin
FROM retail_sales_staging
GROUP BY product_name
ORDER BY Total_Profit DESC;


-- Business Question 24. Which payment method generates the highest total sales and profit 

SELECT payment_method, COUNT(*) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales, ROUND(SUM(profit), 2) AS Total_Profit,
ROUND((SUM(profit)/SUM(sales))*100, 2) AS Profit_Margin
FROM retail_sales_staging
GROUP BY payment_method
ORDER BY Total_Profit DESC;


-- Business Question 25. Which state has the highest total sales, total profit, and profit margin

SELECT state, COUNT(*) AS Total_Orders,
ROUND(SUM(sales), 2) AS Total_Sales, ROUND(SUM(profit), 2) AS Total_Profit,
ROUND((SUM(profit)/SUM(sales))*100, 2) AS Profit_Margin
FROM retail_sales_staging
GROUP BY state
ORDER BY Total_Profit DESC;















