#Q0
CREATE DATABASE adventureworks;
use adventureworks;
show tables;

CREATE TABLE FactInternetSales (
    ProductKey INT,
    OrderDateKey INT,
    DueDateKey INT,
    ShipDateKey INT,
    CustomerKey INT,
    SalesOrderNumber BIGINT,
    OrderQuantity INT,
    UnitPrice DECIMAL(10,2),
    UnitDiscount DECIMAL(5,2),
    SalesAmount DECIMAL(10,2)
);
INSERT INTO FactInternetSales VALUES
(573,20130101,20130113,20130108,11433,5051259,1,2384.07,0.00,2384.07);

CREATE TABLE FactInternetSalesNew (
    ProductKey INT,
    OrderDateKey INT,
    CustomerKey INT,
    SalesAmount DECIMAL(10,2),
    OrderQuantity INT
);

INSERT INTO FactInternetSalesNew VALUES
(1,20130201,12001,1500.00,2),
(2,20130315,12002,2200.00,1);

CREATE TABLE DimProduct (
    ProductKey INT,
    ProductName VARCHAR(255),
    EnglishProductName VARCHAR(255),
    UnitPrice DECIMAL(10,2)
);

INSERT INTO DimProduct VALUES
(1,'Adjustable Race','Adjustable Race',1500.00),
(2,'Bearing Ball','Bearing Ball',2200.00),
(573,'Mountain Bike','Mountain Bike',2384.07);

CREATE TABLE DimCustomer (
    CustomerKey INT,
    FirstName VARCHAR(50),
    LastName VARCHAR(50)
);

INSERT INTO DimCustomer VALUES
(11433,'Rahul','Menon'),
(12001,'Anil','Kumar'),
(12002,'Suresh','Das');

CREATE TABLE FactInternetSales_Combined AS
SELECT ProductKey, SalesAmount, OrderQuantity
FROM FactInternetSales
UNION ALL
SELECT ProductKey, SalesAmount, OrderQuantity
FROM FactInternetSalesNew;

#Q1
SELECT
    f.ProductKey,
    p.ProductName,
    f.SalesAmount,
    f.OrderQuantity
FROM FactInternetSales_Combined f
LEFT JOIN DimProduct p
ON f.ProductKey = p.ProductKey;

#Q2

SELECT
    f.SalesOrderNumber,
    f.CustomerKey,
    c.FirstName,
    c.LastName
FROM FactInternetSales f
JOIN DimCustomer c
ON f.CustomerKey = c.CustomerKey;

SELECT
    f.SalesOrderNumber,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerFullName
FROM FactInternetSales f
JOIN DimCustomer c
ON f.CustomerKey = c.CustomerKey;

SELECT
    f.SalesOrderNumber,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerFullName,
    p.EnglishProductName,
    f.UnitPrice,
    f.OrderQuantity,
    f.SalesAmount
FROM FactInternetSales f
JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
JOIN DimProduct p ON f.ProductKey = p.ProductKey;

#Q3

SELECT
    OrderDateKey,
    d.OrderDate,
    YEAR(d.OrderDate) AS Year,
    MONTH(d.OrderDate) AS MonthNo,
    MONTHNAME(d.OrderDate) AS MonthFullName,
    CONCAT('Q', QUARTER(d.OrderDate)) AS Quarter,
    DATE_FORMAT(d.OrderDate, '%Y-%b') AS YearMonth,
    WEEKDAY(d.OrderDate) + 1 AS WeekdayNo,
    DAYNAME(d.OrderDate) AS WeekdayName,

    CASE
        WHEN MONTH(d.OrderDate) >= 4 THEN MONTH(d.OrderDate) - 3
        ELSE MONTH(d.OrderDate) + 9
    END AS FinancialMonth,

    CASE
        WHEN MONTH(d.OrderDate) BETWEEN 4 AND 6 THEN 'Q1'
        WHEN MONTH(d.OrderDate) BETWEEN 7 AND 9 THEN 'Q2'
        WHEN MONTH(d.OrderDate) BETWEEN 10 AND 12 THEN 'Q3'
        ELSE 'Q4'
    END AS FinancialQuarter
FROM (
    SELECT
        OrderDateKey,
        STR_TO_DATE(OrderDateKey,'%Y%m%d') AS OrderDate
    FROM FactInternetSales
) d;

#Q4

SELECT
    UnitPrice,
    OrderQuantity,
    UnitDiscount,
    UnitPrice * OrderQuantity * (1 - UnitDiscount) AS CalculatedSalesAmount
FROM FactInternetSales;


