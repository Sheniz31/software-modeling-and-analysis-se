
USE Twitch_Kursova;
GO

DROP TABLE IF EXISTS dbo.F_Съобщения;
DROP TABLE IF EXISTS dbo.F_Абонаменти;
DROP TABLE IF EXISTS dbo.F_Гледания;
DROP TABLE IF EXISTS dbo.D_НивоАбонамент;
DROP TABLE IF EXISTS dbo.D_Устройство;
DROP TABLE IF EXISTS dbo.D_Категория;
DROP TABLE IF EXISTS dbo.D_Канал;
DROP TABLE IF EXISTS dbo.D_Потребител;
DROP TABLE IF EXISTS dbo.D_Дата;
GO

CREATE TABLE dbo.D_Дата
(
    ДатаКлюч INT PRIMARY KEY,
    Дата DATE NOT NULL UNIQUE,
    Ден INT NOT NULL,
    Месец INT NOT NULL,
    Година INT NOT NULL,
    ИмеНаМесец NVARCHAR(20) NOT NULL
);

CREATE TABLE dbo.D_Потребител
(
    ПотребителКлюч INT IDENTITY(1,1) PRIMARY KEY,
    ИзточникПотребителID INT NOT NULL,
    ПотребителскоИме NVARCHAR(50) NOT NULL,
    Държава NVARCHAR(50) NULL,
    ВидАкаунт NVARCHAR(20) NOT NULL
);

CREATE TABLE dbo.D_Канал
(
    КаналКлюч INT IDENTITY(1,1) PRIMARY KEY,
    ИзточникКаналID INT NOT NULL,
    ИмеНаКанал NVARCHAR(70) NOT NULL
);

CREATE TABLE dbo.D_Категория
(
    КатегорияКлюч INT IDENTITY(1,1) PRIMARY KEY,
    ИзточникКатегорияID INT NOT NULL,
    ИмеНаКатегория NVARCHAR(80) NOT NULL
);

CREATE TABLE dbo.D_Устройство
(
    УстройствоКлюч INT IDENTITY(1,1) PRIMARY KEY,
    ИмеНаУстройство NVARCHAR(30) NOT NULL
);

CREATE TABLE dbo.D_НивоАбонамент
(
    НивоКлюч INT IDENTITY(1,1) PRIMARY KEY,
    ИмеНаНиво NVARCHAR(20) NOT NULL
);
GO

CREATE TABLE dbo.F_Гледания
(
    ГледанеФактID INT IDENTITY(1,1) PRIMARY KEY,
    ДатаКлюч INT NOT NULL,
    ПотребителКлюч INT NOT NULL,
    КаналКлюч INT NOT NULL,
    КатегорияКлюч INT NOT NULL,
    УстройствоКлюч INT NOT NULL,
    БройГледания INT NOT NULL DEFAULT 1,
    ПродължителностМинути INT NOT NULL,
    FOREIGN KEY (ДатаКлюч) REFERENCES dbo.D_Дата(ДатаКлюч),
    FOREIGN KEY (ПотребителКлюч) REFERENCES dbo.D_Потребител(ПотребителКлюч),
    FOREIGN KEY (КаналКлюч) REFERENCES dbo.D_Канал(КаналКлюч),
    FOREIGN KEY (КатегорияКлюч) REFERENCES dbo.D_Категория(КатегорияКлюч),
    FOREIGN KEY (УстройствоКлюч) REFERENCES dbo.D_Устройство(УстройствоКлюч)
);

CREATE TABLE dbo.F_Абонаменти
(
    АбонаментФактID INT IDENTITY(1,1) PRIMARY KEY,
    ДатаКлюч INT NOT NULL,
    ПотребителКлюч INT NOT NULL,
    КаналКлюч INT NOT NULL,
    НивоКлюч INT NOT NULL,
    БройАбонаменти INT NOT NULL DEFAULT 1,
    Приход DECIMAL(8,2) NOT NULL,
    FOREIGN KEY (ДатаКлюч) REFERENCES dbo.D_Дата(ДатаКлюч),
    FOREIGN KEY (ПотребителКлюч) REFERENCES dbo.D_Потребител(ПотребителКлюч),
    FOREIGN KEY (КаналКлюч) REFERENCES dbo.D_Канал(КаналКлюч),
    FOREIGN KEY (НивоКлюч) REFERENCES dbo.D_НивоАбонамент(НивоКлюч)
);

CREATE TABLE dbo.F_Съобщения
(
    СъобщениеФактID INT IDENTITY(1,1) PRIMARY KEY,
    ДатаКлюч INT NOT NULL,
    ПотребителКлюч INT NOT NULL,
    КаналКлюч INT NOT NULL,
    КатегорияКлюч INT NOT NULL,
    БройСъобщения INT NOT NULL DEFAULT 1,
    FOREIGN KEY (ДатаКлюч) REFERENCES dbo.D_Дата(ДатаКлюч),
    FOREIGN KEY (ПотребителКлюч) REFERENCES dbo.D_Потребител(ПотребителКлюч),
    FOREIGN KEY (КаналКлюч) REFERENCES dbo.D_Канал(КаналКлюч),
    FOREIGN KEY (КатегорияКлюч) REFERENCES dbo.D_Категория(КатегорияКлюч)
);
GO

