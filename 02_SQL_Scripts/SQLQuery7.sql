USE SupplyChain_DW;
GO

CREATE TABLE DimCustomer (
    CustomerSK INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    FName NVARCHAR(50),
    LName NVARCHAR(50),
    Email NVARCHAR(100),
    Segment NVARCHAR(50),
    City NVARCHAR(50),
    State NVARCHAR(50),
    Country NVARCHAR(50),
    Street NVARCHAR(150),
    Zipcode NVARCHAR(20),
    Latitude DECIMAL(10,6),
    Longitude DECIMAL(10,6),
    IsCurrent BIT,
    StartDate DATETIME,
    EndDate DATETIME
);
GO

CREATE TABLE DimProduct (
    ProductSK INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT,
    ProductName NVARCHAR(150),
    ProductPrice DECIMAL(12,2),
    ProductStatus NVARCHAR(50),
    CategoryID INT,
    CategoryName NVARCHAR(100),
    DepartmentID INT,
    DepartmentName NVARCHAR(100),
    ProductDescription NVARCHAR(MAX)
);
GO

CREATE TABLE DimShipping (
    ShippingSK INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    ShippingDate DATE,
    ShippingMode NVARCHAR(50),
    DeliveryStatus NVARCHAR(50),
    LateDeliveryRisk INT,
    DaysForShippingReal INT,
    DaysForShipmentScheduled INT
);
GO

CREATE TABLE DimDate (
    DateSK INT PRIMARY KEY,
    FullDate DATE,
    [Year] INT,
    Quarter INT,
    [Month] INT,
    DayOfMonth INT,
    DayOfWeek NVARCHAR(20)
);
GO

CREATE TABLE FactOrders (
    FactOrderSK INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    CustomerSK INT,
    ProductSK INT,
    OrderDateSK INT,
    ShippingSK INT,
    OrderItemID INT,
    Quantity INT,
    Sales DECIMAL(12,2),
    Discount DECIMAL(12,2),
    DiscountRate DECIMAL(12,4),
    ProductPrice DECIMAL(12,2),
    ProfitRatio DECIMAL(12,4),
    OrderItemTotal DECIMAL(12,2),
    OrderProfitPerOrder DECIMAL(12,2),
    BenefitPerOrder DECIMAL(12,2),
    SalesPerCustomer DECIMAL(12,2),
    accm_txn_create_time DATETIME,
    accm_txn_complete_time DATETIME NULL,
    txn_process_time_hours INT NULL
);
GO

USE SupplyChain_DW;
GO

DECLARE @StartDate DATE = '2025-01-01';
DECLARE @EndDate DATE = '2025-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO DimDate (DateSK, FullDate, [Year], Quarter, [Month], DayOfMonth, DayOfWeek)
    VALUES (
        CONVERT(INT, FORMAT(@StartDate, 'yyyyMMdd')),
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        MONTH(@StartDate),
        DAY(@StartDate),
        DATENAME(WEEKDAY, @StartDate)
    );

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END
GO

SELECT name
FROM sys.databases
WHERE name = 'SupplyChain_Staging';

USE SupplyChain_Staging;
GO

SELECT TOP 10 * FROM dbo.StgCustomer;
SELECT TOP 10 * FROM dbo.StgProduct;
SELECT TOP 10 * FROM dbo.StgShipping;

USE SupplyChain_SourceDB;
GO

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

USE SupplyChain_SourceDB;
GO
SELECT COUNT(*) FROM dbo.Orders_Raw;

SELECT TOP 10 * FROM dbo.StgOrders;

USE SupplyChain_DW;
GO

DROP TABLE IF EXISTS FactOrders;
DROP TABLE IF EXISTS DimCustomer;
DROP TABLE IF EXISTS DimShipping;
DROP TABLE IF EXISTS DimProduct;
DROP TABLE IF EXISTS DimDate;
GO

USE SupplyChain_DW;
GO

