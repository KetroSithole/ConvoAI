/*
  Script: 04_load_dwh_dims.sql
  Purpose: Load DWH dimension tables from stg_database.dbo.pc_sales_raw
  Simple version for teaching.
*/

/* =========================
   1) LOAD DATE DIMENSION
   ========================= */
USE dwh_db;
GO

TRUNCATE TABLE dbo.dim_date;

INSERT INTO dbo.dim_date (FullDate)
SELECT DISTINCT PurchaseDate
FROM stg_database.dbo.pc_sales_raw
WHERE PurchaseDate IS NOT NULL
UNION
SELECT DISTINCT ShipDate
FROM stg_database.dbo.pc_sales_raw
WHERE ShipDate IS NOT NULL;
GO

/* =========================
   2) LOAD PRODUCT DIMENSION
   ========================= */
TRUNCATE TABLE dbo.dim_product;

INSERT INTO dbo.dim_product (PCMake, PCModel, StorageType, RAM, StorageCapacity)
SELECT DISTINCT
    PCMake,
    PCModel,
    StorageType,
    RAM,
    StorageCapacity
FROM stg_database.dbo.pc_sales_raw;
GO

/* ==========================
   3) LOAD CUSTOMER DIMENSION
   ========================== */
TRUNCATE TABLE dbo.dim_customer;

INSERT INTO dbo.dim_customer (
    CustomerName,
    CustomerSurname,
    CustomerContactNumber,
    CustomerEmailAddress,
    CreditScore
)
SELECT DISTINCT
    CustomerName,
    CustomerSurname,
    CustomerContactNumber,
    CustomerEmailAddress,
    CreditScore
FROM stg_database.dbo.pc_sales_raw;
GO

/* =============================
   4) LOAD SALESPERSON DIMENSION
   ============================= */
TRUNCATE TABLE dbo.dim_salesperson;

INSERT INTO dbo.dim_salesperson (SalesPersonName, SalesPersonDepartment)
SELECT DISTINCT
    SalesPersonName,
    SalesPersonDepartment
FROM stg_database.dbo.pc_sales_raw;
GO

/* ======================
   5) LOAD SHOP DIMENSION
   ====================== */
TRUNCATE TABLE dbo.dim_shop;

INSERT INTO dbo.dim_shop (
    ShopName,
    ShopAge,
    ProvinceOrCity,
    CountryOrState,
    Continent
)
SELECT DISTINCT
    ShopName,
    ShopAge,
    ProvinceOrCity,
    CountryOrState,
    Continent
FROM stg_database.dbo.pc_sales_raw;
GO

/* ================================
   6) LOAD PAYMENT METHOD DIMENSION
   ================================ */
TRUNCATE TABLE dbo.dim_payment_method;

INSERT INTO dbo.dim_payment_method (PaymentMethod)
SELECT DISTINCT PaymentMethod
FROM stg_database.dbo.pc_sales_raw;
GO

/* =========================
   7) LOAD CHANNEL DIMENSION
   ========================= */
TRUNCATE TABLE dbo.dim_channel;

INSERT INTO dbo.dim_channel (Channel)
SELECT DISTINCT Channel
FROM stg_database.dbo.pc_sales_raw;
GO

/* ==========================
   8) LOAD PRIORITY DIMENSION
   ========================== */
TRUNCATE TABLE dbo.dim_priority;

INSERT INTO dbo.dim_priority (PriorityLevel)
SELECT DISTINCT PriorityLevel
FROM stg_database.dbo.pc_sales_raw;
GO

/* ==========================
   9) QUICK COUNTS CHECK
   ========================== */
SELECT 'dim_date' AS TableName, COUNT(*) AS RowCount FROM dbo.dim_date
UNION ALL SELECT 'dim_product', COUNT(*) FROM dbo.dim_product
UNION ALL SELECT 'dim_customer', COUNT(*) FROM dbo.dim_customer
UNION ALL SELECT 'dim_salesperson', COUNT(*) FROM dbo.dim_salesperson
UNION ALL SELECT 'dim_shop', COUNT(*) FROM dbo.dim_shop
UNION ALL SELECT 'dim_payment_method', COUNT(*) FROM dbo.dim_payment_method
UNION ALL SELECT 'dim_channel', COUNT(*) FROM dbo.dim_channel
UNION ALL SELECT 'dim_priority', COUNT(*) FROM dbo.dim_priority;
GO
