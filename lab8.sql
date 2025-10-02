USE UNIVER;
GO

-- 1 задание
DROP VIEW Преподаватель;
GO

CREATE VIEW Преподаватель
AS
SELECT 
    TEACHER AS Код, 
    TEACHER_NAME AS Имя_преподавателя, 
    GENDER AS Пол, 
    PULPIT AS Код_кафедры
FROM TEACHER;

SELECT * FROM Преподаватель;

-- 2 задание
DROP VIEW Количество_кафедр;
GO

CREATE VIEW Количество_кафедр
AS
SELECT 
    f.FACULTY_NAME AS Факультет, 
    COUNT(p.PULPIT) AS Количество_кафедр
FROM FACULTY AS f
INNER JOIN PULPIT AS p
    ON f.FACULTY = p.FACULTY
GROUP BY f.FACULTY_NAME;

SELECT * FROM Количество_кафедр;

-- 3 задание
DROP VIEW Аудитории;
GO

CREATE VIEW Аудитории
AS
SELECT 
    a.AUDITORIUM AS Код, 
    a.AUDITORIUM_NAME AS Наименование_аудитории
FROM AUDITORIUM AS a
WHERE a.AUDITORIUM_TYPE LIKE 'ЛК%';

SELECT * FROM Аудитории;

-- 4 задание
DROP VIEW Лекционные_аудитории;
GO

CREATE VIEW Лекционные_аудитории
AS
SELECT 
    a.AUDITORIUM AS Код, 
    a.AUDITORIUM_NAME AS Наименование_аудитории
FROM AUDITORIUM AS a
WHERE a.AUDITORIUM_TYPE LIKE 'ЛК%'
WITH CHECK OPTION; 

SELECT * FROM Лекционные_аудитории;

-- 5 задание
DROP VIEW Дисциплины;
GO

CREATE VIEW Дисциплины
AS
SELECT TOP 100
    SUBJECT AS Код,
    SUBJECT_NAME AS Наименование_дисциплины,
    PULPIT AS Код_кафедры
FROM SUBJECT
ORDER BY SUBJECT_NAME;

SELECT * FROM Дисциплины;

-- 6 задание
DROP VIEW Количество_кафедр_SCHEMABINDING;
GO

CREATE VIEW Количество_кафедр_SCHEMABINDING
WITH SCHEMABINDING
AS
SELECT 
    f.FACULTY_NAME AS Факультет, 
    COUNT_BIG(p.PULPIT) AS Количество_кафедр
FROM dbo.FACULTY AS f
INNER JOIN dbo.PULPIT AS p
    ON f.FACULTY = p.FACULTY
GROUP BY f.FACULTY_NAME;

SELECT * FROM Количество_кафедр_SCHEMABINDING;