-- DimDate
CREATE TABLE DimDate (
    DateSK INT PRIMARY KEY,
    FullDate DATE,
    [Year] INT,
    Quarter INT,
    [Month] INT,
    DayOfMonth INT,
    DayOfWeek NVARCHAR(20)
);

-- DimProduct
CREATE TABLE DimProduct (
    ProductSK INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT,
    ProductName NVARCHAR(150),
    ProductPrice DECIMAL(12,2),
    CategoryID INT,
    CategoryName NVARCHAR(100),
    DepartmentID INT,
    DepartmentName NVARCHAR(100)
);

-- DimShipping
CREATE TABLE DimShipping (
    ShippingSK INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    ShippingDate DATETIME,  -- fixed
    ShippingMode NVARCHAR(50),
    DeliveryStatus NVARCHAR(50),
    LateDeliveryRisk INT,
    DaysShippingReal INT,
    DaysShippingScheduled INT
);

-- DimCustomer (SCD)
CREATE TABLE DimCustomer (
    CustomerSK INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    FName NVARCHAR(50),
    LName NVARCHAR(50),
    Email NVARCHAR(100),
    Segment NVARCHAR(50),
    City NVARCHAR(50),
    State NVARCHAR(50),
    Country NVARCHAR(50),
    Zipcode NVARCHAR(20),
    IsCurrent BIT,
    StartDate DATETIME,
    EndDate DATETIME
);

-- FactOrders (simplified to match staging)
CREATE TABLE FactOrders (
    FactOrderSK INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    CustomerSK INT,
    ProductSK INT,
    OrderDateSK INT,
    ShippingSK INT,
    Quantity INT,
    Sales DECIMAL(12,2),
    Total DECIMAL(12,2),
    Profit DECIMAL(12,2),
    Status NVARCHAR(50),
    City NVARCHAR(50),
    Country NVARCHAR(50),
    accm_txn_create_time DATETIME,
    accm_txn_complete_time DATETIME NULL,
    txn_process_time_hours INT NULL
);
GO

TRUNCATE TABLE DimDate;

DECLARE @StartDate DATE = '2018-01-01';
DECLARE @EndDate DATE = '2018-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO DimDate (DateSK, FullDate, [Year], Quarter, [Month], DayOfMonth, DayOfWeek)
    VALUES (
        CONVERT(INT, FORMAT(@StartDate, 'yyyyMMdd')),
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        MONTH(@StartDate),
        DAY(@StartDate),
        DATENAME(WEEKDAY, @StartDate)
    );

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END
GO


USE SupplyChain_Staging;
GO
SELECT CustomerID, COUNT(*) AS Count
FROM SupplyChain_Staging.dbo.StgCustomer
GROUP BY CustomerID
HAVING COUNT(*) > 1;

SELECT ProductID, COUNT(*) AS Count
FROM SupplyChain_Staging.dbo.StgProduct
GROUP BY ProductID
HAVING COUNT(*) > 1;

SELECT OrderID, COUNT(*) AS Count
FROM SupplyChain_Staging.dbo.StgOrders
GROUP BY OrderID
HAVING COUNT(*) > 1;

SELECT OrderID, COUNT(*) AS Count
FROM SupplyChain_Staging.dbo.StgShipping
GROUP BY OrderID
HAVING COUNT(*) > 1;

USE SupplyChain_DW;
GO

SELECT TOP 10 * FROM dbo.DimProduct;

SELECT ProductID, COUNT(*) AS Cnt
FROM dbo.DimProduct
GROUP BY ProductID
HAVING COUNT(*) > 1;

USE SupplyChain_DW;
GO

SELECT TOP 10 * FROM dbo.DimShipping;

SELECT OrderID, COUNT(*) AS Cnt
FROM dbo.DimShipping
GROUP BY OrderID
HAVING COUNT(*) > 1;

SELECT TOP 10 * 
FROM SupplyChain_DW.dbo.DimCustomer;

SELECT CustomerID, COUNT(*) 
FROM SupplyChain_DW.dbo.DimCustomer
GROUP BY CustomerID
HAVING COUNT(*) > 1;

