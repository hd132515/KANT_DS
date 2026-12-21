
CREATE TABLE if not exists sqlhw."제약회사_제품판매_데이터" (
    "SaleID" VARCHAR(20) PRIMARY KEY,
    "SaleDate" DATE,
    "ProductGroupID" VARCHAR(20),
    "ProductGroupName" VARCHAR(50),
    "ProductID" VARCHAR(20),
    "ProductName" VARCHAR(100),
    "DosageForm" VARCHAR(30),
    "Indication" VARCHAR(100),
    "StandardUnitPrice" INTEGER,
    "SalesDeptID" VARCHAR(20),
    "SalesDeptName" VARCHAR(50),
    "SalesRegion" VARCHAR(30),
    "ManagerName" VARCHAR(50),
    "CustomerID" VARCHAR(20),
    "CustomerName" VARCHAR(100),
    "CustomerType" VARCHAR(30),
    "CustomerRegion" VARCHAR(30),
    "CreditGrade" VARCHAR(10),
    "SalesType" VARCHAR(30),
    "SalesChannel" VARCHAR(30),
    "Quantity" INTEGER,
    "UnitPrice" INTEGER,
    "DiscountRate" NUMERIC(5, 2),
    "SaleAmount" BIGINT,
    "PaymentMethod" VARCHAR(30),
    "PaymentStatus" VARCHAR(30)
);

COPY sqlhw."제약회사_제품판매_데이터"
FROM '/Volumes/storage/data_proj/KANT/sql/data.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

select * from 제약회사_제품판매_데이터


