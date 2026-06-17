# PC Data Summary

## Quick Overview
- File name: `pc_data.csv`
- Total lines in file: **10,001**
- Header rows: **1**
- Data records: **10,000**
- Total columns: **29**

## Column Names
1. Continent
2. Country or State
3. Province or City
4. Shop Name
5. Shop Age
6. PC Make
7. PC Model
8. Storage Type
9. Customer Name
10. Customer Surname
11. Customer Contact Number
12. Customer Email Address
13. Sales Person Name
14. Sales Person Department
15. Cost Price
16. Sale Price
17. Payment Method
18. Discount Amount
19. Purchase Date
20. Ship Date
21. Finance Amount
22. RAM
23. Credit Score
24. Channel
25. Priority
26. Cost of Repairs
27. Total Sales per Employee
28. PC Market Price
29. Storage Capacity

## Notes
- Record count is based on: total lines minus 1 header line.
- This is a quick structural summary for the dataset.

## Proposed Star Schema

### Fact Table
- Fact table name: FactSales
- Grain: one row per transaction in the source file.

Measures in FactSales:
- Cost Price
- Sale Price
- Discount Amount
- Finance Amount
- Cost of Repairs
- Total Sales per Employee
- PC Market Price

Foreign keys in FactSales:
- DateKey (Purchase Date)
- ShipDateKey (Ship Date)
- ProductKey
- CustomerKey
- SalesPersonKey
- ShopKey
- PaymentMethodKey
- ChannelKey
- PriorityKey

### Dimension Tables
- DimDate: calendar attributes for analysis (date, month, quarter, year)
- DimProduct: PC Make, PC Model, Storage Type, RAM, Storage Capacity
- DimCustomer: Customer Name, Customer Surname, Contact Number, Email, Credit Score
- DimSalesPerson: Sales Person Name, Sales Person Department
- DimShop: Shop Name, Shop Age, Province or City, Country or State, Continent
- DimPaymentMethod: Payment Method
- DimChannel: Channel
- DimPriority: Priority

### Mermaid Diagram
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
		int Day
		int Month
		string MonthName
		int Quarter
		int Year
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
		string Priority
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

### Implementation Notes
- Use surrogate integer keys for each dimension.
- Keep source text columns in dimensions; store only keys and measures in FactSales.
- For missing Ship Date values (N/A), map to an Unknown date row in DimDate.
