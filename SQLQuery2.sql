use AD_MyBase
--ALTER TABLE Customers
--ADD Email NVARCHAR(100);

--ALTER TABLE Customers
--ADD CONSTRAINT UQ_Email UNIQUE (Email);

--EXEC sp_help 'Customers';

--ALTER TABLE Customers
--DROP COLUMN Email;

SELECT * FROM Products;

SELECT ProductName, Price FROM Products;

SELECT COUNT(*) AS TotalSales FROM Sales;

UPDATE Products
SET Price = 1600.00
WHERE ProductID = 1;

SELECT * FROM Products 
WHERE ProductID = 1;

--CREATE DATABASE AD_MyBase
--ON PRIMARY (
--    NAME = AD_MyBase_Data,
--    FILENAME = 'D:\3semestr\BD\AD_MyBase_Data.mdf',
--    SIZE = 10MB,
--    MAXSIZE = 100MB,
--    FILEGROWTH = 5MB
--)
--LOG ON (
--    NAME = AD_MyBase_Log,
--    FILENAME = 'D:\3semestr\BD\AD_MyBase_Log.ldf',
--    SIZE = 5MB,
--    MAXSIZE = 50MB,
--    FILEGROWTH = 1MB
--);

--ALTER DATABASE AB_MyBase
--ADD FILEGROUP FG_Products;
--GO

--ALTER DATABASE AD_MyBase
--ADD FILE (
--    NAME = AD_MyBase_Products_Data,
--    FILENAME = 'CD:\3semestr\BD\AD_MyBase_Products_Data.ndf',
--    SIZE = 10MB,
--    MAXSIZE = 100MB,
--    FILEGROWTH = 5MB
--) TO FILEGROUP FG_Products;
--GO

--CREATE TABLE Products (
--    ProductID INT PRIMARY KEY IDENTITY(1,1),
--    ProductName NVARCHAR(100) NOT NULL,
--    Price DECIMAL(10, 2) CHECK (Price > 0) NOT NULL,
--    Description NVARCHAR(255),
--    StockQuantity INT CHECK (StockQuantity >= 0) NOT NULL
--) ON FG_Products;

 