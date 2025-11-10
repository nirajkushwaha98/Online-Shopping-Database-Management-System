
CREATE DATABASE IF NOT EXISTS OnlineShoppingDB;
USE OnlineShoppingDB;

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100),
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(15),
    Address TEXT,
    City VARCHAR(50),
    State VARCHAR(50)
);

-- 🛍️ Products Table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    Stock INT,
    Description TEXT
);

-- 🛒 Cart Table
CREATE TABLE Cart (
    CartID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 📦 Orders Table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    TotalAmount DECIMAL(10,2),
    Status VARCHAR(50) DEFAULT 'Pending',
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- 🧾 OrderDetails Table
CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    Price DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 💳 Payments Table
CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    PaymentMode VARCHAR(50),
    PaymentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Amount DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);



INSERT INTO Customers (Name, Email, Phone, Address, City, State)
VALUES 
('Niraj Kushwaha', 'niraj@gmail.com', '9876543210', 'DLF Phase 2', 'Delhi', 'Delhi'),
('Amit Verma', 'amit@gmail.com', '9876501234', 'MG Road', 'Lucknow', 'UP'),
('Priya Sharma', 'priya@gmail.com', '9898123456', 'Anna Nagar', 'Chennai', 'TN');

INSERT INTO Products (ProductName, Category, Price, Stock, Description)
VALUES
('Laptop', 'Electronics', 65000, 10, 'HP i5 11th Gen'),
('Headphones', 'Accessories', 2500, 30, 'Bluetooth wireless'),
('Shoes', 'Fashion', 1500, 50, 'Nike Sports Shoes'),
('Mobile', 'Electronics', 30000, 20, 'Samsung Galaxy A52'),
('Watch', 'Accessories', 3500, 40, 'Smart Watch - Bluetooth');



-- 🔹 TRIGGER: Update product stock after order
DELIMITER //
CREATE TRIGGER trg_UpdateStock
AFTER INSERT ON OrderDetails
FOR EACH ROW
BEGIN
    UPDATE Products 
    SET Stock = Stock - NEW.Quantity
    WHERE ProductID = NEW.ProductID;
END //
DELIMITER ;

-- 🔹 VIEW: Customer Order Summary
CREATE OR REPLACE VIEW CustomerOrderSummary AS
SELECT c.Name, o.OrderID, o.OrderDate, o.TotalAmount, o.Status
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID;

-- 🔹 STORED PROCEDURE: Place Order
DELIMITER //
CREATE PROCEDURE PlaceOrder(IN cust_id INT)
BEGIN
    DECLARE total DECIMAL(10,2);

    -- Calculate total price from cart
    SELECT SUM(p.Price * c.Quantity)
    INTO total
    FROM Cart c
    JOIN Products p ON c.ProductID = p.ProductID
    WHERE c.CustomerID = cust_id;

    -- Insert order
    INSERT INTO Orders (CustomerID, TotalAmount)
    VALUES (cust_id, total);

    -- Insert order details
    INSERT INTO OrderDetails (OrderID, ProductID, Quantity, Price)
    SELECT LAST_INSERT_ID(), c.ProductID, c.Quantity, p.Price
    FROM Cart c
    JOIN Products p ON c.ProductID = p.ProductID
    WHERE c.CustomerID = cust_id;

    -- Clear cart
    DELETE FROM Cart WHERE CustomerID = cust_id;
END //
DELIMITER ;

-- 🔹 INDEX: For faster search by product name
CREATE INDEX idx_product_name ON Products(ProductName);



-- Add some items to cart for testing
INSERT INTO Cart (CustomerID, ProductID, Quantity) VALUES
(1, 1, 1),  -- Niraj buys Laptop
(1, 2, 2),  -- Niraj buys Headphones
(2, 3, 1);  -- Amit buys Shoes

CALL PlaceOrder(1);

-- Check stock update
SELECT ProductName, Stock FROM Products;

-- ==========================================================
-- 5️⃣ USEFUL QUERIES / REPORTS
-- ==========================================================

-- 🔹 View all customers
SELECT * FROM Customers;

-- 🔹 View all products in stock
SELECT ProductName, Category, Price, Stock FROM Products WHERE Stock > 0;

-- 🔹 View all orders
SELECT * FROM Orders;

-- 🔹 View order details with customer name
SELECT c.Name, p.ProductName, od.Quantity, od.Price, (od.Price * od.Quantity) AS Total
FROM OrderDetails od
JOIN Orders o ON od.OrderID = o.OrderID
JOIN Customers c ON o.CustomerID = c.CustomerID
JOIN Products p ON od.ProductID = p.ProductID;

-- 🔹 View total spending by each customer
SELECT c.Name, SUM(o.TotalAmount) AS Total_Spent
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID
ORDER BY Total_Spent DESC;

-- 🔹 View pending orders
SELECT * FROM Orders WHERE Status = 'Pending';

-- 🔹 View created view
SELECT * FROM CustomerOrderSummary;


