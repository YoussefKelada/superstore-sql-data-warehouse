Use MiniProject0
GO

-- Total Sales 
SELECT 
    SUM(Sales) AS Total_Sales
FROM FactOrderDetails;

-- Total profit
SELECT SUM(Profit) AS Total_profit
FROM FactOrderDetails;

-- Total Orders And Customers
SELECT
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    COUNT(DISTINCT o.CustomerID) AS TotalCx
FROM FactOrderDetails f
JOIN DimOrders o
    ON f.OrderID = o.OrderID;

-- Sales and Profit per Category 
SELECT
    p.Category,
    SUM(f.Sales) AS Total_Sales,
    SUM(f.Profit) AS Total_Profit
FROM FactOrderDetails f
JOIN DimProduct p
    ON f.ProductID = p.ProductID
GROUP BY
    p.Category
ORDER BY
    Total_Sales DESC;

-- Sales and Profit per Region
SELECT
    l.Region,
    SUM(f.Sales) AS Total_Sales,
    SUM(f.Profit) AS Total_Profit
FROM FactOrderDetails f
JOIN DimOrders o
    ON f.OrderID = o.OrderID
JOIN DimLocation l
    ON o.LocationID = l.LocationID
GROUP BY
    l.Region
ORDER BY
    Total_Sales DESC;

-- Top 5 Customers by sales 
SELECT TOP 5
    c.CustomerID,
    c.CustomerName,
    SUM(f.Sales) AS Total_Sales,
    SUM(f.Profit) AS Total_Profit
FROM FactOrderDetails f
JOIN DimOrders o
    ON f.OrderID = o.OrderID
JOIN DimCustomer c
    ON o.CustomerID = c.CustomerID
GROUP BY
    c.CustomerID,
    c.CustomerName
ORDER BY
    Total_Sales DESC;

-- Top 10 Products by profit 
SELECT TOP 10
    p.ProductID,
    p.ProductName,
    p.Category,
    SUM(f.Profit) AS Total_Profit
FROM FactOrderDetails f
JOIN DimProduct p
    ON f.ProductID = p.ProductID
GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category
ORDER BY
    Total_Profit DESC;

-- Subquery: products with sales above the average product sales 
SELECT
    p.ProductID,
    p.ProductName,
    SUM(f.Sales) AS Total_Sales
FROM FactOrderDetails f
JOIN DimProduct p
    ON f.ProductID = p.ProductID
GROUP BY
    p.ProductID,
    p.ProductName
HAVING SUM(f.Sales) > (
    SELECT AVG(ProductSales)
    FROM (
        SELECT
            ProductID,
            SUM(Sales) AS ProductSales
        FROM FactOrderDetails
        GROUP BY ProductID
    ) AS ProductTotals
)
ORDER BY
    Total_Sales DESC;

-- CASE: categorizing customers by total sales 
SELECT
    c.CustomerID,
    c.CustomerName,
    SUM(f.Sales) AS Total_Sales,
    CASE
        WHEN SUM(f.Sales) >= 10000 THEN 'High Value Cx'
        WHEN SUM(f.Sales) >= 5000 THEN 'Medium Value Cx'
        ELSE 'Low Value Cx'
    END AS CustomerSegment
FROM FactOrderDetails f
JOIN DimOrders o
    ON f.OrderID = o.OrderID
JOIN DimCustomer c
    ON o.CustomerID = c.CustomerID
GROUP BY
    c.CustomerID,
    c.CustomerName
ORDER BY
    Total_Sales DESC;

-- 1st CTE: monthly sales
WITH MonthlySales AS
(
    SELECT
        YEAR(o.OrderDate) AS SalesYear,
        MONTH(o.OrderDate) AS SalesMonth,
        SUM(f.Sales) AS TotalSales
    FROM FactOrderDetails f
    JOIN DimOrders o
        ON f.OrderID = o.OrderID
    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate)
)
SELECT
    SalesYear,
    SalesMonth,
    TotalSales
FROM MonthlySales
ORDER BY
    SalesYear,
    SalesMonth;

-- Sales by ship mode
SELECT
    o.ShipMode,
    SUM(f.Sales) AS TotalSales,
    SUM(f.Profit) AS TotalProfit
FROM FactOrderDetails f
JOIN DimOrders o
    ON f.OrderID = o.OrderID
GROUP BY
    o.ShipMode
ORDER BY
    TotalSales DESC;

-- Sales by customer segment
SELECT
    c.Segment,
    COUNT(DISTINCT c.CustomerID) AS TotalCustomers,
    SUM(f.Sales) AS TotalSales,
    SUM(f.Profit) AS TotalProfit
FROM FactOrderDetails f
JOIN DimOrders o
    ON f.OrderID = o.OrderID
JOIN DimCustomer c
    ON o.CustomerID = c.CustomerID
GROUP BY
    c.Segment
ORDER BY
    TotalSales DESC;
GO

-- View 
CREATE VIEW vw_CategoryPerformance
AS
SELECT
    p.Category,
    SUM(f.Sales) AS TotalSales,
    SUM(f.Profit) AS TotalProfit,
    SUM(f.Quantity) AS TotalQuantity
FROM FactOrderDetails f
JOIN DimProduct p
    ON f.ProductID = p.ProductID
GROUP BY
    p.Category;
GO

-- Stored procedure
CREATE PROCEDURE GetSalesReport
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN

    SELECT
        SUM(f.Sales) AS TotalSales,
        SUM(f.Profit) AS TotalProfit,
        SUM(f.Quantity) AS TotalQuantity,
        COUNT(DISTINCT f.OrderID) AS TotalOrders
    FROM FactOrderDetails f
    JOIN DimOrders o
        ON f.OrderID = o.OrderID
    WHERE o.OrderDate BETWEEN @StartDate AND @EndDate;

END;
GO