SELECT TOP 10 * FROM FactOrders;

USE SupplyChain_DW;
GO

SELECT COUNT(*) AS FactRowCount
FROM dbo.FactOrders;

USE SupplyChain_DW;
GO

SELECT COUNT(*) AS CustomerRows FROM dbo.DimCustomer;
SELECT COUNT(*) AS ProductRows FROM dbo.DimProduct;
SELECT COUNT(*) AS ShippingRows FROM dbo.DimShipping;
SELECT COUNT(*) AS DateRows FROM dbo.DimDate;

USE SupplyChain_Staging;
GO

SELECT COUNT(*) AS StgOrderRows
FROM dbo.StgOrders;

USE SupplyChain_DW;
GO

SELECT MIN(FullDate) AS MinDate, MAX(FullDate) AS MaxDate
FROM dbo.DimDate;

USE SupplyChain_DW;
GO

SELECT COUNT(*) AS FactRowCount FROM dbo.FactOrders;
SELECT COUNT(*) AS CustomerRows FROM dbo.DimCustomer;
SELECT COUNT(*) AS ProductRows FROM dbo.DimProduct;
SELECT COUNT(*) AS ShippingRows FROM dbo.DimShipping;
SELECT COUNT(*) AS DateRows FROM dbo.DimDate;

USE SupplyChain_Staging;
GO

SELECT COUNT(*) AS StgOrderRows FROM dbo.StgOrders;
SELECT MIN(CAST(OrderDate AS DATE)) AS MinOrderDate,
       MAX(CAST(OrderDate AS DATE)) AS MaxOrderDate
FROM dbo.StgOrders;

USE SupplyChain_DW;
GO

SELECT MIN(FullDate) AS MinDate, MAX(FullDate) AS MaxDate
FROM dbo.DimDate;

USE SupplyChain_DW;
GO

TRUNCATE TABLE dbo.DimDate;
GO

DECLARE @StartDate DATE = '2015-01-01';
DECLARE @EndDate DATE = '2018-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO dbo.DimDate (DateSK, FullDate, [Year], Quarter, [Month], DayOfMonth, DayOfWeek)
    VALUES (
        CONVERT(INT, FORMAT(@StartDate, 'yyyyMMdd')),
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        MONTH(@StartDate),
        DAY(@StartDate),
        DATENAME(WEEKDAY, @StartDate)
    );

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END
GO

SELECT MIN(FullDate) AS MinDate, MAX(FullDate) AS MaxDate
FROM dbo.DimDate;

USE SupplyChain_DW;
GO

TRUNCATE TABLE dbo.FactOrders;

SELECT COUNT(*) AS FactRowCount
FROM dbo.FactOrders;

SELECT TOP 10
    OrderID,
    CustomerSK,
    ProductSK,
    OrderDateSK,
    ShippingSK,
    Quantity,
    Sales
FROM dbo.FactOrders;

USE SupplyChain_DW;
GO

SELECT TOP 10 OrderID, accm_txn_create_time
FROM dbo.FactOrders;

USE SupplyChain_DW;
GO

SELECT TOP 20
    OrderID,
    accm_txn_create_time,
    accm_txn_complete_time,
    txn_process_time_hours
FROM dbo.FactOrders;

ALTER TABLE FactOrders
ADD CONSTRAINT FK_FactOrders_DimCustomer
FOREIGN KEY (CustomerSK) REFERENCES DimCustomer(CustomerSK);

ALTER TABLE FactOrders
ADD CONSTRAINT FK_FactOrders_DimProduct
FOREIGN KEY (ProductSK) REFERENCES DimProduct(ProductSK);

ALTER TABLE FactOrders
ADD CONSTRAINT FK_FactOrders_DimShipping
FOREIGN KEY (ShippingSK) REFERENCES DimShipping(ShippingSK);

ALTER TABLE FactOrders
ADD CONSTRAINT FK_FactOrders_DimDate
FOREIGN KEY (OrderDateSK) REFERENCES DimDate(DateSK);
