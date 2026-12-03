-- Gidde Electronics - Sales Data Analysis
-- Step 4: SQL Analysis (MySQL)
-- How to run: click inside ONE query, then press Ctrl + Enter.

USE gidde_electronics;

-- Question 1: How big is the business?
-- I count orders, units, revenue, profit and margin. These are my 4 dashboard cards.
SELECT COUNT(DISTINCT Order_ID) AS total_orders,
       SUM(Quantity) AS total_units,
       SUM(Revenue) AS total_revenue,
       SUM(Gross_Profit) AS gross_profit,
       ROUND(100.0 * SUM(Gross_Profit) / SUM(Revenue), 2) AS gross_margin_pct
FROM gidde_sales;


-- Question 2: Which months earn the most?
-- I add up revenue and profit for each month. FIELD() keeps January to December in order.
SELECT Month,
       SUM(Revenue) AS revenue,
       SUM(Gross_Profit) AS profit
FROM gidde_sales
GROUP BY Month
ORDER BY FIELD(Month, 'January', 'February', 'March', 'April', 'May', 'June', 'July',
               'August', 'September', 'October', 'November', 'December');


-- Question 3: Which category brings the most revenue and profit?
-- Besides revenue and profit, I find each category's share and margin.
SELECT Category,
       SUM(Revenue) AS revenue,
       SUM(Gross_Profit) AS profit,
       ROUND(100.0 * SUM(Revenue) / (SELECT SUM(Revenue) FROM gidde_sales), 1) AS revenue_share_pct,
       ROUND(100.0 * SUM(Gross_Profit) / SUM(Revenue), 1) AS margin_pct
FROM gidde_sales
GROUP BY Category
ORDER BY revenue DESC;


-- Question 4: Which 10 products earn the most?
-- A few products usually bring most of the money, so I sort and keep the top 10.
SELECT Product_Name,
       SUM(Quantity) AS units,
       SUM(Revenue) AS revenue
FROM gidde_sales
GROUP BY Product_Name
ORDER BY revenue DESC
LIMIT 10;


-- Question 5: Which region sells the most?
-- I compare the four regions by orders and revenue.
SELECT Region,
       COUNT(DISTINCT Order_ID) AS orders,
       SUM(Revenue) AS revenue
FROM gidde_sales
GROUP BY Region
ORDER BY revenue DESC;


-- Question 6: How much revenue do we lose from Cancelled and Returned orders?
-- I treat every order that is not Delivered as lost revenue.
SELECT Order_Status,
       COUNT(DISTINCT Order_ID) AS orders,
       SUM(Revenue) AS revenue,
       ROUND(100.0 * SUM(Revenue) / (SELECT SUM(Revenue) FROM gidde_sales), 2) AS revenue_pct
FROM gidde_sales
GROUP BY Order_Status
ORDER BY revenue DESC;


-- Question 7: Which category loses the most?
-- For each category, I find what percent of its revenue was Cancelled or Returned.
SELECT Category,
       SUM(Revenue) AS total_revenue,
       SUM(CASE WHEN Order_Status <> 'Delivered' THEN Revenue ELSE 0 END) AS lost_revenue,
       ROUND(100.0 * SUM(CASE WHEN Order_Status <> 'Delivered' THEN Revenue ELSE 0 END) / SUM(Revenue), 2) AS loss_pct
FROM gidde_sales
GROUP BY Category
ORDER BY loss_pct DESC;


-- Question 8: How do customers pay?
-- I count orders for each payment mode and show its share.
SELECT Payment_Mode,
       COUNT(DISTINCT Order_ID) AS orders,
       ROUND(100.0 * COUNT(DISTINCT Order_ID) / (SELECT COUNT(DISTINCT Order_ID) FROM gidde_sales), 1) AS order_share_pct
FROM gidde_sales
GROUP BY Payment_Mode
ORDER BY orders DESC;


-- Question 9: How much does a customer spend per order in each region?
-- Average order value = revenue divided by number of orders.
SELECT Region,
       ROUND(SUM(Revenue) / COUNT(DISTINCT Order_ID), 0) AS avg_order_value
FROM gidde_sales
GROUP BY Region
ORDER BY avg_order_value DESC;


-- Question 10: Who are my top 10 customers?
-- I leave out "Unknown" because it is not one real customer.
SELECT Customer_ID,
       Region,
       COUNT(DISTINCT Order_ID) AS orders,
       SUM(Revenue) AS revenue
FROM gidde_sales
WHERE Customer_ID <> 'Unknown'
GROUP BY Customer_ID, Region
ORDER BY revenue DESC
LIMIT 10;
