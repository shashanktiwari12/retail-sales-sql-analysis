# Retail Sales SQL Analysis

## 📊 Project Overview

This project analyzes retail sales data using **MySQL** to answer 25 real-world business questions.

The analysis focuses on sales performance, profitability, customers, products, categories, cities, states, payment methods, discounts,
and monthly trends.

The project also demonstrates intermediate and advanced SQL techniques including **CTEs, CASE statements, aggregate functions,
window functions, LAG(), cumulative calculations, and moving averages**.

## 🛠️ Tools & Technologies

- MySQL
- MySQL Workbench
- SQL
- GitHub

## 📁 Dataset

The dataset contains retail transaction-level information including:

- Order ID
- Order Date
- Customer ID
- Customer Name
- City
- State
- Category
- Product Name
- Quantity
- Unit Price
- Discount
- Sales
- Profit
- Payment Method

## 🎯 Business Questions

The project answers **25 business questions**, including:

1. Sales and order analysis
2. Category performance
3. Product performance
4. City and state performance
5. Customer analysis
6. Discount analysis
7. Payment method analysis
8. Monthly sales trends
9. 3-month moving average
10. Month-over-month sales growth
11. Repeat customer analysis
12. Sales contribution analysis
13. Cumulative sales percentage
14. Top 80% sales contribution
15. Category-level profitability
16. Discount-level profitability
17. Product-level profitability
18. Monthly performance
19. Repeat customer percentage
20. Month-over-month growth
21. Discount performance
22. Product performance
23. Product-level sales and profit
24. Payment method performance
25. State-level sales and profitability

## 🧠 SQL Concepts Used

- `SELECT`
- `WHERE`
- `GROUP BY`
- `ORDER BY`
- Aggregate Functions
  - `SUM()`
  - `COUNT()`
  - `AVG()`
- `ROUND()`
- `CASE WHEN`
- Common Table Expressions (CTEs)
- Window Functions
- `SUM() OVER()`
- `LAG()`
- Running / Cumulative Totals
- Percentage Calculations
- Moving Averages
- Month-over-Month Growth
- `NULLIF()`
- Date Functions
- Multi-step SQL analysis

## 📈 Key Analysis Examples

### Monthly Sales & Moving Average

A 3-month moving average was calculated to smooth short-term fluctuations in monthly sales.

### Month-over-Month Growth

Monthly sales were compared with the previous month's sales using the `LAG()` window function.

### Cumulative Sales Contribution

Products were ranked by total sales and cumulative sales percentage was calculated to identify the products contributing to
approximately 80% of total sales.

### Customer Retention

Customers were analyzed based on their number of orders to identify repeat customers and calculate the repeat-customer percentage.

## 📂 Project Files

- `01_retail_sales.sql` — SQL queries for all 25 business questions

## 🚀 Learning Outcome

This project helped strengthen practical SQL skills by applying SQL concepts to real-world business problems rather than focusing
only on isolated syntax examples.

The analysis demonstrates how SQL can be used to transform transactional data into meaningful business insights.

## 👤 Author

**Shashank Tiwari**

GitHub: [shashanktiwari12](https://github.com/shashanktiwari12)
