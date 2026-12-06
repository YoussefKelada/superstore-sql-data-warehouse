# Superstore Sales Analysis: SQL Server Star Schema

A SQL Server project that turns a flat Superstore sales file into a star-schema data warehouse, then answers business questions about sales, profit, customers, products, regions and shipping.

Built as an individual mini-project in the Digital Egypt Pioneers Initiative (DEPI) Professional Data Analyst track.

## Dataset

| Item | Value |
|---|---|
| Source file | `MiniProject_SQL_Data.csv` (Superstore sales data) |
| Order lines | 9,993 |
| Orders | 5,009 |
| Customers | 793 |
| Products | 1,850 |
| Locations | 632 |
| Period | January 2016 to December 2019 |

## Data model

Raw data is loaded into a staging table, then split into dimension tables and one fact table.

```
Staging_Superstore  (raw CSV, all columns as text)
        |
        v
DimCustomer (CustomerID PK) ----+
DimLocation (LocationID PK) ----+--> DimOrders (OrderID PK) ----+
DimProduct  (ProductID PK) -----------------------------------+--> FactOrderDetails
                                                                     (OrderID FK, ProductID FK,
                                                                      Sales, Quantity, Discount, Profit)
```

- Primary keys on every dimension and foreign keys linking dimensions, orders and the fact table.
- Load check: a full join across all five tables returns 9,993 rows, so nothing is lost or duplicated.

## Repository contents

| File | What it does |
|---|---|
| `01_create_schema_and_load.sql` | Creates the database, staging table, dimensions and fact table, loads the CSV, adds foreign keys |
| `02_analysis_queries.sql` | 15 business queries, one view and one stored procedure |
| `MiniProject_SQL_Data.csv` | Source data |

## How to run

1. Open `01_create_schema_and_load.sql` in SQL Server Management Studio.
2. Change the `BULK INSERT` file path to where the CSV is on your machine.
3. Run the script, then confirm `RowsLoaded` returns 9993.
4. Run `02_analysis_queries.sql`.

## SQL techniques used

- Joins across the fact table and four dimensions
- Aggregations with `GROUP BY` and `HAVING`
- Subquery to find products with above-average sales
- `CASE` statement to segment customers by total sales
- Two CTEs: monthly sales, and yearly sales with year-over-year growth
- Window function (`LAG`) to compare each year with the previous one
- View: `vw_CategoryPerformance`
- Stored procedure: `GetSalesReport` (sales, profit, quantity and orders between two dates)

## Key findings

| Metric | Result |
|---|---|
| Total sales | 2,296,919.49 |
| Total profit | 286,409.08 (12.5% of sales) |

**Category:** Furniture brings in 741,718 in sales but only 18,463 in profit (2.5% margin). Technology (836,154 sales, 145,455 profit) and Office Supplies (719,047 sales, 122,491 profit) both earn about 17%.

**Region:** West leads in sales (725,458) and profit (108,418). Central has the weakest margin at 7.9% (501,240 sales, 39,706 profit).

**Customers:** Consumer is the largest segment (409 customers, 1,161,401 in sales), followed by Corporate (236) and Home Office (148). By total sales, 20 customers fall in the High Value group (10,000 or more), 97 in Medium (5,000 to 9,999) and 676 in Low.

**Top customer:** Sean Miller has the highest sales (25,043) but a negative profit (-1,981).

**Top product:** The Canon imageCLASS 2200 Advanced Copier is the most profitable product, with 25,200 in profit.

**Shipping:** Standard Class carries about 59% of all sales (1,357,934).

**Yearly trend:** Sales were 483,966 in 2016 and dipped 2.8% in 2017 (470,533), while profit rose from 49,556 to 61,619. Sales then grew 29.5% in 2018 (609,206) and 20.4% in 2019 (733,215), with profit reaching 93,439 in 2019.

**Loss-making sub-categories:** Three sub-categories have a negative total profit: Tables (-17,725 on 206,966 in sales), Bookcases (-3,473 on 114,880) and Supplies (-1,189 on 46,674).

**Discounts:** Order lines with no discount made 320,988 in profit and lines with up to 20% discount made 100,785, while lines with a discount above 20% lost 135,364 despite 362,489 in sales. This query shows the link between deep discounts and losses, but does not prove the cause.

## Skills demonstrated

SQL Server, T-SQL, star-schema modeling, data loading and validation, analytical SQL, business reporting.

## Author

Youssef Kelada
[LinkedIn](https://www.linkedin.com/in/youssefkelada/)
