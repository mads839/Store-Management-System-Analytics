# 🏪 Store Performance Analysis (SQL + Power BI)

## 🎯 Objective
To analyze retail store performance using SQL and Power BI by:
- Identifying monthly sales trends (2022 & 2023)
- Ranking stores to find the Top 5 and Bottom 5 performers
- Analyzing product category demand and store–product relationships
- Studying inventory health (average stock vs. sales)

---

## 🧩 Data Model
| Table | Description |
|-------|--------------|
| **STORES** | Store_ID, Store_Name, Location, Area |
| **SALES** | Sale_ID, Date, Store_ID, Product_ID, Units, Total_Sales |
| **PRODUCTS** | Product_ID, Product_Name, Category, Price |
| **INVENTORY** | Store_ID, Product_ID, Month, Avg_Inventory |

Relationships  
- `SALES[Store_ID] → STORES[Store_ID]`  
- `SALES[Product_ID] → PRODUCTS[Product_ID]`

---

## 💻 SQL Queries (folder `/SQL`)
### 1️⃣ `01_Sales_Trend_Analysis.sql`
```sql
SELECT 
    DATEPART(YEAR, Sale_Date) AS Year,
    DATEPART(MONTH, Sale_Date) AS Month,
    s.Store_ID,
    SUM(s.Total_Sales) AS Monthly_Sales
FROM SALES s
GROUP BY DATEPART(YEAR, Sale_Date), DATEPART(MONTH, Sale_Date), s.Store_ID
ORDER BY Year, Month;
02_Store_Performance.sql
SELECT 
    s.Store_ID,
    st.Store_Name,
    SUM(s.Total_Sales) AS Store_Sales,
    RANK() OVER (ORDER BY SUM(s.Total_Sales) DESC) AS Rank_Desc,
    RANK() OVER (ORDER BY SUM(s.Total_Sales) ASC) AS Rank_Asc
FROM SALES s
JOIN STORES st ON s.Store_ID = st.Store_ID
GROUP BY s.Store_ID, st.Store_Name;

03_Product_Performance.sql
SELECT 
    p.Category,
    s.Store_ID,
    SUM(s.Total_Sales) AS Category_Sales
FROM SALES s
JOIN PRODUCTS p ON s.Product_ID = p.Product_ID
GROUP BY p.Category, s.Store_ID
ORDER BY Category_Sales DESC;

04_Inventory_Health.sql
SELECT 
    i.Store_ID,
    i.Product_ID,
    AVG(i.Avg_Inventory) AS Avg_Inventory,
    SUM(s.Total_Sales) AS Total_Sales
FROM INVENTORY i
JOIN SALES s ON i.Store_ID = s.Store_ID AND i.Product_ID = s.Product_ID
GROUP BY i.Store_ID, i.Product_ID;


