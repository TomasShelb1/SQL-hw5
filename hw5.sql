CREATE TABLE Customers (
    Id INT IDENTITY PRIMARY KEY,
    FirstName NVARCHAR(30) NOT NULL,
    LastName NVARCHAR(30) NOT NULL
);

CREATE TABLE Orders (
    Id INT IDENTITY PRIMARY KEY,
    CustomerId INT NOT NULL REFERENCES Customers(Id),
    OrderDate DATE NOT NULL,
    TotalAmount MONEY NOT NULL
);

CREATE TABLE Products (
    Id INT IDENTITY PRIMARY KEY,
    ProductName NVARCHAR(50) NOT NULL,
    Price MONEY NOT NULL
);

CREATE TABLE OrderItems (
    OrderId INT NOT NULL REFERENCES Orders(Id),
    ProductId INT NOT NULL REFERENCES Products(Id),
    Quantity INT NOT NULL,
    PRIMARY KEY (OrderId, ProductId)
);

INSERT INTO Customers VALUES ('John', 'Doe'), ('Anna', 'Smith'), ('Max', 'Brown'), ('Alex', 'Green');
INSERT INTO Products VALUES ('Laptop', 1000), ('Phone', 500), ('Mouse', 20), ('Keyboard', 50), ('Monitor', 300);

INSERT INTO Orders VALUES (1, '2026-01-15', 1020), (1, '2026-01-20', 500), (2, '2026-01-10', 70), (3, '2026-02-05', 1000);

INSERT INTO OrderItems VALUES 
(1, 1, 1), (1, 3, 1),
(2, 2, 1),
(3, 3, 1), (3, 4, 1),
(4, 1, 1);

--1
SELECT c.FirstName, c.LastName, COUNT(o.Id) AS TotalOrders
FROM Customers c
JOIN Orders o ON c.Id = o.CustomerId
GROUP BY c.Id, c.FirstName, c.LastName
HAVING COUNT(o.Id) > 1;

--2
SELECT TOP 5 p.ProductName, SUM(oi.Quantity * p.Price) AS TotalSalesVolume
FROM Products p
JOIN OrderItems oi ON p.Id = oi.ProductId
GROUP BY p.Id, p.ProductName
ORDER BY TotalSalesVolume DESC;

--3
SELECT c.FirstName, c.LastName, SUM(oi.Quantity) AS TotalProductsBought
FROM Customers c
JOIN Orders o ON c.Id = o.CustomerId
JOIN OrderItems oi ON o.Id = oi.OrderId
GROUP BY c.Id, c.FirstName, c.LastName;

--4
SELECT TOP 3 c.FirstName, c.LastName, AVG(p.Price) AS AverageProductPrice
FROM Customers c
JOIN Orders o ON c.Id = o.CustomerId
JOIN OrderItems oi ON o.Id = oi.OrderId
JOIN Products p ON oi.ProductId = p.Id
GROUP BY c.Id, c.FirstName, c.LastName
ORDER BY AverageProductPrice DESC;

--5
SELECT FirstName, LastName
FROM Customers
WHERE Id NOT IN (SELECT DISTINCT CustomerId FROM Orders);

--6
SELECT c.FirstName, c.LastName, COUNT(o.Id) AS JanuaryOrders
FROM Customers c
LEFT JOIN Orders o ON c.Id = o.CustomerId AND o.OrderDate BETWEEN '2026-01-01' AND '2026-01-31'
GROUP BY c.Id, c.FirstName, c.LastName;

--7
SELECT p.ProductName, oi.Quantity AS MaxQuantityInSingleOrder
FROM OrderItems oi
JOIN Products p ON oi.ProductId = p.Id
WHERE oi.Quantity = (SELECT MAX(Quantity) FROM OrderItems);

--8
SELECT DISTINCT c.FirstName, c.LastName
FROM Customers c
JOIN Orders o ON c.Id = o.CustomerId
JOIN OrderItems oi ON o.Id = oi.OrderId
WHERE oi.ProductId NOT IN (SELECT Id FROM Products);

--9
SELECT TOP 3 c.FirstName, c.LastName, COUNT(DISTINCT oi.ProductId) AS UniqueProductsCount
FROM Customers c
JOIN Orders o ON c.Id = o.CustomerId
JOIN OrderItems oi ON o.Id = oi.OrderId
GROUP BY c.Id, c.FirstName, c.LastName
ORDER BY UniqueProductsCount DESC;

--10
SELECT ProductName
FROM Products
WHERE Id NOT IN (SELECT DISTINCT ProductId FROM OrderItems);

--11
SELECT c.FirstName, c.LastName
FROM Customers c
JOIN Orders o ON c.Id = o.CustomerId
JOIN OrderItems oi ON o.Id = oi.OrderId
GROUP BY c.Id, c.FirstName, c.LastName
HAVING COUNT(DISTINCT oi.ProductId) = (SELECT COUNT(*) FROM Products);