#Q5
ALTER TABLE FactInternetSales
ADD UnitCost DECIMAL(10,2);

set sql_safe_updates=0;
UPDATE FactInternetSales
SET UnitCost = 1800.00
WHERE ProductKey = 573;

SELECT
    ProductKey,
    UnitCost,
    OrderQuantity,
    UnitCost * OrderQuantity AS ProductionCost
FROM FactInternetSales;

#Q6 
SELECT
    ProductKey,
    SalesAmount,
    UnitCost,
    OrderQuantity,
    (UnitCost * OrderQuantity) AS ProductionCost,
    SalesAmount - (UnitCost * OrderQuantity) AS Profit
FROM FactInternetSales;

#Q7
SELECT 
    MONTHNAME(order_date) AS Month,
    SUM(sales_amount) AS Total_Sales
FROM sales
WHERE YEAR(order_date) = 2023
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY MONTH(order_date);

#Q8
SELECT 
    YEAR(order_date) AS Year,
    SUM(sales_amount) AS Total_Sales
FROM sales
GROUP BY YEAR(order_date)
ORDER BY Year;

#Q9

CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    FullDate DATE,
    Year INT,
    MonthNumberOfYear INT,
    EnglishMonthName VARCHAR(20),
    DayNumberOfMonth INT
);
DESC DimDate;
INSERT INTO DimDate 
(DateKey, FullDate, Year, MonthNumberOfYear, EnglishMonthName, DayNumberOfMonth)
VALUES
(20190101, '2019-01-01', 2019, 1, 'January', 1),
(20190201, '2019-02-01', 2019, 2, 'February', 1),
(20190301, '2019-03-01', 2019, 3, 'March', 1);
SELECT * FROM DimDate;
SELECT 
    f.OrderDateKey,
    d.FullDate,
    d.Year,
    d.EnglishMonthName
FROM FactInternetSales f
JOIN DimDate d
    ON f.OrderDateKey = d.DateKey
LIMIT 10;
SELECT 
    d.Year,
    d.MonthNumberOfYear AS MonthNo,
    d.EnglishMonthName AS MonthName,
    ROUND(
        SUM(f.UnitPrice * f.OrderQuantity * (1 - f.UnitPriceDiscountPct)), 
        2
    ) AS MonthlySales
FROM FactInternetSales f
JOIN DimDate d
    ON f.OrderDateKey = d.DateKey
GROUP BY 
    d.Year,
    d.MonthNumberOfYear,
    d.EnglishMonthName
ORDER BY 
    d.Year,
    d.MonthNumberOfYear;

#10
SELECT 
    Quarter,
    ROUND(SUM(SalesAmount), 2) AS QuarterSales
FROM (
    SELECT
        FLOOR((d.MonthNumberOfYear - 1) / 3) + 1 AS Quarter,
        (f.UnitPrice * f.OrderQuantity * (1 - f.UnitPriceDiscountPct)) AS SalesAmount
    FROM FactInternetSales f
    JOIN DimDate d
        ON f.OrderDateKey = d.DateKey
) t
GROUP BY Quarter
ORDER BY Quarter;
SELECT DISTINCT OrderDateKey
FROM FactInternetSales
LIMIT 10;
SELECT DateKey, FullDate
FROM DimDate
LIMIT 10;

#q11
SELECT 
    SUBSTRING(OrderDateKey, 1, 4) AS SalesYear,
    SUM(SalesAmount) AS TotalSalesAmount,
    SUM(UnitCost * OrderQuantity) AS TotalProductionCost
FROM factinternetsales
GROUP BY SUBSTRING(OrderDateKey, 1, 4)
ORDER BY SalesYear;


#q12

SELECT 
    p.EnglishProductName AS ProductName,
    SUM(f.SalesAmount) AS TotalSales
FROM factinternetsales f
JOIN dimproduct p 
    ON f.ProductKey = p.ProductKey
GROUP BY p.EnglishProductName
ORDER BY TotalSales DESC;


SELECT 
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    SUM(f.SalesAmount) AS TotalSales
FROM factinternetsales f
JOIN dimcustomer c 
    ON f.CustomerKey = c.CustomerKey
GROUP BY CustomerName
ORDER BY TotalSales DESC;

SELECT 
    g.EnglishCountryRegionName AS Region,
    SUM(f.SalesAmount) AS TotalSales
FROM factinternetsales f
JOIN dimgeography g 
    ON f.SalesTerritoryKey = g.SalesTerritoryKey
GROUP BY g.EnglishCountryRegionName
ORDER BY TotalSales DESC;