DECLARE @Дата DATE = '2025-01-01';
WHILE @Дата <= '2025-02-28'
BEGIN
    INSERT INTO dbo.D_Дата
        (ДатаКлюч, Дата, Ден, Месец, Година, ИмеНаМесец)
    VALUES
        (CONVERT(INT, CONVERT(CHAR(8), @Дата, 112)), @Дата,
         DAY(@Дата), MONTH(@Дата), YEAR(@Дата),
         CASE MONTH(@Дата)
             WHEN 1 THEN N'Януари'
             WHEN 2 THEN N'Февруари'
         END);
    SET @Дата = DATEADD(DAY, 1, @Дата);
END;
GO

INSERT INTO dbo.D_Потребител
    (ИзточникПотребителID, ПотребителскоИме, Държава, ВидАкаунт)
SELECT ПотребителID, ПотребителскоИме, Държава, ВидАкаунт
FROM dbo.Потребители;

INSERT INTO dbo.D_Канал (ИзточникКаналID, ИмеНаКанал)
SELECT КаналID, ИмеНаКанал FROM dbo.Канали;

INSERT INTO dbo.D_Категория (ИзточникКатегорияID, ИмеНаКатегория)
SELECT КатегорияID, ИмеНаКатегория FROM dbo.Категории;

INSERT INTO dbo.D_Устройство (ИмеНаУстройство)
SELECT DISTINCT Устройство FROM dbo.Гледания;

INSERT INTO dbo.D_НивоАбонамент (ИмеНаНиво)
SELECT DISTINCT Ниво FROM dbo.Абонаменти;
GO

INSERT INTO dbo.F_Гледания
    (ДатаКлюч, ПотребителКлюч, КаналКлюч, КатегорияКлюч,
     УстройствоКлюч, БройГледания, ПродължителностМинути)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), CAST(g.НачалоГледане AS DATE), 112)),
    dp.ПотребителКлюч,
    dk.КаналКлюч,
    dcat.КатегорияКлюч,
    du.УстройствоКлюч,
    1,
    g.ПродължителностМинути
FROM dbo.Гледания g
JOIN dbo.Потребители p ON p.ПотребителID = g.ПотребителID
JOIN dbo.Излъчвания i ON i.ИзлъчванеID = g.ИзлъчванеID
JOIN dbo.Канали k ON k.КаналID = i.КаналID
JOIN dbo.Категории c ON c.КатегорияID = i.КатегорияID
JOIN dbo.D_Потребител dp ON dp.ИзточникПотребителID = p.ПотребителID
JOIN dbo.D_Канал dk ON dk.ИзточникКаналID = k.КаналID
JOIN dbo.D_Категория dcat ON dcat.ИзточникКатегорияID = c.КатегорияID
JOIN dbo.D_Устройство du ON du.ИмеНаУстройство = g.Устройство;

INSERT INTO dbo.F_Абонаменти
    (ДатаКлюч, ПотребителКлюч, КаналКлюч, НивоКлюч,
     БройАбонаменти, Приход)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), a.ДатаНачало, 112)),
    dp.ПотребителКлюч,
    dk.КаналКлюч,
    dn.НивоКлюч,
    1,
    a.Цена
FROM dbo.Абонаменти a
JOIN dbo.D_Потребител dp ON dp.ИзточникПотребителID = a.ПотребителID
JOIN dbo.D_Канал dk ON dk.ИзточникКаналID = a.КаналID
JOIN dbo.D_НивоАбонамент dn ON dn.ИмеНаНиво = a.Ниво;

INSERT INTO dbo.F_Съобщения
    (ДатаКлюч, ПотребителКлюч, КаналКлюч, КатегорияКлюч, БройСъобщения)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), CAST(s.ДатаИзпращане AS DATE), 112)),
    dp.ПотребителКлюч,
    dk.КаналКлюч,
    dcat.КатегорияКлюч,
    1
FROM dbo.Съобщения s
JOIN dbo.Потребители p ON p.ПотребителID = s.ПотребителID
JOIN dbo.Излъчвания i ON i.ИзлъчванеID = s.ИзлъчванеID
JOIN dbo.Канали k ON k.КаналID = i.КаналID
JOIN dbo.Категории c ON c.КатегорияID = i.КатегорияID
JOIN dbo.D_Потребител dp ON dp.ИзточникПотребителID = p.ПотребителID
JOIN dbo.D_Канал dk ON dk.ИзточникКаналID = k.КаналID
JOIN dbo.D_Категория dcat ON dcat.ИзточникКатегорияID = c.КатегорияID;
GO

SELECT N'Гледания' AS Таблица, COUNT(*) AS БройРедове FROM dbo.F_Гледания
UNION ALL SELECT N'Абонаменти', COUNT(*) FROM dbo.F_Абонаменти
UNION ALL SELECT N'Съобщения', COUNT(*) FROM dbo.F_Съобщения;
GO
