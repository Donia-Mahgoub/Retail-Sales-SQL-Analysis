# Retail Sales Analysis | SQL Server

An end-to-end SQL project that cleans and analyzes retail transaction data to answer business questions about sales, profit, customers, and shopping times.

**Tools:** SQL Server Express, SQL Server Management Studio (SSMS)
**Skills:** Data cleaning, exploratory analysis, aggregations, `CASE WHEN`, CTEs, subqueries, window functions (`RANK`)

---

## Dataset

- **File:** `data/retail_sales.csv`
- **Size:** 2,000 raw rows, **1,997 rows after cleaning**
- **Period:** 2022-01-01 to 2023-12-31
- **Source:** CSV shared by Zero Analyst on [GitHub](https://github.com/najirh/Retail-Sales-Analysis-SQL-Project--P1) as part of his [YouTube tutorial](https://youtu.be/ChIQjGBI3AM)

| Column | Type | Description |
|---|---|---|
| transactions_id | INT | Unique ID of each transaction |
| sale_date | DATE | Date of the sale |
| sale_time | TIME | Time of the sale |
| customer_id | INT | Customer ID |
| gender | VARCHAR | Customer gender |
| age | INT | Customer age |
| category | VARCHAR | Product category (Clothing, Electronics, Beauty) |
| quantity | INT | Units sold |
| price_per_unit | FLOAT | Price of one unit |
| cogs | FLOAT | Cost of goods sold (per unit) |
| total_sale | FLOAT | Total amount of the sale |

## Project Steps

1. **Database setup:** created the `Retail_Sales_Analysis` database and imported the CSV with SSMS *Import Flat File* (allowed NULLs, fixed the misspelled column `quantiy` to `quantity`).
2. **Data cleaning:** checked data types, found and deleted **3 rows** with NULL values (2,000 to 1,997 rows), and confirmed there are **no duplicate transactions**. The deleted rows are only about 0.15% of the data, so removing them has a negligible effect on the results.
3. **Exploration:** counted transactions, unique customers, categories, and the date range.
4. **Analysis:** answered 10 business questions, then added 7 of my own (profit margin by category, age groups, revenue by shift, date range, high-value sales count, hourly breakdown, revenue per hour and average order value by shift). Shifts are defined as Morning (before 12:00), Afternoon (12:00-16:59) and Evening (17:00 onward).

## Key Findings

Total revenue: **911,720** across 1,997 orders.

| Category | Revenue | Orders | Profit | Profit margin |
|---|---|---|---|---|
| Electronics | 313,810 | 684 | 142,040.75 | 45.26% |
| Clothing | 311,070 | 701 | 143,949.05 | 46.28% |
| Beauty | 286,840 | 612 | 137,473.30 | 47.93% |

- **Categories are close in revenue:** Electronics leads by a small margin, while Clothing has the most orders and the highest total profit.
- **Beauty has the highest profit margin (47.93%)** even though it has the lowest revenue.
- **Evening is the busiest shift:** 1,275 orders and 572,420 in revenue, about 63% of all revenue. Morning brought 259,900 (558 orders) and Afternoon 79,400 (164 orders).
- **Shifts have different lengths, so I also compared revenue per hour:** Evening about 81,774 per hour, Morning about 43,317, Afternoon about 15,880. Average order value is similar across shifts (about 449 to 484), so the difference comes from the number of orders, not the size of each order.
- **Hourly pattern:** sales run from 6 AM to 11 PM. Orders drop to 29-38 per hour between 12:00 and 16:59, compared with 83-100 per hour in the morning and 201-232 per hour in the evening.
- **Best months:** July in 2022 (average sale 541) and February in 2023 (average sale 535).
- **Top 5 customers** (IDs 3, 1, 5, 2, 4) generated 148,470 in total, around 16% of all revenue. Customer 3 is the top spender with 38,440.
- **High-value sales:** 306 transactions (about 15% of orders) were above 1,000.
- **Beauty customers** have an average age of 40.4 years.

## Recommendations

- **Focus staffing and stock on the evening shift,** since it drives about 63% of revenue, and test promotions in the afternoon, the weakest shift (about 15,880 revenue per hour).
- **Test a small promotion for the Beauty category:** it has the best margin (47.93%) but the lowest sales. The margin gap between categories is small (about 2.7 percentage points) and the dataset has no marketing cost data, so the cost of the promotion and its effect on order volume should be checked first.
- **Start a loyalty program for top customers,** because five customers account for about 16% of revenue.
- **Study what drove the July 2022 and February 2023 peaks** before planning seasonal campaigns.

## Limitations

- The dataset has no store opening hours or time zone information, so I could not confirm whether `sale_time` is point-of-sale time or database processing time. The hourly breakdown shows no sales outside 6 AM to 11 PM, which suggests no obvious time zone problem.
- The shift boundaries are my own definition, and the shifts have different lengths, so revenue per hour is a fairer comparison than total revenue.
- The dataset has no marketing cost data, so the recommendations show where to test, not guaranteed gains.

## Repository Structure

```
├── README.md
├── retail_sales_analysis.sql    # full script: setup, cleaning, analysis
├── data/
│   └── retail_sales.csv         # dataset
└── images/                      # screenshots of key results
```

## How to Run

1. Open SSMS and run the `CREATE DATABASE` statement from the script.
2. Right-click the database > **Tasks** > **Import Flat File**, select `data/retail_sales.csv`, name the table `retail_sales`, and allow NULLs on all columns except `transactions_id`.
3. Run the rest of `retail_sales_analysis.sql` section by section.

## Credits

The first 10 business questions and the dataset come from the public *Retail Sales Analysis* SQL project by Zero Analyst, which was written for PostgreSQL. I converted the queries to SQL Server (T-SQL), and the extra questions (Q11-Q17), findings, and recommendations are my own work. In Q10 I moved the Afternoon/Evening boundary (the original used 12-17 for Afternoon) after an hourly breakdown showed that hour 17 behaves like the evening hours.

## Author

**Donia Mahgoup**
[LinkedIn](https://www.linkedin.com/in/donia-mahgoup)
