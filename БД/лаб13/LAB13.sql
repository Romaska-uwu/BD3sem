USE UNIVER;
GO

--1
CREATE PROCEDURE PSUBJECT
AS
BEGIN
    DECLARE @a INT = (SELECT COUNT(*) FROM SUBJECT);
    SELECT SUBJECT, SUBJECT_NAME, PULPIT FROM SUBJECT;
    PRINT 'Количество записей в таблице: ' + CAST(@a AS NVARCHAR);
    RETURN @a;
END;
GO


EXEC PSUBJECT;

--2 
ALTER PROCEDURE [dbo].[PSUBJECT] 
    @p NVARCHAR(20) = NULL,  
    @c INT OUTPUT            
AS
BEGIN
    DECLARE @a INT;
    SET @a = (SELECT COUNT(*) FROM SUBJECT);
    PRINT 'Параметры: @p = ' + ISNULL(@p, 'NULL') + ', @c = ' + ISNULL(CAST(@c AS NVARCHAR), 'NULL');
    SELECT SUBJECT, SUBJECT_NAME, PULPIT 
    FROM SUBJECT 
    WHERE PULPIT = ISNULL(@p, PULPIT);
    SET @c = @@ROWCOUNT; 
    RETURN @a;
END;
GO


DECLARE @resultCount INT;  
EXEC @resultCount = PSUBJECT @p = 'ИСиТ', @c = @resultCount OUTPUT;
SELECT @resultCount AS TotalSubjects;


--3
CREATE TABLE #SUBJECT
(
    code_S CHAR(10) PRIMARY KEY,  
    name_S VARCHAR(100),         
    name_P CHAR(20)              
);


ALTER PROCEDURE PSUBJECT 
    @p VARCHAR(20) = NULL 
AS
BEGIN
    PRINT 'Параметры: @p = ' + ISNULL(@p, 'NULL');
    DECLARE @count INT = (SELECT COUNT(*) FROM SUBJECT);
    PRINT 'Общее количество записей: ' + CAST(@count AS VARCHAR(10));
    DECLARE @count2 INT = (SELECT COUNT(*) FROM SUBJECT WHERE PULPIT = @p);
    PRINT 'Из ' + CAST(@count AS VARCHAR(10)) + ' записей подходит ' + CAST(@count2 AS VARCHAR(10)) + ' записей.';
    SELECT SUBJECT AS code_S, 
           SUBJECT_NAME AS name_S, 
           PULPIT AS name_P
    FROM SUBJECT 
    WHERE PULPIT = ISNULL(@p, PULPIT); 
	END;
GO



INSERT INTO #SUBJECT 
EXEC PSUBJECT @p = 'ИСиТ';
SELECT * FROM #SUBJECT;

DROP PROCEDURE PSUBJECT;



--4
CREATE PROCEDURE PAUDITORIUM_INSERT 
    @a CHAR(20),       
    @n VARCHAR(50),    
    @c INT = 0,        
    @t CHAR(10)       
AS
BEGIN
    BEGIN TRY
        INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_CAPACITY, AUDITORIUM_TYPE)
        VALUES (@a, @n, @c, @t);
        RETURN 1;
    END TRY
    BEGIN CATCH
        PRINT 'Номер ошибки: ' + CAST(ERROR_NUMBER() AS VARCHAR(6));
        PRINT 'Сообщение: ' + ERROR_MESSAGE();
        PRINT 'Уровень серьезности: ' + CAST(ERROR_SEVERITY() AS VARCHAR(6));
        PRINT 'Состояние ошибки: ' + CAST(ERROR_STATE() AS VARCHAR(6));
        PRINT 'Строка ошибки: ' + CAST(ERROR_LINE() AS VARCHAR(6));
        IF ERROR_PROCEDURE() IS NOT NULL
        BEGIN
            PRINT 'Имя процедуры: ' + ERROR_PROCEDURE();
        END;
        RETURN -1;
    END CATCH
END;
GO
	

DECLARE @inProc INT;
EXEC @inProc = PAUDITORIUM_INSERT @a = '1223-1', @n = 'ЛК', @c = 40, @t = 'AUD';
PRINT 'Результат выполнения: ' + CAST(@inProc AS VARCHAR(3));
EXEC @inProc = PAUDITORIUM_INSERT @a = '1443-1', @n = 'ЛeК', @c = 99, @t = 'ttt';
PRINT 'Результат выполнения: ' + CAST(@inProc AS VARCHAR(3));
EXEC @inProc = PAUDITORIUM_INSERT @a = '1-1', @n = 'ЛБ-К', @c = 100, @t = 'AUD2';
PRINT 'Результат выполнения: ' + CAST(@inProc AS VARCHAR(3));
EXEC @inProc = PAUDITORIUM_INSERT @a = '999-1', @n = 'ЛБ-СК', @c = 400, @t = 'AUD3';
PRINT 'Результат выполнения: ' + CAST(@inProc AS VARCHAR(3));
SELECT * FROM AUDITORIUM;

