
\# 🏭 Supply Chain Data Warehouse \& Business Intelligence



\## 📌 Project Overview

A complete ETL and BI solution for a Supply Chain Management 

system using SQL Server, SSIS, SSAS, and Power BI.



\## 🛠️ Tools \& Technologies

\- Microsoft SQL Server (SSMS)

\- SQL Server Integration Services (SSIS)

\- SQL Server Analysis Services (SSAS)

\- Microsoft Power BI

\- Microsoft Excel (OLAP)



\## 📐 Architecture

\- \*\*Source Layer:\*\* CSV, Excel, TXT, SQL Database

\- \*\*Staging Layer:\*\* SupplyChain\_Staging (StgCustomer, 

&#x20; StgProduct, StgShipping, StgOrders)

\- \*\*Data Warehouse:\*\* Star Schema (FactOrders + 4 Dimensions)



\## ⭐ Star Schema

\- FactOrders (central fact table)

\- DimCustomer (SCD Type 2)

\- DimProduct

\- DimShipping

\- DimDate



\## 🔄 ETL Highlights

\- Multi-source extraction (CSV, Excel, TXT, SQL)

\- Slowly Changing Dimension Type 2 for DimCustomer

\- Accumulating Fact Table for transaction lifecycle tracking

\- SSIS packages: Load\_Staging.dtsx, Load\_DW.dtsx, 

&#x20; Update\_Accumulating\_Fact.dtsx



\## 📊 BI \& Analytics

\- SSAS Multidimensional Cube with KPIs and hierarchies

\- OLAP operations: Roll-Up, Drill-Down, Slice, Dice, Pivot

\- Power BI dashboards with slicers, drill-through, 

&#x20; and conditional formatting



\## 📁 Dataset

\[Supply Chain Dataset - Kaggle](https://www.kaggle.com/datasets/evilspirit05/datasupplychain)

>>>>>>> master
