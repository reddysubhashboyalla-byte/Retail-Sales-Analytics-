# Retail Sales Analytics & Customer Segmentation

A full analytics pass on the [Online Retail II dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii): cleaning ~400K raw transactions, writing SQL to answer real business questions, segmenting customers with RFM, and building a Power BI dashboard on top of it.

I built this to practice the kind of work a retail/e-commerce analyst actually does day to day — not just one chart, but the whole chain from messy source data to something a stakeholder could open and use.

**Stack:** Python (pandas) for cleaning and RFM scoring, SQL Server for the analysis queries, Power BI for the dashboard.

## The data

- 400,947 transactions after cleaning, Dec 2009 – Dec 2010
- 4,314 unique customers, 19,215 invoices, 37 countries
- £8.79M in total revenue across the period

Source file is the raw `online_retail_II.xlsx` export. It came with the usual problems: duplicate rows, cancelled orders mixed in with real sales, missing customer IDs, and a handful of negative quantities/prices from returns.

## What's in the repo

```
data/
  online_retail_II.xlsx       raw source file
  clean_Sales_Data.csv        output of the cleaning script
  customer_segments.csv       RFM scores + segment per customer

scripts/
  Data_Cleaning.py            raw -> clean
  rfm_analysis.py             RFM scoring + segmentation

sql/
  retail_sales_analysis_sql.sql   revenue, AOV, monthly growth
  Customer_Analysis.sql           customer-level queries, LTV
  Product_Analysis_.sql           product performance

dashboard/
  Retail_Sales_Dashboard_.pbix    3-page Power BI report

assets/
  Executive_Summary.png
  Customer_Segmentation.png
  Product_Analysis.png
```

## Cleaning

`Data_Cleaning.py` does the basics but they matter a lot here:

- standardized column names
- dropped duplicate rows
- dropped rows with no `Customer ID` — can't segment a customer you can't identify
- excluded cancelled orders (invoices starting with `C`)
- filtered out non-positive quantity and price values
- added a `Revenue` column (`Quantity × Price`)

Nothing fancy, but about 20-25% of the raw rows get filtered out by the time this is done, mostly from missing customer IDs and cancellations.

## RFM segmentation

`rfm_analysis.py` scores every customer on three things:

- **Recency** — days since their last order
- **Frequency** — number of distinct invoices
- **Monetary** — total revenue from that customer

Each gets bucketed into quintiles (1-5) and combined into a segment: Champions, Loyal Customers, Potential Loyalists, At Risk, Lost Customers, or Others.

Segment counts came out like this:

| Segment | Customers | Revenue |
|---|---|---|
| Champions | 926 | £5.71M |
| Potential Loyalists | 901 | £1.15M |
| At Risk | 688 | £1.04M |
| Lost Customers | 1,017 | £0.41M |
| Loyal Customers | 467 | £0.37M |
| Others | 315 | £0.12M |

The thing that stood out to me here: Champions are only about 21% of customers but bring in nearly two-thirds of all revenue. Meanwhile "Lost Customers" is the single biggest group by headcount. That's a pretty actionable split — it tells you where retention spend would actually pay off versus where you're better off writing customers off.

## SQL

The queries in `/sql` are mostly things a manager would actually ask for: top customers by spend, repeat purchase rate, revenue by country, month-over-month growth. A couple use window functions worth pointing out:

```sql
-- top customer in each country
select * from (
  select *, rank() over (partition by country order by revenue desc) as rank_no
  from customer_revenue
) t
where rank_no = 1
```

```sql
-- month-over-month growth
select year, month, monthly_revenue,
  lag(monthly_revenue) over (order by year, month) as prev_month,
  round((monthly_revenue - lag(monthly_revenue) over (order by year, month)) * 100.0
    / lag(monthly_revenue) over (order by year, month), 2) as growth_pct
from monthly_sales
```

## Dashboard

Three pages in the `.pbix`: an executive summary, a customer segmentation view, and a product breakdown.

**Executive Summary**

![Executive Summary](./assets/Executive_Summary.png)

8.80M revenue, 4,314 customers, 19K orders, £457.88 average order value. Revenue climbs steadily across 2010, and the UK accounts for the large majority of it (£7.4M of the £8.8M total) — EIRE, Netherlands and Germany are the next largest but a long way behind.

**Customer Segmentation**

![Customer Segmentation](./assets/Customer_Segmentation.png)

This is the page that matters most. Champions (23% of customers) drive most of the revenue; Lost Customers (24% of customers) drive almost none of it. The table on the right lets you drill into any individual customer's RFM numbers.

**Product Analysis**

![Product Analysis](./assets/Product_Analysis.png)

"White Hanging Heart T-Light Holder" is the top seller on both revenue and units. The treemap at the bottom shows how long the product tail is — a few SKUs dominate, and there's a huge number of low-volume items behind them.

## Running it

```bash
pip install pandas openpyxl
python scripts/Data_Cleaning.py      # produces clean_Sales_Data.csv
python scripts/rfm_analysis.py       # produces customer_segments.csv
```

Then load both CSVs into SQL Server (or whatever you've got) to run the `/sql` scripts, and open the `.pbix` in Power BI Desktop for the dashboard.

## Notes / things I'd improve

- The segmentation rule (in `segment_customer()`) is a simple if/elif cascade rather than the standard RFM lookup table — works fine here but isn't exhaustive, some customers fall into "Others" who probably shouldn't.
- No automated tests on the cleaning step — would want to add basic row-count/sanity checks before trusting this on a different data dump.
- Dashboard is static; a production version would sit on a live connection rather than a CSV snapshot.

Dataset credit: [UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii).
"# Retail-Sales-Analytics" 
