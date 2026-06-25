use [retail_sales]

select * from [dbo].[customer_segments]
select * from [dbo].[clean_Sales_Data]

--Top 10 Customers by Revenue
select [Customer ID],Sum(Revenue) as Total_Revenue
from clean_Sales_Data
group by [Customer ID]
order by Total_Revenue desc

--Customers with Most Orders
select top 10 [Customer ID],count(distinct Invoice) as Order_count
from clean_Sales_Data
group by [Customer ID]
order by Order_count desc

--Average Customer Spend
select [Customer ID],avg(Revenue) as Price_Spent
from clean_Sales_Data
group by [Customer ID]
order by Price_Spent desc

--Revenue by Country
select Country,sum(revenue) as Country_Revenue
from clean_Sales_Data
group by country
order by Country_Revenue desc

--Customer Lifetime Value
select [Customer ID],sum(revenue) as Total_Spent
from clean_Sales_Data
group by [Customer ID]
order by Total_Spent desc

--Repeat Purchase Customers
select [Customer ID],count(distinct invoice) as Invoice_Count
from clean_Sales_Data
group by [Customer ID]
having count(distinct invoice)>1
order by Invoice_Count desc

--New Customers per Month
with first_purchase as
(
select [Customer ID],min(Date) as first_Order_Date
from clean_Sales_Data
group by [Customer ID]
)
select 
year(first_order_Date),
month(first_order_date),
count(*) as Customer_Count
from first_purchase
group by year(first_order_Date),month(First_Order_Date)
order by year(first_order_date),month(first_order_date)

--Top Customer in Each Country
with Customer_Revenue as (
select country,[Customer ID],sum(Revenue) as Revenue
from clean_Sales_Data
group by Country,[Customer ID]
)
select *
from(
select *,Rank() over(partition by country order by revenue desc) as Rank_No
from Customer_Revenue
)t
where Rank_No=1
