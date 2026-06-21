-- Create Customers Table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    Country VARCHAR(100),
    SignupDate DATE
);

-- Create Products Table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

-- Create Sales Table (Bridge Table)
CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    CustomerID INT,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Insert data into Customers Table
INSERT INTO Customers (CustomerID, CustomerName, Country, SignupDate)
VALUES
(1, 'Rebecca Smith', 'Hong Kong', '2023-01-07'),
(2, 'Terri Bernard', 'Netherlands', '2022-12-30'),
(3, 'Christopher Griffin', 'Belarus', '2024-01-17'),
(4, 'Michael Hawkins', 'Guadeloupe', '2021-01-24'),
(5, 'Nancy Wilson', 'Brazil', '2025-01-12'),
(6, 'Mrs. Christine Thompson', 'Saint Lucia', '2021-07-01'),
(7, 'Scott Nichols', 'Dominican Republic', '2021-06-23'),
(8, 'Jamie Nelson', 'Rwanda', '2023-09-29'),
(9, 'Ronald Williams', 'Samoa', '2021-12-19'),
(10, 'Marie Perry', 'Norfolk Island', '2023-03-12');

-- Insert data into Products Table
INSERT INTO Products (ProductID, ProductName, Category, Price)
VALUES
(1, 'three', 'Tech', 353.98),
(2, 'agent', 'Accessories', 492.80),
(3, 'law', 'Furniture', 175.19),
(4, 'possible', 'Accessories', 206.69),
(5, 'certain', 'Accessories', 371.49);

-- Insert data into Sales Table
INSERT INTO Sales (SaleID, CustomerID, ProductID, Quantity, SaleDate)
VALUES
(1, 2, 3, 3, '2026-04-07'),
(2, 10, 5, 1, '2026-02-02'),
(3, 1, 2, 1, '2026-01-15'),
(4, 1, 2, 1, '2026-01-15'),
(5, 1, 4, 3, '2026-04-02'),
(6, 3, 2, 2, '2026-04-01'),
(7, 10, 4, 2, '2026-01-23'),
(8, 2, 1, 2, '2026-03-09'),
(9, 10, 1, 2, '2026-02-16'),
(10, 9, 5, 3, '2026-02-04'),
(11, 3, 5, 3, '2026-04-03'),
(12, 2, 2, 1, '2026-04-04'),
(13, 3, 5, 3, '2026-03-01'),
(14, 6, 4, 2, '2026-04-02'),
(15, 4, 1, 1, '2026-02-22');

Update Products Set ProductName = 'Laptop' where ProductID = 1
Update Products Set ProductName = 'Headset' where ProductID = 2
Update Products Set ProductName = 'L-Shaped Table' where ProductID = 3
Update Products Set ProductName = 'Keyboard' where ProductID = 4
Update Products Set ProductName = 'Mouse' where ProductID = 5
Select * from Products

--Full Transaction Report

With Full_Transaction_Report As (
Select CustomerName, ProductName, Category, Price, Quantity 
from Sales S join Customers C on S.CustomerID=C.CustomerID
join Products P on P.ProductID= S.ProductID )
Select * from Full_Transaction_Report

--Adding Total Value Column

With Full_Transaction_Report As (
Select CustomerName, ProductName, Category, Price,
Quantity,Price*Quantity as Total_Value 
from Sales S join Customers C on S.CustomerID=C.CustomerID
join Products P on P.ProductID= S.ProductID )
Select * from Full_Transaction_Report

--Category Performance

With Category_Report As (
Select Category, SUM(Quantity) as Total_Quantity_Sold,
SUM(Price*Quantity) as Total_Revenue 
from Sales S join Products P on P.ProductID= S.ProductID 
Group by Category )
Select * from Category_Report

--Customer Targeting

With Tech_Report As (
Select CustomerName, ProductName, Category, Price, Quantity 
from Sales S join Customers C on S.CustomerID=C.CustomerID
join Products P on P.ProductID= S.ProductID )
Select * from Tech_Report Where Category = 'Tech'

--High-Value Products

With HighPrice_Products_Report As (
Select ProductName, Category, Price
from Products
Where Price > ( Select AVG(Price) as AVG_Price from Products ))
Select * from HighPrice_Products_Report

--Data Cleaning

With CleanedData_Report As (
Select Upper(Trim(ProductName)) as Cleaned_ProductName, Category
from  Products )
Select * from CleanedData_Report

--Time Analysis

With Time_Analysis_Report As (
Select ProductName, Category, Quantity, SaleDate,
DATEDIFF(day,SaleDate,GETDATE()) as Time_Since_LastOrder
from Sales S join Products P on P.ProductID= S.ProductID)
Select * from Time_Analysis_Report

--Customer Ranking

With HighlyValued_Customers_Report As (
Select CustomerName,SUM(Price*Quantity) as Total_Spending,
DENSE_RANK() over ( order by SUM(Price*Quantity) DESC ) as Spending_Ranking
from Sales S join Customers C on S.CustomerID=C.CustomerID 
join Products P on P.ProductID= S.ProductID
group by CustomerName)
Select * from HighlyValued_Customers_Report

--Handling Missing Data

--Adding an Empty entry for Products table to test COALESCE
INSERT INTO Products Values ( 6, 'Microphone','' , 88.75 )
Select * from Products
Update Products Set Category = NULL where ProductID = 6

--Project Code

With Auditing_Category As (
Select ProductName, COALESCE(Category,'General') as Category_List, Price
from Products)
Select * from Auditing_Category

--Optimization Plan

--The following data indicates that the business is considered a new startup,
--by the time the business grows and entries within the database increases to millions of rows,
--the use of Index is an optimal solution concerning the time retrieval of data within the database,
--as it's used to optimize the data retrieval speed and query efficiency.

--Creation of Index

Create Index INDX_CustomerID ON Customers(CustomerID)
Create Index INDX_ProductID ON Products(ProductID)
Create Index INDX_SaleID ON Sales(SaleID)
