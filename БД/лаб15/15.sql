USE UNIVER;
GO

CREATE TABLE TR_AUDIT (
    ID INT IDENTITY,                -- Уникальный идентификатор
    STMT VARCHAR(20) CHECK (STMT IN ('INS', 'DEL', 'UPD')), -- Тип события
    TRNAME VARCHAR(50),             -- Имя триггера
    CC NVARCHAR(MAX)                -- Данные строки
);



-- 1
CREATE TRIGGER TR_TEACHER_INS
ON TEACHER
AFTER INSERT
AS
BEGIN
    INSERT INTO TR_AUDIT (STMT, TRNAME, CC)
    SELECT 
        'INS', 
        'TR_TEACHER_INS', 
        'TEACHER: ' + TEACHER_NAME + ', GENDER: ' + GENDER + ', PULPIT: ' + PULPIT
    FROM INSERTED;
END;

INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT)
VALUES ('ИВАНОВА', 'Иванова Елена Петровна', 'ж', 'ИСиТ');

SELECT * FROM TR_AUDIT;
SELECT * FROM TEACHER;

-- 2
CREATE TRIGGER TR_TEACHER_DEL
ON TEACHER
AFTER DELETE
AS
BEGIN
    INSERT INTO TR_AUDIT (STMT, TRNAME, CC)
    SELECT 
        'DEL', 
        'TR_TEACHER_DEL', 
        'DELETED TEACHER: ' + TEACHER
    FROM DELETED;
END;

DELETE FROM TEACHER WHERE TEACHER = 'ИВАНОВА';

SELECT * FROM TR_AUDIT;
SELECT * FROM TEACHER;

-- 3
CREATE TRIGGER TR_TEACHER_UPD
ON TEACHER
AFTER UPDATE
AS
BEGIN
    INSERT INTO TR_AUDIT (STMT, TRNAME, CC)
    SELECT 
        'UPD', 
        'TR_TEACHER_UPD', 
        'BEFORE: TEACHER: ' + D.TEACHER_NAME + ', GENDER: ' + D.GENDER + ', PULPIT: ' + D.PULPIT +
        ' | AFTER: TEACHER: ' + I.TEACHER_NAME + ', GENDER: ' + I.GENDER + ', PULPIT: ' + I.PULPIT
    FROM DELETED D
    INNER JOIN INSERTED I ON D.TEACHER = I.TEACHER;
END;

UPDATE TEACHER
SET TEACHER_NAME = 'Иванова Елена Сергеевна', GENDER = 'ж'
WHERE TEACHER = 'ИВАНОВА';

SELECT * FROM TR_AUDIT;
SELECT * FROM TEACHER;

DROP TRIGGER TR_TEACHER_UPD;
GO

--4
CREATE TRIGGER TR_TEACHER
ON TEACHER
AFTER INSERT, DELETE, UPDATE
AS
BEGIN
    -- Проверка события INSERT
    IF EXISTS (SELECT * FROM INSERTED) AND NOT EXISTS (SELECT * FROM DELETED)
    BEGIN
        INSERT INTO TR_AUDIT (STMT, TRNAME, CC)
        SELECT 
            'INS',
            'TR_TEACHER',
            'INSERTED: TEACHER: ' + TEACHER_NAME
        FROM INSERTED;
    END;

    -- Проверка события DELETE
    IF EXISTS (SELECT * FROM DELETED) AND NOT EXISTS (SELECT * FROM INSERTED)
    BEGIN
        INSERT INTO TR_AUDIT (STMT, TRNAME, CC)
        SELECT 
            'DEL',
            'TR_TEACHER',
            'DELETED: TEACHER: ' + TEACHER
        FROM DELETED;
    END;

    -- Проверка события UPDATE
    IF EXISTS (SELECT * FROM INSERTED) AND EXISTS (SELECT * FROM DELETED)
    BEGIN
        INSERT INTO TR_AUDIT (STMT, TRNAME, CC)
        SELECT 
            'UPD',
            'TR_TEACHER',
            'BEFORE: TEACHER: ' + d.TEACHER_NAME + 
            ' AFTER: TEACHER: ' + i.TEACHER_NAME
        FROM DELETED d
        INNER JOIN INSERTED i ON d.TEACHER = i.TEACHER;
    END;
END;
GO

