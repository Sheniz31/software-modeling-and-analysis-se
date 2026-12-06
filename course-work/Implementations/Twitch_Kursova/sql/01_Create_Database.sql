
USE master;
GO

IF DB_ID(N'Twitch_Kursova') IS NOT NULL
BEGIN
    ALTER DATABASE Twitch_Kursova SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Twitch_Kursova;
END;
GO

CREATE DATABASE Twitch_Kursova;
GO

USE Twitch_Kursova;
GO

CREATE TABLE dbo.Потребители
(
    ПотребителID INT IDENTITY(1,1) PRIMARY KEY,
    ПотребителскоИме NVARCHAR(50) NOT NULL UNIQUE,
    Имейл NVARCHAR(100) NOT NULL UNIQUE,
    ДатаРегистрация DATE NOT NULL,
    Държава NVARCHAR(50) NULL,
    ВидАкаунт NVARCHAR(20) NOT NULL DEFAULT N'Обикновен',
    CONSTRAINT CK_Потребители_ВидАкаунт
        CHECK (ВидАкаунт IN (N'Обикновен', N'Стриймър'))
);
GO

CREATE TABLE dbo.Канали
(
    КаналID INT IDENTITY(1,1) PRIMARY KEY,
    СобственикID INT NOT NULL,
    ИмеНаКанал NVARCHAR(70) NOT NULL UNIQUE,
    Описание NVARCHAR(300) NULL,
    ДатаСъздаване DATE NOT NULL,
    Език NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_Канали_Потребители
        FOREIGN KEY (СобственикID) REFERENCES dbo.Потребители(ПотребителID)
);
GO

CREATE TABLE dbo.Категории
(
    КатегорияID INT IDENTITY(1,1) PRIMARY KEY,
    ИмеНаКатегория NVARCHAR(80) NOT NULL UNIQUE,
    Описание NVARCHAR(250) NULL
);
GO

CREATE TABLE dbo.Излъчвания
(
    ИзлъчванеID INT IDENTITY(1,1) PRIMARY KEY,
    КаналID INT NOT NULL,
    КатегорияID INT NOT NULL,
    Заглавие NVARCHAR(120) NOT NULL,
    Начало DATETIME2 NOT NULL,
    Край DATETIME2 NULL,
    БройЗрители INT NOT NULL DEFAULT 0,
    Език NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_Излъчвания_Канали
        FOREIGN KEY (КаналID) REFERENCES dbo.Канали(КаналID),
    CONSTRAINT FK_Излъчвания_Категории
        FOREIGN KEY (КатегорияID) REFERENCES dbo.Категории(КатегорияID),
    CONSTRAINT CK_Излъчвания_Зрители CHECK (БройЗрители >= 0)
);
GO

CREATE TABLE dbo.Последвания
(
    ПотребителID INT NOT NULL,
    КаналID INT NOT NULL,
    ДатаПоследване DATE NOT NULL,
    CONSTRAINT PK_Последвания PRIMARY KEY (ПотребителID, КаналID),
    CONSTRAINT FK_Последвания_Потребители
        FOREIGN KEY (ПотребителID) REFERENCES dbo.Потребители(ПотребителID),
    CONSTRAINT FK_Последвания_Канали
        FOREIGN KEY (КаналID) REFERENCES dbo.Канали(КаналID)
);
GO

CREATE TABLE dbo.Абонаменти
(
    АбонаментID INT IDENTITY(1,1) PRIMARY KEY,
    ПотребителID INT NOT NULL,
    КаналID INT NOT NULL,
    ДатаНачало DATE NOT NULL,
    ДатаКрай DATE NULL,
    Ниво NVARCHAR(20) NOT NULL,
    Цена DECIMAL(8,2) NOT NULL,
    Статус NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_Абонаменти_Потребители
        FOREIGN KEY (ПотребителID) REFERENCES dbo.Потребители(ПотребителID),
    CONSTRAINT FK_Абонаменти_Канали
        FOREIGN KEY (КаналID) REFERENCES dbo.Канали(КаналID),
    CONSTRAINT CK_Абонаменти_Ниво CHECK (Ниво IN (N'Ниво 1', N'Ниво 2', N'Ниво 3')),
    CONSTRAINT CK_Абонаменти_Цена CHECK (Цена >= 0),
    CONSTRAINT CK_Абонаменти_Статус CHECK (Статус IN (N'Активен', N'Изтекъл'))
);
GO

CREATE TABLE dbo.Съобщения
(
    СъобщениеID INT IDENTITY(1,1) PRIMARY KEY,
    ИзлъчванеID INT NOT NULL,
    ПотребителID INT NOT NULL,
    Текст NVARCHAR(500) NOT NULL,
    ДатаИзпращане DATETIME2 NOT NULL,
    ОтМодератор BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Съобщения_Излъчвания
        FOREIGN KEY (ИзлъчванеID) REFERENCES dbo.Излъчвания(ИзлъчванеID),
    CONSTRAINT FK_Съобщения_Потребители
        FOREIGN KEY (ПотребителID) REFERENCES dbo.Потребители(ПотребителID)
);
GO

CREATE TABLE dbo.Гледания
(
    ГледанеID INT IDENTITY(1,1) PRIMARY KEY,
    ПотребителID INT NOT NULL,
    ИзлъчванеID INT NOT NULL,
    НачалоГледане DATETIME2 NOT NULL,
    ПродължителностМинути INT NOT NULL,
    Устройство NVARCHAR(30) NOT NULL,
    CONSTRAINT FK_Гледания_Потребители
        FOREIGN KEY (ПотребителID) REFERENCES dbo.Потребители(ПотребителID),
    CONSTRAINT FK_Гледания_Излъчвания
        FOREIGN KEY (ИзлъчванеID) REFERENCES dbo.Излъчвания(ИзлъчванеID),
    CONSTRAINT CK_Гледания_Продължителност CHECK (ПродължителностМинути >= 0)
);
GO

PRINT N'Основната база и осемте таблици са създадени.';
GO
