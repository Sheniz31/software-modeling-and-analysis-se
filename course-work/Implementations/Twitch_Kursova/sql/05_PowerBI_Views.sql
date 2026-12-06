USE Twitch_Kursova;
GO

CREATE OR ALTER VIEW dbo.v_ГледанияПоКанал
AS
SELECT
    k.ИмеНаКанал,
    COUNT(g.ГледанеID) AS БройГледания,
    SUM(g.ПродължителностМинути) AS ОбщоМинути
FROM dbo.Канали k
LEFT JOIN dbo.Излъчвания i ON i.КаналID = k.КаналID
LEFT JOIN dbo.Гледания g ON g.ИзлъчванеID = i.ИзлъчванеID
GROUP BY k.ИмеНаКанал;
GO

CREATE OR ALTER VIEW dbo.v_АбонаментиПоКанал
AS
SELECT
    k.ИмеНаКанал,
    COUNT(a.АбонаментID) AS БройАбонаменти,
    SUM(a.Цена) AS ОбщоПриходи
FROM dbo.Канали k
LEFT JOIN dbo.Абонаменти a ON a.КаналID = k.КаналID
GROUP BY k.ИмеНаКанал;
GO

CREATE OR ALTER VIEW dbo.v_СъобщенияПоКанал
AS
SELECT
    k.ИмеНаКанал,
    COUNT(s.СъобщениеID) AS БройСъобщения
FROM dbo.Канали k
LEFT JOIN dbo.Излъчвания i ON i.КаналID = k.КаналID
LEFT JOIN dbo.Съобщения s ON s.ИзлъчванеID = i.ИзлъчванеID
GROUP BY k.ИмеНаКанал;
GO

SELECT * FROM dbo.v_ГледанияПоКанал ORDER BY БройГледания DESC, ИмеНаКанал;
SELECT * FROM dbo.v_АбонаментиПоКанал ORDER BY БройАбонаменти DESC, ИмеНаКанал;
SELECT * FROM dbo.v_СъобщенияПоКанал ORDER BY БройСъобщения DESC, ИмеНаКанал;
GO