-- Тестирование триггера TR_TEACHER
-- Вставка данных (INSERT)
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT)
VALUES ('ИВАНОВ', 'Иванов Алексей Викторович', 'м', 'ИСиТ');

-- Обновление данных (UPDATE)
UPDATE TEACHER
SET TEACHER_NAME = 'Иванов'
WHERE TEACHER = 'ИВАНОВ';

-- Удаление данных (DELETE)
DELETE FROM TEACHER
WHERE TEACHER = 'ИВАНОВ';

-- Просмотр содержимого таблицы TR_AUDIT
SELECT * FROM TR_AUDIT;

-- Просмотр содержимого таблицы TEACHER
SELECT * FROM TEACHER;
GO

-- Удаление триггера TR_TEACHER
DROP TRIGGER IF EXISTS TR_TEACHER;
GO

USE UNIVER;  -- Выбор базы данных UNIVER
GO

-- 5
-- Создание AFTER-триггера на вставку в таблицу STUDENT
CREATE TRIGGER TR_STUDENT_INS
ON STUDENT
AFTER INSERT
AS
BEGIN
    PRINT 'AFTER-триггер TR_STUDENT_INS сработал.';
END;
GO

-- Попытка вставки записи, нарушающей ограничение целостности
-- IDGROUP = 999 не существует в таблице GROUPS
BEGIN TRY
    INSERT INTO STUDENT (IDSTUDENT, IDGROUP, NAME, BDAY)
    VALUES (1100, 999, 'Иванов Иван Иванович', '1990-01-01');
END TRY
BEGIN CATCH
    PRINT 'Ошибка: ' + ERROR_MESSAGE();  -- Вывод сообщения об ошибке
END CATCH;

-- Проверка содержимого таблицы STUDENT
SELECT * FROM STUDENT;

-- Проверка содержимого таблицы GROUPS
SELECT * FROM GROUPS;
GO

--6
USE UNIVER;  -- Убедитесь, что вы работаете в правильной базе данных
GO

-- Отключение DDL-триггера
DISABLE TRIGGER DDL_UNIVER ON DATABASE;  
GO

-- Удаление существующих триггеров для повторного выполнения
DROP TRIGGER IF EXISTS TR_TEACHERS_DEL1, TR_TEACHERS_DEL2, TR_TEACHERS_DEL3;
GO

-- Создание триггера TR_TEACHERS_DEL1
CREATE TRIGGER TR_TEACHERS_DEL1 
ON TEACHER 
AFTER DELETE
AS
BEGIN
  DECLARE @A1 CHAR(10);
  DECLARE @A2 VARCHAR(100);
  DECLARE @A3 CHAR(1);
  DECLARE @A4 CHAR(20);
  DECLARE @IN VARCHAR(300);
  
  SELECT @A1 = [TEACHER], @A2 = [TEACHER_NAME], @A3 = [GENDER], @A4 = [PULPIT] FROM DELETED;

  SET @IN = CONCAT(TRIM(@A1), ' ', @A2, ' ', @A3, ' ', @A4);
  
  INSERT INTO TR_AUDIT(STMT, TRNAME, CC)
  VALUES('DEL', 'TR_TEACHERS_DEL1', @IN);
END;
GO

-- Создание триггера TR_TEACHERS_DEL2
CREATE TRIGGER TR_TEACHERS_DEL2 
ON TEACHER 
AFTER DELETE
AS
BEGIN
  DECLARE @A1 CHAR(10);
  DECLARE @A2 VARCHAR(100);
  DECLARE @A3 CHAR(1);
  DECLARE @A4 CHAR(20);
  DECLARE @IN VARCHAR(300);
  
  SELECT @A1 = [TEACHER], @A2 = [TEACHER_NAME], @A3 = [GENDER], @A4 = [PULPIT] FROM DELETED;

  SET @IN = CONCAT(TRIM(@A1), ' ', @A2, ' ', @A3, ' ', @A4);
  
  INSERT INTO TR_AUDIT(STMT, TRNAME, CC)
  VALUES('DEL', 'TR_TEACHERS_DEL2', @IN);
END;
GO

