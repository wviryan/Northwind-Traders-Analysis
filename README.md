# Northwind Traders Analysis

A descriptive data analysis project using **PostgresSQL** and **Power BI**, built on the classic [Northwind Traders Challenge](https://mavenanalytics.io/challenges/maven-northwind-challenge) dataset.

## Overview

In this project, we're trying to answer predetermined business questions while:

- Designing a relational schema (following the star schema approach)
- Loading and cleaning raw data to a local database
- Writing goal-oriented queries
- Importing cleaned up data from the PostgreSQL database into Power BI and visualizing insights in an interactive dashboard.

## Questions

1. What percentage of orders were shipped late?
2. Which employees generated the highest total revenue?
3. Which product categories generated the most revenue?
4. Which shipper has the highest average transit time for late deliveries?
5. Who are the top 5 customers by total revenue?
6. What is the total net revenue?
7. What is the overall late shipment rates for shippers?
8. What is the average lead time of shippers for successfully fulfilled orders?

## Findings

[![Report Preview](/report/report_preview.png)](/report/report.pdf)

- A 4.57% late shipment rate indicates a measurable gap in delivery performance for logistical operations when evaluated against rigorous frameworks like Six Sigma.
- Margaret Peacock led the sales team as the top revenue generator, contributing more than $200K to the company's top line.
- Beverages emerged as the leading product category, generating $263K in revenue, closely followed by Dairy Products, which trailed by approximately $30K.
- Despite being the highest-volume logistics partner, United Package recorded the longest average transit time for delayed deliveries at nearly 30 days, exceeding Speedy Express by approximately one day.
- QUICK-Stop was the highest revenue-generating customer, contributing $110K to the top line. The remaining top five accounts included Save-a-lot Markets ($104K), Ernst Handel ($94K), Hungry Owl ($49.9K), and Rattlesnake ($49.8K).
- Total net revenue is calculated as $1.18M (see Methodology & Technical Notes for further details).
- United Package recorded the highest late shipment rate at 5.08%, closely followed by Speedy Express, which trailed by a margin of just 0.18%.
- Successfully fulfilled orders were processed with an overall average lead time of 7.47 days, with Federal Shipping operating most efficiently at 6.73 days, followed by Speedy Express (7.45 days) and United Package (8.07 days).

### Assessment

- United Package has the longest average delivery time on delayed operations, the longest lead times for successful deliveries and the highest rate of delays. Despite being the most utilized shipper, these compounding metrics further cement them as the primary bottleneck in the current logistics network.

## How to Run
1. Install PostgreSQL and an administration tool like pgAdmin.
2. Create a new database
3. Download csv files within `data` folder ('.data.dictionary.csv' contains information about fields in different tables).
3. Open `northwind_analysis.sql` and update the file paths in the `DATA LOADING` section to match your local directory
4. Run the full script — this will create tables, load data, clean it.
5. You can run the queries to see results in project.

## Methodology & Technical Notes
- To demonstrate technical versatility, the majority of these business questions were analyzed and cross-validated using both PostgreSQL and Power BI.
- (Q6): The metric is classified as net revenue (revenue less shipping freight) rather than true profit, as COGS data was not included in the source dataset.