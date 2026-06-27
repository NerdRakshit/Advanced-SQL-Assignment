-- ============================================================
-- Advanced SQL Assignment - Q6 to Q10
-- ============================================================

-- ============================================================
-- Dataset Setup (given in assignment)
-- ============================================================

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

INSERT INTO Products VALUES
(1, 'Keyboard', 'Electronics', 1200),
(2, 'Mouse', 'Electronics', 800),
(3, 'Chair', 'Furniture', 2500),
(4, 'Desk', 'Furniture', 5500);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO Sales VALUES
(1, 1, 4, '2024-01-05'),
(2, 2, 10, '2024-01-06'),
(3, 3, 2, '2024-01-10'),
(4, 4, 1, '2024-01-11');


-- ============================================================
-- Q6. Write a CTE to calculate the total revenue for each product
 --(Revenues = Price * Quantity), and return only products where  revenue > 3000.
-- ============================================================

WITH ProductRevenue AS (
    SELECT
        p.ProductID,
        p.ProductName,
        SUM(p.Price * s.Quantity) AS Revenue
    FROM Products p
    JOIN Sales s ON p.ProductID = s.ProductID
    GROUP BY p.ProductID, p.ProductName
)
SELECT *
FROM ProductRevenue
WHERE Revenue > 3000;


-- ============================================================
-- Q7. Create a View name vw_CategorySummary
-- which Shows: Category, TotalProducts, AveragePrice
-- ============================================================

CREATE VIEW vw_CategorySummary AS
SELECT
    Category,
    COUNT(*) AS TotalProducts,
    AVG(Price) AS AveragePrice
FROM Products
GROUP BY Category;

-- Usage:
-- SELECT * FROM vw_CategorySummary;


-- ============================================================
-- Q8. Create an Updatable view containing  ProductID, ProductName, Price
-- Then update price of ProductID = 1 using the view
-- ============================================================

CREATE VIEW vw_ProductBasic AS
SELECT ProductID, ProductName, Price
FROM Products;

UPDATE vw_ProductBasic
SET Price = 1300
WHERE ProductID = 1;

-- Verify change reflected in base table:
-- SELECT * FROM Products WHERE ProductID = 1;


-- ============================================================
-- Q9. Create a Stored procedure that accepts category name,
-- returns all products in that category
-- ============================================================

DELIMITER //

CREATE PROCEDURE GetProductsByCategory(IN catName VARCHAR(50))
BEGIN
    SELECT ProductID, ProductName, Category, Price
    FROM Products
    WHERE Category = catName;
END //

DELIMITER ;

-- Usage:
-- CALL GetProductsByCategory('Electronics');


-- ============================================================
-- Q10. Create an AFTER DELETE trigger on Products table that
-- Archives deleted productrows into a new table ProductArchive.
-- The archive should store (ProductID, ProductName, Category, Price, DeletedAt timestamp)
-- ============================================================

CREATE TABLE ProductArchive (
    ProductID INT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    DeletedAt DATETIME
);

DELIMITER //

CREATE TRIGGER trg_AfterDeleteProduct
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO ProductArchive (ProductID, ProductName, Category, Price, DeletedAt)
    VALUES (OLD.ProductID, OLD.ProductName, OLD.Category, OLD.Price, NOW());
END //

DELIMITER ;

-- Usage / test:
-- DELETE FROM Products WHERE ProductID = 2;
-- SELECT * FROM ProductArchive;
