----Sales Trend Analysis
-----Monthly wise sales trend over the stores, location for both year(2022 & 2023)
SELECT
    DATEADD(MONTH, DATEDIFF(MONTH, 0, sa.[Date]), 0) AS Month_Start,
    YEAR(sa.[Date]) AS [Year],
    sa.Store_ID,
    st.Store_Name,
    st.Store_City,
    st.Store_Location,
    SUM(sa.Units * p.Product_Retail_Price) AS Total_Sales,
    SUM(sa.Units) AS Total_Units
FROM SALES AS sa
JOIN STORES AS st   ON sa.Store_ID  = st.Store_ID
JOIN PRODUCTS AS p  ON sa.Product_ID = p.Product_ID
WHERE sa.[Date] BETWEEN '2022-01-01' AND '2023-12-31'
GROUP BY
    DATEADD(MONTH, DATEDIFF(MONTH, 0, sa.[Date]), 0),
    YEAR(sa.[Date]),
    sa.Store_ID, st.Store_Name, st.Store_City, st.Store_Location
ORDER BY Month_Start, sa.Store_ID;
---Stores performance Analysis-
---Find the sales trend over the different Stores and find the best and least five stores as per the performance in one query.
---Does the area of store location  effect the sales of the product
WITH StorePerformance AS (
    SELECT
        sa.Store_ID,
        st.Store_Name,
        st.Store_Location,
        SUM(sa.Units * p.Product_Retail_Price) AS Total_Sales
    FROM SALES AS sa
    JOIN PRODUCTS AS p ON sa.Product_ID = p.Product_ID
    JOIN STORES   AS st ON sa.Store_ID = st.Store_ID
    WHERE sa.[Date] BETWEEN '2022-01-01' AND '2023-12-31'
    GROUP BY sa.Store_ID, st.Store_Name, st.Store_Location
),
Ranked AS (
    SELECT
      sp.*,
      RANK() OVER (ORDER BY sp.Total_Sales DESC) AS RankDesc,
      RANK() OVER (ORDER BY sp.Total_Sales ASC)  AS RankAsc
    FROM StorePerformance sp
)
SELECT
  Store_ID, Store_Name, Store_Location, Total_Sales,
  CASE
    WHEN RankDesc <= 5 THEN 'Top 5'
    WHEN RankAsc  <= 5 THEN 'Bottom 5'
    ELSE 'Other'
  END AS PerformanceBucket,
  RankDesc, RankAsc
FROM Ranked
WHERE RankDesc <= 5 OR RankAsc <= 5
ORDER BY PerformanceBucket, Total_Sales DESC;

SELECT
    st.Store_Location,
    SUM(sa.Units * p.Product_Retail_Price) AS Total_Sales,
    AVG(CONVERT(decimal(18,2), sa.Units * p.Product_Retail_Price)) AS Avg_Sales_Per_Row
FROM SALES AS sa
JOIN STORES   AS st ON sa.Store_ID = st.Store_ID
JOIN PRODUCTS AS p  ON sa.Product_ID = p.Product_ID
WHERE sa.[Date] BETWEEN '2022-01-01' AND '2023-12-31'
GROUP BY st.Store_Location
ORDER BY Total_Sales DESC;
---Product performance Analysis-
---Find out the report of Product and Store relationship towards sale.
---Is there any category that outshines the rest .High demanded product among all locations as per the sales.
SELECT
    st.Store_Name,
    st.Store_Location,
    p.Product_Name,
    p.Product_Category,
    SUM(sa.Units) AS Total_Units_Sold,
    SUM(sa.Units * p.Product_Retail_Price) AS Total_Sales
FROM SALES AS sa
JOIN PRODUCTS AS p ON sa.Product_ID = p.Product_ID
JOIN STORES AS st ON sa.Store_ID = st.Store_ID
WHERE sa.[Date] BETWEEN '2022-01-01' AND '2023-12-31'
GROUP BY
    st.Store_Name,
    st.Store_Location,
    p.Product_Name,
    p.Product_Category
ORDER BY
    st.Store_Name,
    Total_Sales DESC;

	SELECT
    p.Product_Category,
    SUM(sa.Units) AS Total_Units_Sold,
    SUM(sa.Units * p.Product_Retail_Price) AS Total_Sales
FROM SALES AS sa
JOIN PRODUCTS AS p ON sa.Product_ID = p.Product_ID
WHERE sa.[Date] BETWEEN '2022-01-01' AND '2023-12-31'
GROUP BY p.Product_Category
ORDER BY Total_Sales DESC;

SELECT TOP (1)
    p.Product_ID,
    p.Product_Name,
    p.Product_Category,
    SUM(sa.Units) AS Total_Units_Sold,
    SUM(sa.Units * p.Product_Retail_Price) AS Total_Sales
FROM SALES AS sa
JOIN PRODUCTS AS p ON sa.Product_ID = p.Product_ID
WHERE sa.[Date] BETWEEN '2022-01-01' AND '2023-12-31'
GROUP BY p.Product_ID, p.Product_Name, p.Product_Category
ORDER BY Total_Sales DESC;
----Inventory Health analysis
----Find out the avg_inventory as per the store and product.
SELECT
    i.Store_ID,
    st.Store_Name,
    i.Product_ID,
    p.Product_Name,
    AVG(CONVERT(decimal(18,2), i.Stock_On_Hand)) AS Avg_Stock_On_Hand
FROM INVENTORY AS i
JOIN STORES   AS st ON i.Store_ID  = st.Store_ID
JOIN PRODUCTS AS p  ON i.Product_ID = p.Product_ID
GROUP BY i.Store_ID, st.Store_Name, i.Product_ID, p.Product_Name
ORDER BY i.Store_ID, Avg_Stock_On_Hand DESC;