--5
CREATE PROCEDURE SUBJECT_REPORT 
    @p CHAR(10) -- Код кафедры
AS
BEGIN
    BEGIN TRY
	DECLARE @count INT = (SELECT COUNT(*) FROM SUBJECT WHERE PULPIT = @p);
        IF (@count = 0)
        BEGIN
            RAISERROR('Ошибка в параметрах: кафедра с кодом %s не найдена.', 11, 1, @p);
        END;
        DECLARE subj CURSOR LOCAL STATIC 
        FOR SELECT RTRIM(SUBJECT) FROM SUBJECT WHERE PULPIT = @p;
        DECLARE @resStr VARCHAR(MAX) = '';
        DECLARE @locSubj VARCHAR(50);
        OPEN subj;
        FETCH NEXT FROM subj INTO @locSubj;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @resStr = CONCAT(@resStr, @locSubj, ', ');
            FETCH NEXT FROM subj INTO @locSubj;
        END;
        CLOSE subj;
        DEALLOCATE subj;
        IF (LEN(@resStr) > 2)
        BEGIN
            SET @resStr = LEFT(@resStr, LEN(@resStr) - 2);
        END;
        PRINT 'Список дисциплин для кафедры: ' + @p;
        PRINT SPACE(3) + @resStr;
        RETURN @count;
    END TRY
    BEGIN CATCH
        PRINT 'Произошла ошибка!';
        PRINT 'Сообщение: ' + ERROR_MESSAGE();
        IF ERROR_PROCEDURE() IS NOT NULL
        BEGIN
            PRINT 'Имя процедуры: ' + ERROR_PROCEDURE();
        END;
        RETURN -1;
    END CATCH
END;
GO


DECLARE @result INT;
EXEC @result = SUBJECT_REPORT @p = 'ИСиТ';
PRINT 'Количество дисциплин: ' + CAST(@result AS VARCHAR(3));
EXEC @result = SUBJECT_REPORT @p = 'FAIL';
PRINT 'Количество дисциплин: ' + CAST(@result AS VARCHAR(3));


DROP PROCEDURE SUBJECT_REPORT;


--6
CREATE PROCEDURE PAUDITORIUM_INSERTX 
    @a CHAR(20), 
    @n VARCHAR(50), 
    @c INT = 0, 
    @t CHAR(10), 
    @tn VARCHAR(50)
AS
BEGIN
    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
        BEGIN TRANSACTION;
        INSERT INTO AUDITORIUM_TYPE (AUDITORIUM_TYPE, AUDITORIUM_TYPENAME)
        VALUES (@t, @tn);
        DECLARE @rc INT;
        EXEC @rc = PAUDITORIUM_INSERT @a = @a, @n = @n, @c = @c, @t = @t;
        IF @rc = -1
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN -1;
        END;
        COMMIT TRANSACTION;
        RETURN 1; 
    END TRY
    BEGIN CATCH
        PRINT 'Произошла ошибка!';
        PRINT 'Номер ошибки: ' + CAST(ERROR_NUMBER() AS VARCHAR(6));
        PRINT 'Сообщение: ' + ERROR_MESSAGE();
        PRINT 'Уровень: ' + CAST(ERROR_SEVERITY() AS VARCHAR(6));
        PRINT 'Метка: ' + CAST(ERROR_STATE() AS VARCHAR(6));
        PRINT 'Номер строки: ' + CAST(ERROR_LINE() AS VARCHAR(8));
        IF ERROR_PROCEDURE() IS NOT NULL
        BEGIN
            PRINT 'Имя процедуры: ' + ERROR_PROCEDURE();
        END;
        IF @@TRANCOUNT > 0 
            ROLLBACK TRANSACTION;
        RETURN -1; 
    END CATCH
END;
GO



DECLARE @rc INT;
EXEC @rc = PAUDITORIUM_INSERTX 
    @a = '1223-1', 
    @n = 'AUD66', 
    @c = 40, 
    @t = 'AUD66', 
    @tn = 'new type';
PRINT 'Выполнение с кодом: ' + CAST(@rc AS VARCHAR(3));
EXEC @rc = PAUDITORIUM_INSERTX 
    @a = '1223-1', 
    @n = 'ЛК', 
    @c = 40, 
    @t = 'AUD662', 
    @tn = 'new type2';
PRINT 'Выполнение с кодом: ' + CAST(@rc AS VARCHAR(3));
SELECT * FROM AUDITORIUM;
SELECT * FROM AUDITORIUM_TYPE;
