<div align="center">
# SQL-AdventureWorks-Practice
</div>

## 📑 Table of Contents

1. [About the Project](#-about-the-project)
2. [Database Used](#-database-used)
3. [Tables Used](#-tables-used)
4. [Questions and Solutions](#-questions-and-solutions)
5. [SQL Concepts Covered](#-sql-concepts-covered)
6. [How to Run](#-how-to-run)
7. [Repository Structure](#-repository-structure)
8. [Author](#-author)

---

## 📌 About the Project

This repository contains my **Task 05** SQL practice on Microsoft's **AdventureWorks2022** sample database. The task covers altering tables, updating data with conditional logic, summarizing sales, joining tables, custom sorting and ranking with window functions.

Every query is written in **T-SQL** and tested in SQL Server Management Studio (SSMS).

---

## 🏢 Database Used

| Detail | Value |
|---|---|
| Database | `AdventureWorks2022` |
| Platform | Microsoft SQL Server |
| IDE | SQL Server Management Studio (SSMS) |
| Schemas used | `HumanResources`, `Person`, `Sales` |

---

## 📂 Tables Used

| Schema | Table | Purpose |
|---|---|---|
| `HumanResources` | `Employee` | Employee details, hire date, salaried flag |
| `HumanResources` | `EmployeePayHistory` | Pay rate and rate change dates |
| `Person` | `Person` | Names of people |
| `Person` | `BusinessEntityAddress` | Links people to addresses |
| `Person` | `Address` | Postal codes |
| `Sales` | `SalesOrderHeader` | Order dates and total due |
| `Sales` | `SalesOrderDetail` | Order lines, quantity, product |
| `Sales` | `SalesPerson` | Sales YTD and territory |

---

## 💡 Questions and Solutions

### Q1. Add a new column `experience_level` (CHAR) to `HumanResources.Employee`

```sql
ALTER TABLE HumanResources.Employee
ADD experience_level CHAR(1);
```

---

### Q2. Fill `experience_level` based on years of experience

Rules: above 10 years → `A`, above 5 up to 10 years → `B`, otherwise → `C`. Experience is calculated from `HireDate`.

```sql
UPDATE HumanResources.Employee
SET experience_level =
    CASE
        WHEN DATEDIFF(YEAR, HireDate, GETDATE()) > 10 THEN 'A'
        WHEN DATEDIFF(YEAR, HireDate, GETDATE()) > 5  THEN 'B'
        ELSE 'C'
    END;
```

> 📝 **Note:** `DATEDIFF(YEAR, ...)` counts calendar year boundaries, so it can be off by up to one year for an employee hired late in a year. It is fine for this exercise.

---

### Q3. Total sales for each year

Return the year of the order date and the total due amount, sorted by year ascending.

```sql
SELECT
    YEAR(OrderDate) AS Order_Year,
    SUM(TotalDue)   AS TotalSales
FROM Sales.SalesOrderHeader
GROUP BY YEAR(OrderDate)
ORDER BY Order_Year ASC;
```

---

### Q4. Rate change date, full name and weekly salary

Show `RateChangeDate` as a date, the full name (first, middle, last) and the weekly salary for 40 hours, sorted by full name.

```sql
SELECT
    CAST(e.RateChangeDate AS DATE) AS RateChangeDate,
    p.FirstName + ' ' + ISNULL(p.MiddleName + ' ', '') + p.LastName AS FullName,
    e.Rate * 40 AS WeeklySalary
FROM HumanResources.EmployeePayHistory e
JOIN Person.Person p
    ON e.BusinessEntityID = p.BusinessEntityID
ORDER BY FullName ASC;
```

> 💡 `ISNULL(p.MiddleName + ' ', '')` handles employees with no middle name, so the full name has no extra spaces or `NULL` results.

---

### Q5. Sum, average and count of order quantity per order

For orders `43659` and `43664` with product IDs starting with `71`, return `SalesOrderID`, `ProductID`, `OrderQty`, and the sum, average and count of quantity.

```sql
SELECT
    SalesOrderID,
    ProductID,
    OrderQty,
    SUM(OrderQty)   OVER (PARTITION BY SalesOrderID) AS SumQty,
    AVG(OrderQty)   OVER (PARTITION BY SalesOrderID) AS AvgQty,
    COUNT(OrderQty) OVER (PARTITION BY SalesOrderID) AS NoQty
FROM Sales.SalesOrderDetail
WHERE SalesOrderID IN (43659, 43664)
  AND ProductID LIKE '71%';
```

> 💡 Window functions keep every row and add the totals alongside, unlike `GROUP BY`, which collapses rows.

---

### Q6. Custom sorting with `CASE` in `ORDER BY`

Sort `BusinessEntityID` **descending** when `SalariedFlag` is true, and **ascending** when it is false.

```sql
SELECT BusinessEntityID, SalariedFlag
FROM HumanResources.Employee
ORDER BY
    CASE WHEN SalariedFlag = 1 THEN BusinessEntityID END DESC,
    CASE WHEN SalariedFlag = 0 THEN BusinessEntityID END ASC;
```

---

### Q7. Ranking functions on sales people by postal code

Compare `ROW_NUMBER`, `RANK`, `DENSE_RANK` and `NTILE` for sales people who have a territory and a non-zero `SalesYTD`.

```sql
SELECT
    p.FirstName,
    p.LastName,
    ROW_NUMBER() OVER (ORDER BY a.PostalCode) AS "Row Number",
    RANK()       OVER (ORDER BY a.PostalCode) AS "Rank",
    DENSE_RANK() OVER (ORDER BY a.PostalCode) AS "Dense Rank",
    NTILE(4)     OVER (ORDER BY a.PostalCode) AS "Quartile",
    s.SalesYTD,
    a.PostalCode
FROM Sales.SalesPerson s
JOIN Person.Person p
    ON s.BusinessEntityID = p.BusinessEntityID
JOIN Person.BusinessEntityAddress ea
    ON p.BusinessEntityID = ea.BusinessEntityID
JOIN Person.Address a
    ON ea.AddressID = a.AddressID
WHERE s.TerritoryID IS NOT NULL
  AND s.SalesYTD <> 0
ORDER BY a.PostalCode;
```

**How the ranking functions differ**

| Function | Behavior with ties |
|---|---|
| `ROW_NUMBER()` | Gives every row a unique number, even for ties |
| `RANK()` | Ties share a rank, and the next rank is skipped (1, 1, 3) |
| `DENSE_RANK()` | Ties share a rank, and no rank is skipped (1, 1, 2) |
| `NTILE(4)` | Splits the rows into 4 roughly equal groups |

---

## 🧠 SQL Concepts Covered

| Concept | Used in |
|---|---|
| `ALTER TABLE ... ADD` | Q1 |
| `UPDATE` with `CASE` | Q2 |
| Date functions (`YEAR`, `DATEDIFF`, `GETDATE`) | Q2, Q3 |
| Aggregation with `GROUP BY` | Q3 |
| `JOIN` on multiple tables | Q4, Q7 |
| String concatenation and `ISNULL` | Q4 |
| `CAST` for data type conversion | Q4 |
| Window functions with `PARTITION BY` | Q5 |
| `LIKE` pattern matching | Q5 |
| `CASE` inside `ORDER BY` | Q6 |
| Ranking functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`) | Q7 |

---

## ▶ How to Run

1. Install **SQL Server** and **SSMS**.
2. Restore the **AdventureWorks2022** sample database from Microsoft's documentation (the `.bak` file).
3. Open `Task05.sql` in SSMS.
4. Make sure the first line, `USE AdventureWorks2022`, runs so you are in the right database.
5. Select a single query and press **F5** to run it.

> ⚠️ Q1 and Q2 **modify** the `HumanResources.Employee` table. Run them once, and test on a restored copy of the database if you want to keep the original data unchanged.

---

## 📁 Repository Structure

```
SQL-AdventureWorks-Practice/
│
├── Task05.sql      # All queries for Task 05
├── SQL_05.docx     # Task questions
└── README.md       # Project documentation
```

---

## 🙋 Author

**Praveen R**

Aspiring Data Analyst | SQL | Power BI | Excel

[![GitHub](https://img.shields.io/badge/GitHub-07praveenr-181717?style=flat&logo=github)](https://github.com/07praveenr)

---

<div align="center">

⭐ If you found this helpful, please give the repo a star! ⭐

</div>
