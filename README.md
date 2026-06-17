# PC Sales Medallion Architecture

This project uses a simple Medallion Architecture for teaching:
- Bronze = raw ingestion (landing data as-is)
- Silver = cleaned and typed staging data
- Gold = business-ready dimensional model for reporting

## Dataset Summary
- Source file: `pc_data.csv`
- Total lines: **10,001**
- Header row: **1**
- Data rows: **10,000**
- Columns: **29**

## Medallion Layers

### Bronze Layer (Raw)
Goal: land source data with minimal transformation.

Tables:
- `stg_database.dbo.pc_sales_raw`

Script:
- `sql/03_load_stg_data.sql`

### Silver Layer (Cleaned)
Goal: enforce consistent types and basic cleaning rules.

Current implementation note:
- In this teaching version, Silver cleaning is done in the load process before data is inserted into `pc_sales_raw` (using `TRY_CONVERT`, trimming, and `N/A` handling).

Examples:
- `ShopAge` -> `INT`
- `CostPrice` -> `DECIMAL(12,2)`
- `PurchaseDate` -> `DATE`
- `ShipDate = N/A` -> `NULL`

Script:
- `sql/03_load_stg_data.sql`

### Gold Layer (Serving)
Goal: expose analytics-ready star schema.

Dimension tables:
- `dwh_db.dbo.dim_date`
- `dwh_db.dbo.dim_product`
- `dwh_db.dbo.dim_customer`
- `dwh_db.dbo.dim_salesperson`
- `dwh_db.dbo.dim_shop`
- `dwh_db.dbo.dim_payment_method`
- `dwh_db.dbo.dim_channel`
- `dwh_db.dbo.dim_priority`

Fact table:
- `dwh_db.dbo.fact_sales` (designed, can be loaded next)

Scripts:
- `sql/02_create_tables.sql`
- `sql/04_load_dwh_dims.sql`

## End-to-End Flow Diagram

```mermaid
flowchart LR
	A[pc_data.csv] --> B[Bronze Ingestion]
	B --> C[Silver Cleaning and Typing]
	C --> D[Gold Star Schema]
	D --> E[Power BI / Reports / Dashboards]
```

## Pipeline Flow by Script

```mermaid
flowchart TB
	S1[sql/01_create_databases.sql] --> S2[sql/02_create_tables.sql]
	S2 --> S3[sql/03_load_stg_data.sql]
	S3 --> S4[sql/04_load_dwh_dims.sql]
	S4 --> S5[Load fact_sales script next]
```

## Medallion Detail Diagram

```mermaid
flowchart LR
	subgraph Bronze[Bronze Layer]
		B1[pc_data.csv]
		B2[stg_database.dbo.pc_sales_raw]
		B1 --> B2
	end

	subgraph Silver[Silver Layer]
		C1[Type casting]
		C2[Trim text]
		C3[N/A to NULL]
	end

	subgraph Gold[Gold Layer]
		G1[dwh_db dimensions]
		G2[dwh_db fact_sales]
		G1 --> G2
	end

	B2 --> C1
	B2 --> C2
	B2 --> C3
	C1 --> G1
	C2 --> G1
	C3 --> G1
```

## Gold Star Schema (ER)

```mermaid
erDiagram
	FACT_SALES {
		int FactSalesKey PK
		int DateKey FK
		int ShipDateKey FK
		int ProductKey FK
		int CustomerKey FK
		int SalesPersonKey FK
		int ShopKey FK
		int PaymentMethodKey FK
		int ChannelKey FK
		int PriorityKey FK
		decimal CostPrice
		decimal SalePrice
		decimal DiscountAmount
		decimal FinanceAmount
		decimal CostOfRepairs
		decimal TotalSalesPerEmployee
		decimal PCMarketPrice
	}

	DIM_DATE {
		int DateKey PK
		date FullDate
	}

	DIM_PRODUCT {
		int ProductKey PK
		string PCMake
		string PCModel
		string StorageType
		string RAM
		string StorageCapacity
	}

	DIM_CUSTOMER {
		int CustomerKey PK
		string CustomerName
		string CustomerSurname
		string CustomerContactNumber
		string CustomerEmailAddress
		int CreditScore
	}

	DIM_SALESPERSON {
		int SalesPersonKey PK
		string SalesPersonName
		string SalesPersonDepartment
	}

	DIM_SHOP {
		int ShopKey PK
		string ShopName
		int ShopAge
		string ProvinceOrCity
		string CountryOrState
		string Continent
	}

	DIM_PAYMENT_METHOD {
		int PaymentMethodKey PK
		string PaymentMethod
	}

	DIM_CHANNEL {
		int ChannelKey PK
		string Channel
	}

	DIM_PRIORITY {
		int PriorityKey PK
		string PriorityLevel
	}

	DIM_DATE ||--o{ FACT_SALES : purchase_date
	DIM_DATE ||--o{ FACT_SALES : ship_date
	DIM_PRODUCT ||--o{ FACT_SALES : product
	DIM_CUSTOMER ||--o{ FACT_SALES : customer
	DIM_SALESPERSON ||--o{ FACT_SALES : sales_person
	DIM_SHOP ||--o{ FACT_SALES : shop
	DIM_PAYMENT_METHOD ||--o{ FACT_SALES : payment_method
	DIM_CHANNEL ||--o{ FACT_SALES : channel
	DIM_PRIORITY ||--o{ FACT_SALES : priority
```

## Teaching Run Order
1. Run `sql/01_create_databases.sql`
2. Run `sql/02_create_tables.sql`
3. Run `sql/03_load_stg_data.sql`
4. Run `sql/04_load_dwh_dims.sql`
5. Add and run a fact load script for `dwh_db.dbo.fact_sales`

## Important Note
- Keep your warehouse database name consistent across scripts.
- If you use `dwh_db` in table scripts, make sure database creation script also creates `dwh_db`.