-- Создание триггера TR_TEACHERS_DEL3
CREATE TRIGGER TR_TEACHERS_DEL3 
ON TEACHER 
AFTER DELETE
AS
BEGIN
  DECLARE @A1 CHAR(10);
  DECLARE @A2 VARCHAR(100);
  DECLARE @A3 CHAR(1);
  DECLARE @A4 CHAR(20);
  DECLARE @IN VARCHAR(300);
  
  SELECT @A1 = [TEACHER], @A2 = [TEACHER_NAME], @A3 = [GENDER], @A4 = [PULPIT] FROM DELETED;

  SET @IN = CONCAT(TRIM(@A1), ' ', @A2, ' ', @A3, ' ', @A4);
  
  INSERT INTO TR_AUDIT(STMT, TRNAME, CC)
  VALUES('DEL', 'TR_TEACHERS_DEL3', @IN);
END;
GO

-- Получение списка триггеров таблицы TEACHER
SELECT T.NAME AS TriggerName, E.TYPE_DESC AS TriggerEvent
FROM SYS.TRIGGERS T 
JOIN SYS.TRIGGER_EVENTS E ON T.OBJECT_ID = E.OBJECT_ID
WHERE OBJECT_NAME(T.PARENT_ID) = 'TEACHER' AND E.TYPE_DESC = 'DELETE';
GO

-- Упорядочивание выполнения триггеров
EXEC SP_SETTRIGGERORDER @TRIGGERNAME = 'TR_TEACHERS_DEL3', @ORDER = 'FIRST', @STMTTYPE = 'DELETE';
EXEC SP_SETTRIGGERORDER @TRIGGERNAME = 'TR_TEACHERS_DEL2', @ORDER = 'LAST', @STMTTYPE = 'DELETE';
GO

-- Вставка и удаление данных для проверки триггеров
INSERT INTO TEACHER(GENDER, PULPIT, TEACHER, TEACHER_NAME)
VALUES('М', 'ИСиТ', 'БЛД', 'БЕЛОДЕД НИКОЛАЙ ИВАНОВИЧ');
GO

DELETE FROM TEACHER WHERE TEACHER = 'БЛД';
GO

-- Проверка содержимого таблицы TR_AUDIT
SELECT * FROM TR_AUDIT;
GO

-- Удаление триггеров
DROP TRIGGER IF EXISTS TR_TEACHERS_DEL3, TR_TEACHERS_DEL2, TR_TEACHERS_DEL1;
GO

-- Включение DDL-триггера обратно
ENABLE TRIGGER DDL_UNIVER ON DATABASE;  
GO

--7
CREATE TRIGGER AT_TRIG ON AUDITORIUM_TYPE AFTER INSERT, DELETE, UPDATE
AS
BEGIN
  DECLARE @COUNT INT = (SELECT COUNT(*) FROM AUDITORIUM_TYPE);
  IF(@COUNT >= 5)
  BEGIN
    RAISERROR('ОБЩЕЕ КОЛ-ВО СТРОК НЕ МОЖЕТ БЫТЬ > 5!', 11 , 1);
    ROLLBACK;  -- Откат транзакции
  END;
END;

BEGIN TRAN
  INSERT INTO AUDITORIUM_TYPE (AUDITORIUM_TYPE) VALUES ('1');  -- Пример вставки
COMMIT;

SELECT * FROM AUDITORIUM_TYPE;  -- Проверка содержимого таблицы



DROP TRIGGER IF EXISTS AT_TRIG;  -- Удаление триггера
GO

--8
CREATE TRIGGER FACULTY_TRIG ON FACULTY INSTEAD OF DELETE
AS
BEGIN
  RAISERROR('УДАЛЕНИЕ СТРОК ЗАПРЕЩЕНО!', 18, 1);  -- Сообщение об ошибке
  RETURN;  -- Прекращение выполнения триггера
END;

DELETE FROM FACULTY;  -- Попытка удаления
SELECT * FROM FACULTY;  -- Проверка содержимого таблицы

DROP TRIGGER IF EXISTS FACULTY_TRIG;  -- Удаление триггера
GO

--9
CREATE TRIGGER FACULTY_TRIG ON FACULTY INSTEAD OF DELETE
AS
BEGIN
  RAISERROR('УДАЛЕНИЕ СТРОК ЗАПРЕЩЕНО!', 18, 1);  -- Сообщение об ошибке
  RETURN;  -- Прекращение выполнения триггера
END;

DELETE FROM FACULTY;  -- Попытка удаления
SELECT * FROM FACULTY;  -- Проверка содержимого таблицы

DROP TRIGGER IF EXISTS FACULTY_TRIG;  -- Удаление триггера
GO