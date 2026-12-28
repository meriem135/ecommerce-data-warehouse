# E-commerce Data Warehouse & BI Dashboard

A data warehouse for an e-commerce platform, built in PostgreSQL with a star schema and visualised in Power BI. It covers sales, products, customer behaviour and key performance indicators.

Academic project for the Data Engineering course, Professional Master's in Data Science, Faculty of Sciences of Monastir (2025–2026).

**Authors:** Meriem Essid and Nesrine Rmili

## Star schema

| Table | Content |
|---|---|
| `Fact_Ventes` | Sales lines: quantity, unit price, line amount, discount, net amount |
| `Dim_Date` | Day, month, quarter, semester, year, weekend flag |
| `Dim_Client` | Customer profile, location, segment, marketing consent |
| `Dim_Produit` | Product, category, brand, price, cost, stock |
| `Dim_Statut_Commande` | Order status |
| `Dim_Mode_Paiement` | Payment method |

## ETL

1. **Extract:** load the source CSV files (customers, products, orders, order items, categories) into temporary tables.
2. **Transform:** clean and deduplicate the data, fix key mismatches between orders and order items, build the date dimension.
3. **Load:** fill the dimensions, then the fact table.

## Analyses

- Monthly revenue and month-over-month growth
- RFM customer segmentation
- Top 10 best-selling products
- Orders by status and by payment method
- Revenue and margin by product category

## Tech stack

PostgreSQL 18, pgAdmin 4, SQL (CTEs, window functions), Power BI Desktop

## Repository content

| File | Description |
|---|---|
| `Script SQL du schéma.sql` | Table creation, loading and OLAP queries |
| `Rapport__Data-Warehouse-E-commerce-Projet_9.pdf` | Project report (French) |
| `Lien_Base_Des_Données.txt` | Link to the dataset |

## Dataset

Synthetic e-commerce data from Kaggle: https://www.kaggle.com/datasets/sachingupta26/ecommercefakedata

## How to run

1. Create an empty PostgreSQL database.
2. Run the table creation statements at the top of the SQL script, including the temporary tables.
3. Import the dataset CSV files into the `temp_*` tables (pgAdmin: *Import/Export Data*).
4. Run the rest of the script to fill the dimensions and the fact table, then the OLAP queries.
5. Connect Power BI Desktop to the database to build the dashboard.
