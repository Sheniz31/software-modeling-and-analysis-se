
USE Twitch_Kursova;
GO

SELECT COUNT(DISTINCT TABLE_NAME) AS БройТаблици,
       COUNT(*) AS БройАтрибути
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN
  (N'Потребители', N'Канали', N'Категории', N'Излъчвания',
   N'Последвания', N'Абонаменти', N'Съобщения', N'Гледания');
GO

SELECT N'Потребители' AS Таблица, COUNT(*) AS Брой FROM dbo.Потребители
UNION ALL SELECT N'Канали', COUNT(*) FROM dbo.Канали
UNION ALL SELECT N'Категории', COUNT(*) FROM dbo.Категории
UNION ALL SELECT N'Излъчвания', COUNT(*) FROM dbo.Излъчвания
UNION ALL SELECT N'Последвания', COUNT(*) FROM dbo.Последвания
UNION ALL SELECT N'Абонаменти', COUNT(*) FROM dbo.Абонаменти
UNION ALL SELECT N'Съобщения', COUNT(*) FROM dbo.Съобщения
UNION ALL SELECT N'Гледания', COUNT(*) FROM dbo.Гледания;
GO

SELECT N'Измерения' AS Вид, COUNT(*) AS Брой
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (N'D_Дата', N'D_Потребител', N'D_Канал',
                     N'D_Категория', N'D_Устройство', N'D_НивоАбонамент')
UNION ALL
SELECT N'Таблици с факти', COUNT(*)
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (N'F_Гледания', N'F_Абонаменти', N'F_Съобщения');
GO

SELECT N'F_Гледания' AS Таблица, COUNT(*) AS Брой FROM dbo.F_Гледания
UNION ALL SELECT N'F_Абонаменти', COUNT(*) FROM dbo.F_Абонаменти
UNION ALL SELECT N'F_Съобщения', COUNT(*) FROM dbo.F_Съобщения;
GO

SELECT name AS Име, type_desc AS Вид
FROM sys.objects
WHERE name IN (N'sp_ДобавиИзлъчване', N'fn_БройПоследователи', N'tr_ПроверкаНаСъобщение')
ORDER BY type_desc;
GO

SELECT * FROM dbo.v_ГледанияПоКанал
ORDER BY БройГледания DESC, ИмеНаКанал;
GO

SELECT * FROM dbo.v_АбонаментиПоКанал
ORDER BY БройАбонаменти DESC, ИмеНаКанал;
GO

SELECT * FROM dbo.v_СъобщенияПоКанал
ORDER BY БройСъобщения DESC, ИмеНаКанал;
GO

SELECT N'Гледания' AS Таблица,
       (SELECT COUNT(*) FROM dbo.Гледания) AS ВБазата,
       (SELECT SUM(БройГледания) FROM dbo.F_Гледания) AS ВСклада
UNION ALL
SELECT N'Абонаменти',
       (SELECT COUNT(*) FROM dbo.Абонаменти),
       (SELECT SUM(БройАбонаменти) FROM dbo.F_Абонаменти)
UNION ALL
SELECT N'Съобщения',
       (SELECT COUNT(*) FROM dbo.Съобщения),
       (SELECT SUM(БройСъобщения) FROM dbo.F_Съобщения);
GO
