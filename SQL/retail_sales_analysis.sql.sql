USE [Sales_Retail_II];
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

select * from clean_Sales_Data;

select COLUMN_NAME,DATA_TYPE from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME='clean_Sales_Data';

/* Total Revenue */
select sum(Revenue) as Total_revenue
from clean_Sales_Data

--Monthly Sales Revenue
select Month_Name,Sum(Revenue) 
from clean_Sales_Data
group by Month_name

--Top 10 Products by Revenue
select top 10 description,Sum(Revenue) as Revenue_For_Product
from clean_Sales_Data
group by description
order by Revenue_For_Product Desc

--Top 10 Customers by Spend
select top 10 Customer_ID,sum(Revenue) as Customer_Spent
from clean_Sales_Data
group by Customer_ID
order by Customer_Spent Desc

--Revenue by Country
select country,SUM(Revenue) as Country_Sales_Revenue
from clean_Sales_Data
group by Country
order by Country_Sales_Revenue Desc;

--Monthly Revenue Trend
select Year,Month_Name,sum(Revenue) as Monthly_Revenue
from clean_Sales_Data
group by Year,Month_Name
order by Year ASC,Monthly_Revenue Desc

--Average Order Value
select SUM(Revenue)/Count(DISTINCT invoice) as Average_Order_Value
from clean_Sales_Data

--Top 10 Best-Selling Products by Quantity
select top 10 Description,sum(quantity) as Total_Quantity
from clean_Sales_Data
group by Description
order by Total_Quantity desc

--Number of Customers per Country
select Country,count(DISTINCT Customer_ID) as Customer_Count
from clean_Sales_Data
group by Country
order by Customer_Count desc

--Month-over-Month Growth
WITH MonthlySales AS
(
    SELECT
        Year,
        Month,
        SUM(Revenue) AS Monthly_Revenue
    FROM clean_Sales_Data
    GROUP BY Year, Month
)

SELECT
    Year,
    Month,
    Monthly_Revenue,
    LAG(Monthly_Revenue) OVER (ORDER BY Year, Month) AS Previous_Month_Revenue,

    ROUND(
        (
            Monthly_Revenue -
            LAG(Monthly_Revenue) OVER (ORDER BY Year, Month)
        ) * 100.0
        /
        LAG(Monthly_Revenue) OVER (ORDER BY Year, Month),
        2
    ) AS Growth_Percentage

FROM MonthlySales
ORDER BY Year, Month;