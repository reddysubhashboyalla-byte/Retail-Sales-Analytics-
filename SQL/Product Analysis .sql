use [retail_sales]

select * from clean_Sales_Data
select * from [dbo].[customer_segments]

--Top 10 Products by Revenue
select top 10 Description,sum(Revenue) as Product_Revenue
from clean_Sales_Data
group by Description
order by Product_Revenue desc

--Top 10 Products by Quantity Sold
select top 10 Description,sum(Quantity) as Total_Quantity
from clean_Sales_Data
group by Description
order by Total_Quantity desc

--Products Generating Least Revenue
select top 10 Description,sum(Revenue) as Total_Revenue
from clean_Sales_Data
group by Description
order by Total_Revenue asc

--Average Revenue per Product
select Description,avg(Revenue) as Average_Revenue
from clean_Sales_Data
group by Description
order by Average_Revenue desc

--Monthly Revenue of Top Products
select Description,Year,Month_Name,sum(Revenue) as Total_Revenue
from clean_Sales_Data
group by Description,Year,Month_name
order by Total_Revenue desc

--Monthly Revenue of Top Products
select Description,Sum(Revenue) as Product_Revenue,
ROUND(SUM(Revenue)*100/(select SUM(revenue) from clean_Sales_Data),2)
from clean_Sales_Data
group by Description
order by Product_Revenue Desc

--Monthly Revenue of Top Products
select Description,sum(revenue) as Total_Revenue,
Rank() over(order by Sum(Revenue) Desc)
from clean_Sales_Data
group by Description
order by Total_Revenue Desc