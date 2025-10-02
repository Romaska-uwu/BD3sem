use master
CREATE DATABASE AD_MyBase;
GO
USE AD_MyBase;
GO
use AD_MyBase
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(100) NOT NULL,
    Price DECIMAL(10, 2) CHECK (Price > 0) NOT NULL,
    Description NVARCHAR(255),
    StockQuantity INT CHECK (StockQuantity >= 0) NOT NULL
);
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    BuyerName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(15) NOT NULL,
    Address NVARCHAR(255) NOT NULL
);
CREATE TABLE Sales (
    SaleID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT NOT NULL,
    CustomerID INT NOT NULL,
    SaleDate DATE NOT NULL,
    OrderedQuantity INT CHECK (OrderedQuantity > 0) NOT NULL,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID) ON DELETE CASCADE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE CASCADE
);
INSERT INTO Products (ProductName, Price, Description, StockQuantity)
VALUES 
('Ваза', 1500.00, 'Стеклянная ваза ручной работы', 10),
('Лампа', 3000.00, 'Декоративная стеклянная лампа', 5),
('Статуэтка', 2000.00, 'Стеклянная статуэтка', 7),
('Бокал', 800.00, 'Стеклянный бокал для вина', 20),
('Кубок', 1200.00, 'Стеклянный кубок на стол', 15);
INSERT INTO Customers (BuyerName, Phone, Address)
VALUES 
('Иванов Иван', '89001234567', 'Москва, ул. Пушкина, д. 1'),
('Петров Петр', '89007654321', 'Москва, ул. Лермонтова, д. 2'),
('Сидоров Сидор', '89009876543', 'Москва, ул. Чехова, д. 3'),
('Кузнецова Анна', '89005432167', 'Москва, ул. Толстого, д. 4'),
('Смирнов Алексей', '89006543210', 'Москва, ул. Гоголя, д. 5');
INSERT INTO Sales (ProductID, CustomerID, SaleDate, OrderedQuantity)
VALUES 
(1, 1, '2024-11-01', 2),
(2, 2, '2024-11-02', 1),
(3, 3, '2024-11-03', 3),
(4, 4, '2024-11-04', 5),
(5, 5, '2024-11-05', 1);
