-- Problem 1

select p.productname, sum(od.quantity * p.price) as totalsales
from orderdetails od
join products p on od.productid = p.productid
group by p.productName
order by totalquantityordered desc; 

-- problem 6

select p.productname, 
  sum(od.quantity) as totalquantityordered
from products p
join orderdetails od on p.productid = od.productid
group by p.productid
order by totalquantityordered desc;

-- Problem 1 & 6 

select p.productname, sum(od.quantity * p.price) as totalsales,
sum(od.quantity) as totalquantityordered
from orderdetails od
join products p on od.productid = p.productid
group by p.productName
order by totalquantityordered desc; 

-- Problem 1 & 6 with Rank function limit till # 05
select *
from
(select p.productname, sum(od.quantity * p.price) as totalsales,
sum(od.quantity) as totalquantityordered, 
dense_rank () over (order by sum(od.quantity * p.price) desc) as Salesrank
-- rank () over ( order by sum(od.quantity) desc) as quantityrank
from products p    -- orderdetails od
join orderdetails od on p.productid = od.productid
group by p.productName ) As Rankproducts
where salesrank <= 5;


-- Prolem # 02
SELECT c.CustomerName, SUM(od.Quantity * p.Price) AS TotalSpent
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.CustomerName
ORDER BY TotalSpent DESC;

-- Problem # 03
SELECT DATE_FORMAT(o.OrderDate, '%Y-%m') AS Month,
  SUM(od.Quantity * p.Price) AS MonthlySales
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY Month
ORDER BY Month;

-- Problem # 04
SELECT e.FirstName, e.LastName,
  SUM(od.Quantity * p.Price) AS TotalSales
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY e.EmployeeID
ORDER BY TotalSales DESC;


-- Problem # 05
SELECT cat.CategoryName, SUM(od.Quantity * p.Price) AS CategorySales
FROM Categories cat
JOIN Products p ON cat.CategoryID = p.CategoryID
JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY cat.CategoryName
ORDER BY CategorySales DESC;

-- Problem # 07
SELECT c.Country, SUM(od.Quantity * p.Price) AS Revenue
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.Country
ORDER BY Revenue DESC;




-- Problem # 08
select c.customername, max(o.orderdate ) as lastorder
from customers c
left join orders o on o.CustomerID = c.CustomerID
group by c.CustomerID
having lastorder is null
or lastorder < date_sub(curdate(), interval 29 year);


-- Problem # 09
SELECT p.ProductID, p.ProductName,
  SUM(od.Quantity) AS TotalUnitsSold
FROM OrderDetails od
JOIN Products p
  ON od.ProductID = p.ProductID
GROUP BY
  p.ProductID,
  p.ProductName
ORDER BY
  TotalUnitsSold desc;


-- Problem # 10
select round(sum(od.quantity * p.price)/count(distinct o.orderid), 2 ) as avaeragerevenue 
from orders o
join orderdetails od on o.orderid = od.orderid
join products p on od.ProductID = p.productid;


SELECT AVG(customer_order_count) AS avg_purchase_frequency
FROM (
    SELECT 
        c.CustomerID,
        COUNT(DISTINCT o.OrderID) AS customer_order_count
    FROM Customers c
    JOIN Orders o 
        ON c.CustomerID = o.CustomerID
    GROUP BY c.CustomerID
) AS customer_freq;



-- RFM Analysis
WITH rfm_base AS (
    SELECT c.CustomerID, c.CustomerName, MAX(o.OrderDate) AS LastOrderDate,
	COUNT(DISTINCT o.OrderID) AS Frequency, SUM(od.Quantity * p.Price) AS Monetary
    FROM Customers c
    JOIN Orders o ON c.CustomerID = o.CustomerID
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    JOIN Products p ON od.ProductID = p.ProductID
    GROUP BY c.CustomerID, c.CustomerName
)
SELECT CustomerID, CustomerName, DATEDIFF(CURDATE(), LastOrderDate) AS RecencyDays, Frequency, Monetary,
    NTILE(5) OVER (ORDER BY DATEDIFF(CURDATE(), LastOrderDate) ASC) AS R_Score,
    NTILE(5) OVER (ORDER BY Frequency DESC) AS F_Score,
    NTILE(5) OVER (ORDER BY Monetary DESC) AS M_Score
FROM rfm_base
-- order by monetary desc;
ORDER BY R_Score DESC, F_Score DESC, M_Score DESC;

