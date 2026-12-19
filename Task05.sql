use AdventureWorks2022
select top 10 * from person.person
select * from HumanResources.Employee

--❖	Add new column in ‘HumanResources.Employee’ table, column name is ‘experience_level’ char data type. 
alter table HumanResources.Employee
add experience_level char(1)

--❖	Update the ‘experience_level’ column; in which data is, employee’s experience is above 10 years so fill ‘A’, below 10 years and above 5 years so fill ‘B’ otherwise ‘C’. Here, employee experience related column is not existing, so calculate through its HireDate column.
update HumanResources.Employee
set experience_level =
						case
						when datediff(year,HireDate,getdate())>10 then 'A'
						when datediff(year,HireDate,getdate())>5 then 'B'
						else 'C'
						end


--❖	Write a query in SQL to retrieve the total sales for each year. Return the year part of order date and total due amount. Sort the result in ascending order on year part of order date.


select year(OrderDate) as Order_Year
		,sum(TotalDue) as TotalSales
		from Sales.SalesOrderHeader
		group by year(OrderDate)
		order by Order_Year asc


--Write a query in SQL to retrieve the RateChangeDate, full name (first name, middle name and last name) and weekly salary (40 hours in a week) of employees. In the output the RateChangeDate should appears in date format. Sort the output in ascending order on fullname.
--(Use HumanResources.EmployeePayHistory and Person.Person)

select * from  Person.Person
select * from HumanResources.EmployeePayHistory 

select cast(e.RateChangeDate as date) as RateChangeDate,
	   p.FirstName+ ' ' + isnull(p.MiddleName + ' ','' )+ p.LastName as FullName,e.Rate * 40 as WeeklySalary
	   from HumanResources.EmployeePayHistory e
	   join Person.Person p on e.BusinessEntityID = p.BusinessEntityID
	   order by FullName asc


select * from Sales.SalesOrderDetail


--❖	Write a query in SQL to find the sum, average, and number of order quantity for those orders whose ids are 43659 and 43664 and product id starting with '71'. Return SalesOrderID,ProductID, OrderQty, sum, average, and number of order quantity.
-- (Use Sales.SalesOrderDetail)

select SalesOrderID,ProductID,OrderQty,
	   sum(OrderQty) over (partition by SalesOrderID) as SumQty,
	   avg(OrderQty) over (partition by SalesOrderID) as AvgQty,
	   count(OrderQty) over (partition by SalesOrderID) as NoQty
	   from Sales.SalesOrderDetail
	   where SalesOrderID in (43659,43664) and ProductId like '71%'

--❖	Write a query in SQL to ordered the BusinessEntityID column descendingly when SalariedFlag set to 'true' and BusinessEntityID in ascending order when SalariedFlag set to 'false'. Return BusinessEntityID, SalariedFlag columns. (Use HumanResources.Employee)
select BusinessEntityID,SalariedFlag from 
HumanResources.Employee
order by 
case when SalariedFlag = 1 then BusinessEntityID end desc,
case when SalariedFlag = 0 then BusinessEntityID end asc



select p.FirstName, p.LastName,
       row_number() over (order by a.PostalCode) as "Row Number",
       rank()       over (order by a.PostalCode) as "Rank",
       dense_rank() over (order by a.PostalCode) as "Dense Rank",
       ntile(4)     over (order by a.PostalCode) as "Quartile",
       s.SalesYTD, a.PostalCode
from Sales.SalesPerson s
join Person.Person p on s.BusinessEntityID = p.BusinessEntityID
join Person.BusinessEntityAddress ea on p.BusinessEntityID = ea.BusinessEntityID
join Person.Address a on ea.AddressID = a.AddressID
where s.TerritoryID is not null
  and s.SalesYTD <> 0
order by a.PostalCode;