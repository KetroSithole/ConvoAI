/*
  Script: 03_load_stg_data.sql
  Purpose: Load pc_data.csv into stg_database.dbo.pc_sales_raw
  Notes:
  - Keep this script simple for class demos.
  - Update @CsvPath if your SQL Server cannot access the current path.
*/

USE stg_database;
GO

DECLARE @CsvPath NVARCHAR(4000) = N'C:\Users\ketro\OneDrive - Eduvos\ConvoAI\pc_data.csv';

/* 1) Temporary landing table as text so bad values do not break the load. */
IF OBJECT_ID('tempdb..#pc_sales_csv_text') IS NOT NULL
    DROP TABLE #pc_sales_csv_text;

CREATE TABLE #pc_sales_csv_text (
    Continent NVARCHAR(255),
    CountryOrState NVARCHAR(255),
    ProvinceOrCity NVARCHAR(255),
    ShopName NVARCHAR(255),
    ShopAge NVARCHAR(255),
    PCMake NVARCHAR(255),
    PCModel NVARCHAR(255),
    StorageType NVARCHAR(255),
    CustomerName NVARCHAR(255),
    CustomerSurname NVARCHAR(255),
    CustomerContactNumber NVARCHAR(255),
    CustomerEmailAddress NVARCHAR(255),
    SalesPersonName NVARCHAR(255),
    SalesPersonDepartment NVARCHAR(255),
    CostPrice NVARCHAR(255),
    SalePrice NVARCHAR(255),
    PaymentMethod NVARCHAR(255),
    DiscountAmount NVARCHAR(255),
    PurchaseDate NVARCHAR(255),
    ShipDate NVARCHAR(255),
    FinanceAmount NVARCHAR(255),
    RAM NVARCHAR(255),
    CreditScore NVARCHAR(255),
    Channel NVARCHAR(255),
    PriorityLevel NVARCHAR(255),
    CostOfRepairs NVARCHAR(255),
    TotalSalesPerEmployee NVARCHAR(255),
    PCMarketPrice NVARCHAR(255),
    StorageCapacity NVARCHAR(255)
);

/* 2) Load CSV into the text table. */
DECLARE @sql NVARCHAR(MAX) = N'
BULK INSERT #pc_sales_csv_text
FROM ''' + REPLACE(@CsvPath, '''', '''''') + N'''
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = '','',
    ROWTERMINATOR = ''0x0a'',
    CODEPAGE = ''65001''
);';

EXEC sp_executesql @sql;

/* 3) Clear target table (simple re-load pattern for class). */
TRUNCATE TABLE dbo.pc_sales_raw;

/* 4) Convert and insert into typed staging table. */
INSERT INTO dbo.pc_sales_raw (
    Continent,
    CountryOrState,
    ProvinceOrCity,
    ShopName,
    ShopAge,
    PCMake,
    PCModel,
    StorageType,
    CustomerName,
    CustomerSurname,
    CustomerContactNumber,
    CustomerEmailAddress,
    SalesPersonName,
    SalesPersonDepartment,
    CostPrice,
    SalePrice,
    PaymentMethod,
    DiscountAmount,
    PurchaseDate,
    ShipDate,
    FinanceAmount,
    RAM,
    CreditScore,
    Channel,
    PriorityLevel,
    CostOfRepairs,
    TotalSalesPerEmployee,
    PCMarketPrice,
    StorageCapacity
)
SELECT
    NULLIF(LTRIM(RTRIM(Continent)), ''),
    NULLIF(LTRIM(RTRIM(CountryOrState)), ''),
    NULLIF(LTRIM(RTRIM(ProvinceOrCity)), ''),
    NULLIF(LTRIM(RTRIM(ShopName)), ''),
    TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(ShopAge)), '')),
    NULLIF(LTRIM(RTRIM(PCMake)), ''),
    NULLIF(LTRIM(RTRIM(PCModel)), ''),
    NULLIF(LTRIM(RTRIM(StorageType)), ''),
    NULLIF(LTRIM(RTRIM(CustomerName)), ''),
    NULLIF(LTRIM(RTRIM(CustomerSurname)), ''),
    NULLIF(LTRIM(RTRIM(CustomerContactNumber)), ''),
    NULLIF(LTRIM(RTRIM(CustomerEmailAddress)), ''),
    NULLIF(LTRIM(RTRIM(SalesPersonName)), ''),
    NULLIF(LTRIM(RTRIM(SalesPersonDepartment)), ''),
    TRY_CONVERT(DECIMAL(12,2), NULLIF(LTRIM(RTRIM(CostPrice)), '')),
    TRY_CONVERT(DECIMAL(12,2), NULLIF(LTRIM(RTRIM(SalePrice)), '')),
    NULLIF(LTRIM(RTRIM(PaymentMethod)), ''),
    TRY_CONVERT(DECIMAL(12,2), NULLIF(LTRIM(RTRIM(DiscountAmount)), '')),
    TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(PurchaseDate)), '')),
    TRY_CONVERT(DATE, NULLIF(NULLIF(LTRIM(RTRIM(ShipDate)), ''), 'N/A')),
    TRY_CONVERT(DECIMAL(12,2), NULLIF(LTRIM(RTRIM(FinanceAmount)), '')),
    NULLIF(LTRIM(RTRIM(RAM)), ''),
    TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(CreditScore)), '')),
    NULLIF(LTRIM(RTRIM(Channel)), ''),
    NULLIF(LTRIM(RTRIM(PriorityLevel)), ''),
    TRY_CONVERT(DECIMAL(12,2), NULLIF(LTRIM(RTRIM(CostOfRepairs)), '')),
    TRY_CONVERT(DECIMAL(12,2), NULLIF(LTRIM(RTRIM(TotalSalesPerEmployee)), '')),
    TRY_CONVERT(DECIMAL(12,2), NULLIF(LTRIM(RTRIM(PCMarketPrice)), '')),
    NULLIF(LTRIM(RTRIM(StorageCapacity)), '')
FROM #pc_sales_csv_text;

/* 5) Quick check. */
SELECT COUNT(*) AS LoadedRows
FROM dbo.pc_sales_raw;
GO