CREATE TABLE NewProducts (Id INT, ProductName NVARCHAR(50), Price MONEY);
INSERT INTO NewProducts VALUES (1, 'Laptop', 950), (6, 'Tablet', 400);

MERGE Products AS Target
USING NewProducts AS Source
ON (Target.Id = Source.Id)
WHEN MATCHED THEN
    UPDATE SET Target.Price = Source.Price
WHEN NOT MATCHED THEN
    INSERT (ProductName, Price) VALUES (Source.ProductName, Source.Price);

-- Additional 1
CREATE TABLE Sponsors (
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL
);

CREATE TABLE Departments1 (
    Id INT IDENTITY PRIMARY KEY,
    Building INT NOT NULL,
    Name NVARCHAR(100) NOT NULL
);

CREATE TABLE Donations (
    Id INT IDENTITY PRIMARY KEY,
    Amount MONEY NOT NULL,
    Date DATE NOT NULL,
    DepartmentId INT NOT NULL REFERENCES Departments1(Id),
    SponsorId INT NOT NULL REFERENCES Sponsors(Id)
);

CREATE TABLE Wards (
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL,
    Places INT NOT NULL,
    DepartmentId INT NOT NULL REFERENCES Departments1(Id)
);

CREATE TABLE Examinations (
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL
);

CREATE TABLE Doctors (
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL,
    Surname NVARCHAR(50) NOT NULL,
    Salary MONEY NOT NULL,
    Premium MONEY NOT NULL DEFAULT 0
);

CREATE TABLE DoctorsExaminations (
    Id INT IDENTITY PRIMARY KEY,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    DoctorId INT NOT NULL REFERENCES Doctors(Id),
    ExaminationId INT NOT NULL REFERENCES Examinations(Id),
    WardId INT NOT NULL REFERENCES Wards(Id)
);

INSERT INTO Departments VALUES (1, 'Cardiology'), (1, 'Neurology'), (2, 'General Surgery'), (2, 'Gastroenterology'), (3, 'Microbiology'), (3, 'Oncology');
INSERT INTO Sponsors VALUES ('Sponsor A'), ('Sponsor B'), ('Sponsor C');
INSERT INTO Donations VALUES (1000, '2026-01-10', 2, 1), (5000, '2026-02-12', 1, 2);
INSERT INTO Wards VALUES ('Ward 101', 4, 5), ('Ward 102', 2, 5), ('Ward 201', 6, 1);
INSERT INTO Examinations VALUES ('Blood Test'), ('X-Ray');
INSERT INTO Doctors VALUES ('Thomas', 'Gerada', 2000, 500), ('Anthony', 'Davis', 3000, 1000), ('Joshua', 'Bell', 1500, 300), ('Ivan', 'Petrov', 2500, 400);
INSERT INTO DoctorsExaminations VALUES ('13:00:00', '14:00:00', 3, 1, 1);

--1
SELECT Name AS DepartmentName
FROM Departments1
WHERE Building = (SELECT Building FROM Departments WHERE Name = 'Cardiology')
  AND Name <> 'Cardiology'; -- виключаємо саме Cardiology з результату

--2
SELECT Name AS DepartmentName
FROM Departments1
WHERE Building IN (SELECT Building FROM Departments WHERE Name IN ('Gastroenterology', 'General Surgery'));

--3
SELECT TOP 1 d.Name AS DepartmentName, SUM(dn.Amount) AS TotalDonations
FROM Departments1 d
JOIN Donations dn ON d.Id = dn.DepartmentId
GROUP BY d.Id, d.Name
ORDER BY TotalDonations ASC;

--4
SELECT Surname AS DoctorSurname
FROM Doctors
WHERE Salary > (SELECT Salary FROM Doctors WHERE Name = 'Thomas' AND Surname = 'Gerada');

--5
SELECT Name AS WardName
FROM Wards
WHERE Places > (
    SELECT AVG(w.Places) 
    FROM Wards w 
    JOIN Departments1 d ON w.DepartmentId = d.Id 
    WHERE d.Name = 'Microbiology'
);

--6
SELECT Name + ' ' + Surname AS FullName
FROM Doctors
WHERE (Salary + Premium) > (
    SELECT (Salary + Premium) + 100 
    FROM Doctors 
    WHERE Name = 'Anthony' AND Surname = 'Davis'
);

--7
SELECT DISTINCT d.Name AS DepartmentName
FROM Departments1 d
JOIN Wards w ON d.Id = w.DepartmentId
JOIN DoctorsExaminations de ON w.Id = de.WardId
JOIN Doctors doc ON de.DoctorId = doc.Id
WHERE doc.Name = 'Joshua' AND doc.Surname = 'Bell';

--8
SELECT Name AS SponsorName
FROM Sponsors
WHERE Id NOT IN (
    SELECT DISTINCT dn.SponsorId 
    FROM Donations dn
    JOIN Departments1 d ON dn.DepartmentId = d.Id
    WHERE d.Name IN ('Neurology', 'Oncology')
);

