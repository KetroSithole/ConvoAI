/*
  Simple table setup for class use.
  Run this after 01_create_databases.sql
*/

/* =========================
   1) STAGING DATABASE TABLE
   ========================= */
USE stg_database;
GO

IF OBJECT_ID('dbo.pc_sales_raw', 'U') IS NOT NULL
    DROP TABLE dbo.pc_sales_raw;
GO

CREATE TABLE dbo.pc_sales_raw (
    Continent NVARCHAR(50),
    CountryOrState NVARCHAR(100),
    ProvinceOrCity NVARCHAR(100),
    ShopName NVARCHAR(150),
    ShopAge INT,
    PCMake NVARCHAR(100),
    PCModel NVARCHAR(150),
    StorageType NVARCHAR(50),
    CustomerName NVARCHAR(100),
    CustomerSurname NVARCHAR(100),
    CustomerContactNumber NVARCHAR(50),
    CustomerEmailAddress NVARCHAR(255),
    SalesPersonName NVARCHAR(150),
    SalesPersonDepartment NVARCHAR(100),
    CostPrice DECIMAL(12,2),
    SalePrice DECIMAL(12,2),
    PaymentMethod NVARCHAR(50),
    DiscountAmount DECIMAL(12,2),
    PurchaseDate DATE,
    ShipDate DATE,
    FinanceAmount DECIMAL(12,2),
    RAM NVARCHAR(20),
    CreditScore INT,
    Channel NVARCHAR(20),
    PriorityLevel NVARCHAR(20),
    CostOfRepairs DECIMAL(12,2),
    TotalSalesPerEmployee DECIMAL(12,2),
    PCMarketPrice DECIMAL(12,2),
    StorageCapacity NVARCHAR(20)
);
GO

/* =========================
   2) DWH STAR SCHEMA TABLES
   ========================= */
USE dwh_db;
GO

IF OBJECT_ID('dbo.fact_sales', 'U') IS NOT NULL DROP TABLE dbo.fact_sales;
IF OBJECT_ID('dbo.dim_date', 'U') IS NOT NULL DROP TABLE dbo.dim_date;
IF OBJECT_ID('dbo.dim_product', 'U') IS NOT NULL DROP TABLE dbo.dim_product;
IF OBJECT_ID('dbo.dim_customer', 'U') IS NOT NULL DROP TABLE dbo.dim_customer;
IF OBJECT_ID('dbo.dim_salesperson', 'U') IS NOT NULL DROP TABLE dbo.dim_salesperson;
IF OBJECT_ID('dbo.dim_shop', 'U') IS NOT NULL DROP TABLE dbo.dim_shop;
IF OBJECT_ID('dbo.dim_payment_method', 'U') IS NOT NULL DROP TABLE dbo.dim_payment_method;
IF OBJECT_ID('dbo.dim_channel', 'U') IS NOT NULL DROP TABLE dbo.dim_channel;
IF OBJECT_ID('dbo.dim_priority', 'U') IS NOT NULL DROP TABLE dbo.dim_priority;
GO

CREATE TABLE dbo.dim_date (
    DateKey INT IDENTITY(1,1) PRIMARY KEY,
    FullDate DATE NOT NULL
);
GO

CREATE TABLE dbo.dim_product (
    ProductKey INT IDENTITY(1,1) PRIMARY KEY,
    PCMake NVARCHAR(100),
    PCModel NVARCHAR(150),
    StorageType NVARCHAR(50),
    RAM NVARCHAR(20),
    StorageCapacity NVARCHAR(20)
);
GO

CREATE TABLE dbo.dim_customer (
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName NVARCHAR(100),
    CustomerSurname NVARCHAR(100),
    CustomerContactNumber NVARCHAR(50),
    CustomerEmailAddress NVARCHAR(255),
    CreditScore INT
);
GO

CREATE TABLE dbo.dim_salesperson (
    SalesPersonKey INT IDENTITY(1,1) PRIMARY KEY,
    SalesPersonName NVARCHAR(150),
    SalesPersonDepartment NVARCHAR(100)
);
GO

CREATE TABLE dbo.dim_shop (
    ShopKey INT IDENTITY(1,1) PRIMARY KEY,
    ShopName NVARCHAR(150),
    ShopAge INT,
    ProvinceOrCity NVARCHAR(100),
    CountryOrState NVARCHAR(100),
    Continent NVARCHAR(50)
);
GO

CREATE TABLE dbo.dim_payment_method (
    PaymentMethodKey INT IDENTITY(1,1) PRIMARY KEY,
    PaymentMethod NVARCHAR(50)
);
GO

CREATE TABLE dbo.dim_channel (
    ChannelKey INT IDENTITY(1,1) PRIMARY KEY,
    Channel NVARCHAR(20)
);
GO

CREATE TABLE dbo.dim_priority (
    PriorityKey INT IDENTITY(1,1) PRIMARY KEY,
    PriorityLevel NVARCHAR(20)
);
GO


