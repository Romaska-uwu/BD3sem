--Create DataBase Univer
--go 

--use Univer 
--go 

--create table Cours(
--Id int primary key,
--student nvarchar(50) NOT NULL,
--)

use Univer
go

--ALTER table Cours ADD groop nvarchar(50) NOT NULL

--INSERT INTO Cours (Id, student, groop)
--VALUES 
--(1, 'Adamovich', '3IS'),
--(2, 'Ivanov', '1PI');

UPDATE Cours
Set id = 1
where Id = 1;

Select * From Cours 
Where Id = 1; 

Select * From Cours 

Delete Cours where student = 'Ivanov'