--9
SELECT DISTINCT doc.Surname AS DoctorSurname
FROM Doctors doc
JOIN DoctorsExaminations de ON doc.Id = de.DoctorId
WHERE de.StartTime >= '12:00:00' AND de.EndTime <= '15:00:00';


CREATE TABLE FurnitureCustomers (
    Id INT IDENTITY PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Address NVARCHAR(200) NOT NULL,
    Email NVARCHAR(100) NOT NULL
);

CREATE TABLE FurnitureProducts (
    Id INT IDENTITY PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Price MONEY NOT NULL
);

CREATE TABLE FurnitureDelivery (
    Id INT IDENTITY PRIMARY KEY,
    DeliveryType NVARCHAR(50) NOT NULL,
    DeliveryCost MONEY NOT NULL
);

CREATE TABLE FurnitureOrders (
    Id INT IDENTITY PRIMARY KEY,
    CustomerId INT NOT NULL REFERENCES FurnitureCustomers(Id),
    ProductId INT NOT NULL REFERENCES FurnitureProducts(Id),
    DeliveryId INT NOT NULL REFERENCES FurnitureDelivery(Id),
    Quantity INT NOT NULL DEFAULT 1
);

INSERT INTO FurnitureCustomers VALUES 
('Ivan Ivanov', 'Kyiv, Khreshchatyk 1', 'ivan@email.com'),
('Mariia Petrenko', 'Lviv, Shevchenka 10', 'maria@email.com'),
('Oleh Sydorov', 'Odesa, Deribasivska 5', 'oleh@email.com');

INSERT INTO FurnitureProducts VALUES 
('Sofa', 5000), ('Chair', 1200), ('Table', 3500), ('Bed', 8000), ('Wardrobe', 5000);

INSERT INTO FurnitureDelivery VALUES 
('Pick-up', 0), ('Courier', 250), ('Post Office', 150);

INSERT INTO FurnitureOrders VALUES 
(1, 1, 1, 1),
(1, 2, 2, 2),
(2, 4, 3, 3),
(3, 2, 1, 1);

--1,2
SELECT MIN(Price) AS MinimumPrice FROM FurnitureProducts;
SELECT MAX(Price) AS MaximumPrice FROM FurnitureProducts;

--3
SELECT Price, COUNT(*) AS ProductsCount
FROM FurnitureProducts
GROUP BY Price
HAVING COUNT(*) > 1;

--4
SELECT TOP 2 c.FullName, SUM((p.Price * o.Quantity) + d.DeliveryCost) AS TotalSpent
FROM FurnitureCustomers c
JOIN FurnitureOrders o ON c.Id = o.CustomerId
JOIN FurnitureProducts p ON o.ProductId = p.Id
JOIN FurnitureDelivery d ON o.DeliveryId = d.Id
GROUP BY c.Id, c.FullName
ORDER BY TotalSpent DESC;

--5
SELECT TOP 2 c.FullName, SUM((p.Price * o.Quantity) + d.DeliveryCost) AS TotalSpent
FROM FurnitureCustomers c
JOIN FurnitureOrders o ON c.Id = o.CustomerId
JOIN FurnitureProducts p ON o.ProductId = p.Id
JOIN FurnitureDelivery d ON o.DeliveryId = d.Id
GROUP BY c.Id, c.FullName
ORDER BY TotalSpent ASC;

--6
SELECT DISTINCT c.FullName, d.DeliveryType AS ChosenDelivery
FROM FurnitureCustomers c
JOIN FurnitureOrders o ON c.Id = o.CustomerId
JOIN FurnitureDelivery d ON o.DeliveryId = d.Id
WHERE d.DeliveryType = 'САМОВИВЕЗЕННЯ';

--7
SELECT SUM((p.Price * o.Quantity) + d.DeliveryCost) AS GrandTotalAllCustomers
FROM FurnitureOrders o
JOIN FurnitureProducts p ON o.ProductId = p.Id
JOIN FurnitureDelivery d ON o.DeliveryId = d.Id;

--8
SELECT c.FullName, SUM((p.Price * o.Quantity) + d.DeliveryCost) AS TotalForCustomer
FROM FurnitureCustomers c
JOIN FurnitureOrders o ON c.Id = o.CustomerId
JOIN FurnitureProducts p ON o.ProductId = p.Id
JOIN FurnitureDelivery d ON o.DeliveryId = d.Id
WHERE c.Id = 1
GROUP BY c.Id, c.FullName;

--9
SELECT c.FullName, c.Address, c.Email, p.ProductName AS PurchasedItem
FROM FurnitureCustomers c
JOIN FurnitureOrders o ON c.Id = o.CustomerId
JOIN FurnitureProducts p ON o.ProductId = p.Id;

--10
SELECT COUNT(*) AS TotalProductsInShop, SUM(Price) AS TotalInventoryValue
FROM FurnitureProducts;