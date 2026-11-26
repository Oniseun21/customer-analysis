-- =====================================================
-- CUSTOMER ANALYSIS PROJECT
-- Database: sales_analysis
-- Table: sales_performance_cleaned
-- Tools: MySQL and Power BI
-- =====================================================

USE sales_analysis;


-- 1. TOTAL NUMBER OF CUSTOMERS

SELECT
    COUNT(DISTINCT Customer_ID) AS Total_Customers
FROM sales_performance_cleaned;


-- 2. REPEAT CUSTOMERS

SELECT
    COUNT(*) AS Repeat_Customers
FROM (
    SELECT Customer_ID
    FROM sales_performance_cleaned
    GROUP BY Customer_ID
    HAVING COUNT(*) > 1
) AS repeat_buyers;


-- 3. TOTAL REVENUE PER CUSTOMER

SELECT
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    ROUND(SUM(Sales), 2) AS Total_Revenue,
    ROUND(
        SUM(Sales) / COUNT(DISTINCT Customer_ID), 2
    ) AS Average_Revenue_Per_Customer
FROM sales_performance_cleaned;


-- 4. TOP 10 CUSTOMERS BY TOTAL SPENDING

SELECT
    Customer_ID,
    Customer_Name,
    COUNT(*) AS Total_Orders,
    SUM(Sales) AS Total_Spending,
    ROUND(AVG(Sales), 2) AS Average_Order_Value
FROM sales_performance_cleaned
GROUP BY Customer_ID, Customer_Name
ORDER BY Total_Spending DESC
LIMIT 10;


-- 5. CUSTOMER SEGMENTATION

SELECT
    CASE
        WHEN Order_Count = 1 THEN 'One-time Customer'
        WHEN Order_Count BETWEEN 2 AND 5 THEN 'Occasional Customer'
        WHEN Order_Count BETWEEN 6 AND 10 THEN 'Regular Customer'
        ELSE 'Frequent Customer'
    END AS Customer_Segment,
    COUNT(*) AS Number_of_Customers
FROM (
    SELECT
        Customer_ID,
        COUNT(*) AS Order_Count
    FROM sales_performance_cleaned
    GROUP BY Customer_ID
) AS customer_orders
GROUP BY Customer_Segment
ORDER BY Number_of_Customers DESC;


-- 6. REVENUE BY CUSTOMER SEGMENT

SELECT
    CASE
        WHEN Order_Count = 1 THEN 'One-time Customer'
        WHEN Order_Count BETWEEN 2 AND 5 THEN 'Occasional Customer'
        WHEN Order_Count BETWEEN 6 AND 10 THEN 'Regular Customer'
        ELSE 'Frequent Customer'
    END AS Customer_Segment,
    COUNT(*) AS Number_of_Customers,
    ROUND(SUM(Total_Spending), 2) AS Total_Revenue
FROM (
    SELECT
        Customer_ID,
        COUNT(*) AS Order_Count,
        SUM(Sales) AS Total_Spending
    FROM sales_performance_cleaned
    GROUP BY Customer_ID
) AS customer_summary
GROUP BY Customer_Segment
ORDER BY Total_Revenue DESC;


-- 7. MONTHLY CUSTOMER ACTIVITY AND REVENUE

SELECT
    DATE_FORMAT(
        STR_TO_DATE(Order_Date, '%d-%m-%y'),
        '%Y-%m'
    ) AS Sales_Month,
    COUNT(DISTINCT Customer_ID) AS Active_Customers,
    COUNT(*) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Revenue
FROM sales_performance_cleaned
GROUP BY Sales_Month
ORDER BY Sales_Month;


-- 8. TOP CUSTOMERS BY ORDER FREQUENCY

SELECT
    Customer_ID,
    COUNT(DISTINCT Order_ID) AS Total_Orders
FROM sales_performance_cleaned
GROUP BY Customer_ID
ORDER BY Total_Orders DESC
LIMIT 10;


-- 9. SPENDING BY CUSTOMER 0487

SELECT
    Customer_ID,
    SUM(Sales) AS Total_Spending
FROM sales_performance_cleaned
WHERE Customer_ID = '0487'
GROUP BY Customer_ID;


-- 10. LATEST ORDER DATE

SELECT
    MAX(STR_TO_DATE(Order_Date, '%d-%m-%y'))
    AS Latest_Order_Date
FROM sales_performance_cleaned;


-- 11. POTENTIALLY INACTIVE CUSTOMERS

SELECT
    Customer_ID,
    MAX(STR_TO_DATE(Order_Date, '%d-%m-%y'))
    AS Last_Purchase_Date
FROM sales_performance_cleaned
GROUP BY Customer_ID
HAVING Last_Purchase_Date < '2026-04-01'
ORDER BY Last_Purchase_Date ASC;


-- 12. REVENUE FROM POTENTIALLY INACTIVE CUSTOMERS

SELECT
    ROUND(SUM(s.Sales), 2)
    AS Revenue_From_Inactive_Customers
FROM sales_performance_cleaned s
JOIN (
    SELECT Customer_ID
    FROM sales_performance_cleaned
    GROUP BY Customer_ID
    HAVING MAX(STR_TO_DATE(Order_Date, '%d-%m-%y'))
        < '2026-04-01'
) AS inactive
ON s.Customer_ID = inactive.Customer_ID;


-- 13. HIGHEST AVERAGE SPENDING PER ORDER

SELECT
    Customer_ID,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Spending,
    ROUND(
        SUM(Sales) / COUNT(DISTINCT Order_ID), 2
    ) AS Average_Spending_Per_Order
FROM sales_performance_cleaned
GROUP BY Customer_ID
HAVING COUNT(DISTINCT Order_ID) >= 2
ORDER BY Average_Spending_Per_Order DESC
LIMIT 10;


-- 14. TOP 10 CUSTOMERS BY REVENUE CONTRIBUTION

SELECT
    Customer_ID,
    ROUND(SUM(Sales), 2) AS Total_Spending,
    ROUND(
        SUM(Sales) * 100 /
        (SELECT SUM(Sales)
         FROM sales_performance_cleaned),
        2
    ) AS Revenue_Percentage
FROM sales_performance_cleaned
GROUP BY Customer_ID
ORDER BY Total_Spending DESC
LIMIT 10;
