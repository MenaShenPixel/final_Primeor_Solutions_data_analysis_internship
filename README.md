# E-Commerce Data Analytics: Primeor Solutions Internship Project

End-to-end analysis of a global e-commerce (superstore-style) transaction dataset: **data cleaning in Excel, SQL analysis in SQL Server, and an interactive Power BI dashboard**, finished with a written business insights report.

> Completed as part of the **Data Analyst Internship at Primeor Solutions** (November to December 2026).

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Repository Structure](#repository-structure)
3. [Tools Used](#tools-used)
4. [Dataset](#dataset)
5. [Level 1: Data Cleaning & Excel Analysis](#level-1-data-cleaning--excel-analysis)
6. [Level 2: SQL Analysis](#level-2-sql-analysis)
7. [Level 3: Power BI Dashboard](#level-3-power-bi-dashboard)
8. [Key Results](#key-results)
9. [Key Business Insights](#key-business-insights)
10. [How to Reproduce](#how-to-reproduce)
11. [Limitations](#limitations)
12. [Author](#author)

---

## Project Overview

The raw dataset contained real-world data quality problems (duplicates, missing values, text-formatted numbers, and inconsistent date formats). The project follows three levels:

| Level | Focus | Tool | Deliverable |
|---|---|---|---|
| **1** | Data understanding, cleaning, pivot tables and charts | Excel / Power Query | Cleaned dataset + Excel analysis file |
| **2** | Querying and business insights | SQL Server (T-SQL) | 10 queries + short insights |
| **3** | Interactive dashboard | Power BI | 3-page `.pbix` dashboard |
| **Final** | Business insights report | PDF | Findings and recommendations |

---

## Repository Structure

```
.
├── 01_Cleaned_Dataset/
│   └── Cleaned_Dataset.xlsx
├── 02_SQL/
│   └── SQL_Queries.sql
├── 03_Excel_Analysis/
│   └── Excel_Analysis_File.xlsx
├── 04_Power_BI/
│   └── Dashboard.pbix
├── 05_Report/
│   └── Business_Insights_Report.pdf
├── images/                     # dashboard screenshots used in this README
└── README.md
```

---

## Tools Used

- **Microsoft Excel**: Power Query, Pivot Tables, PivotCharts, formulas
- **SQL Server / SSMS**: T-SQL (aggregations, CTEs, window functions)
- **Power BI Desktop**: data modelling, DAX measures, interactive visuals
- **PDF report**: written business insights and recommendations

---

## Dataset

| Property | Value |
|---|---|
| Raw rows / columns | 51,325 / 21 |
| Rows after cleaning | **51,271** |
| Distinct orders | 25,029 |
| Distinct customers | 796 |
| Distinct products (IDs) | 10,290 |
| Period | 01 Jan 2011 to 31 Dec 2014 |
| Markets / Regions | 7 / 13 |

**Main columns:** `order_id`, `order_date`, `ship_date`, `ship_mode`, `customer_name`, `segment`, `state`, `country`, `market`, `region`, `product_id`, `category`, `sub_category`, `product_name`, `sales`, `quantity`, `discount`, `profit`, `shipping_cost`, `order_priority`, `year`.

> The dataset has no currency field, so monetary values are shown in the dataset's reported units without a currency symbol.

---

## Level 1: Data Cleaning & Excel Analysis

### Task 1: Data cleaning

| # | Issue found | Rows affected | Treatment |
|---|---|---|---|
| 1 | Exact duplicate rows | 54 | Removed (51,325 → **51,271** rows) |
| 2 | `sales` stored as text with thousands separators (e.g. `1,648`) | 2,632 | Removed separators and converted to a whole number |
| 3 | Dates in two formats (`13-01-2011` and `1/1/2011`); Excel had auto-converted part of them with a month/day swap | about 18,000 | Rebuilt as day/month/year and verified: ship date is never before order date, with a maximum gap of 7 days |
| 4 | Missing `customer_name` | 79 | Filled with `Unknown` |
| 5 | Missing `profit` | 14 (0.023% of sales) | Imputed as `sales × median profit margin of the category` (Furniture 11.56%, Office Supplies 19.60%, Technology 14.44%) and flagged in `profit_imputed` |
| 6 | Extra spaces in `product_name` | 48 | Trimmed and collapsed repeated spaces |
| 7 | One row with `sales = 0` (order `US-2014-102288`, 80% discount) | 1 | Kept: the value comes from rounding a very small sale, and profit and shipping cost are recorded |

> Negative profit values were **kept**. They are genuine losses, not errors.
> The Top Products analysis groups by `product_name`, because a single `product_id` can map to several product names.

### Task 2: Basic Excel analysis

| Metric | Value |
|---|---|
| Total Sales | 12,635,222 |
| Total Profit | 1,467,948 |
| Average Discount | 14.29% |
| Total Orders | 25,029 |

Also included: Top 5 products by sales, Top 5 loss-making products, and region-wise sales.

### Task 3: Pivot tables and charts

- Sales by Region
- Profit by Category
- Segment-wise Sales
- Monthly Sales Trend

---

## Level 2: SQL Analysis

Written for **SQL Server** (database `Primeor_Solutions_Project`, table `Orders`).

| # | Query |
|---|---|
| 1 | Top 10 profitable products |
| 2 | Top 10 customers by sales |
| 3 | Region-wise total sales |
| 4 | Category-wise average profit |
| 5 | Highest discount category |
| 6 | Orders with negative profit |
| 7 | Monthly sales trend |
| 8 | Market-wise revenue analysis |
| 9 | Top-performing sub-categories |
| 10 | Ship mode usage analysis |

The file also contains supporting queries for each of the short insights (product ranking, category margin, market share).

**Import notes:** no natural primary key exists (`order_id` repeats across lines, and `order_id + product_id` still has 39 repeats that are genuine separate order lines), so a surrogate key can be added after import:

```sql
ALTER TABLE Orders ADD row_id INT IDENTITY(1,1) PRIMARY KEY;
```

**Sanity checks after import**

```sql
SELECT COUNT(*) FROM Orders;                    -- 51271
SELECT COUNT(DISTINCT order_id) FROM Orders;    -- 25029
SELECT SUM(CAST(sales AS BIGINT)) FROM Orders;  -- 12635222
```

---

## Level 3: Power BI Dashboard

### Pages

| Page | Content |
|---|---|
| **Executive Overview** | KPI cards, Sales by Category, Sales and Profit by Year, Profit by Market, Sales by Segment |
| **Sales Analysis** | Monthly Sales Trend, Sales by Region, Sales by Market, Category Performance |
| **Product & Customer Insights** | Top Products, Top Customers, Profit by Sub-Category, Segment Analysis |

### Features

- Slicers for Year, Category, Segment and Market (synchronised across pages)
- KPI cards: Total Sales, Total Profit, Total Orders, Average Discount, Profit Margin
- Cross-filtering between visuals
- Consistent dark theme and formatting

### DAX measures

```DAX
Total Sales   = SUM(Orders[sales])
Total Profit  = SUM(Orders[profit])
Total Orders  = DISTINCTCOUNT(Orders[order_id])
Avg Discount  = AVERAGE(Orders[discount])
Profit Margin = DIVIDE([Total Profit], [Total Sales])
```

### Dashboard preview

| Executive Overview | Sales Analysis |
|---|---|
| ![Executive Overview](images/executive_overview.png) | ![Sales Analysis](images/sales_analysis.png) |

---

## Key Results

| KPI | Result |
|---|---|
| Total Sales | **12,635,222** |
| Total Profit | **1,467,948** |
| Profit Margin | **11.62%** |
| Total Orders | **25,029** |
| Average Discount | **14.29%** |

---

## Key Business Insights

1. **Consistent growth.** Sales rose from 2,259,569 (2011) to 4,293,920 (2014), about +90%. Year-over-year growth: +18.5% (2012), +27.1% (2013), +26.1% (2014).
2. **Technology leads, Furniture lags.** Technology contributes 45.19% of profit at a 13.99% margin. Furniture gives 32.49% of sales but only 19.50% of profit, at a 6.97% margin.
3. **Tables lose money.** It is the only loss-making sub-category (about -64,113 total profit, -8.48% margin).
4. **APAC is the largest market** with 3,581,785 in sales (28.3%) and 29.8% of profit. **EMEA** has a 5.44% margin, giving 6.37% of sales but only 2.98% of profit.
5. **Heavy discounts are linked to losses.** Lines with discounts above 20% total a loss of about 814,508, and the row-level correlation between discount and profit is -0.316. This is an association, not proof of cause.
6. **Segments are similar in profitability.** Consumer is the largest (51.47% of sales), but segment margins only range from 11.51% to 12.01%.
7. **Top product ranking is not the same as profit ranking.** Apple Smart Phone Full Size is #1 in sales but only #26 in profit.
8. **Standard Class is the most used shipping mode** (30,764 lines, 60.0%) and also the cheapest on average.

The full discussion and recommendations are in [`05_Report/Business_Insights_Report.pdf`](05_Report/Business_Insights_Report.pdf).

---

## How to Reproduce

1. **Clean the data:** load the raw CSV in Excel Power Query as text, apply the cleaning steps above, and parse dates as day/month/year.
2. **SQL:** import the cleaned file into SQL Server (database `Primeor_Solutions_Project`, table `Orders`) and run `02_SQL/SQL_Queries.sql`.
3. **Excel:** open `03_Excel_Analysis/Excel_Analysis_File.xlsx` for the pivot tables and charts.
4. **Power BI:** open `04_Power_BI/Dashboard.pbix` in Power BI Desktop (refresh if prompted).

---

## Limitations

- The analysis is **descriptive** and does not establish causation.
- No currency, product cost, marketing, or customer retention data is available.
- Customer counts are based on distinct `customer_name` values, so duplicated names across different people would be counted once.
- 14 missing profit values were estimated (see cleaning table); this changes total profit by under 0.03%.

---

## Author

**Mena Shenouda Alkess**
Data Analyst Intern, Primeor Solutions

- LinkedIn: https://www.linkedin.com/in/mena-shenouda020/
- GitHub: https://github.com/MenaShenPixel/final_Primeor_Solutions_data_analysis_internship

`#PrimeorSolutions` `#PrimeorDataAnalytics` `#PrimeorInternship`
