-- Таблица Товары
CREATE TABLE Товары (
    ИдентификаторТовара INT PRIMARY KEY IDENTITY(1,1),
    НаименованиеТовара VARCHAR(255) NOT NULL,
    Цена DECIMAL(10,2) NOT NULL,
    Описание TEXT,
    КоличествоНаСкладе INT NOT NULL
);
GO

-- Таблица Покупатели
CREATE TABLE Покупатели (
    ИдентификаторПокупателя INT PRIMARY KEY IDENTITY(1,1),
    ИмяПокупателя VARCHAR(255) NOT NULL,
    Телефон VARCHAR(15) NOT NULL,
    Адрес VARCHAR(255)
);
GO

-- Таблица Продажи
CREATE TABLE Продажи (
    ИдентификаторПродажи INT PRIMARY KEY IDENTITY(1,1),
    ИдентификаторТовара INT NOT NULL,
    ИдентификаторПокупателя INT NOT NULL,
    ДатаСделки DATE NOT NULL,
    КоличествоЗаказанного INT NOT NULL,
    FOREIGN KEY (ИдентификаторТовара) REFERENCES Товары(ИдентификаторТовара),
    FOREIGN KEY (ИдентификаторПокупателя) REFERENCES Покупатели(ИдентификаторПокупателя)
);
GO
