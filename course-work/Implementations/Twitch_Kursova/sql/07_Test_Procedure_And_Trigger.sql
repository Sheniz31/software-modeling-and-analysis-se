
USE Twitch_Kursova;
GO

DECLARE @KanalID INT, @KategoriaID INT;
SELECT TOP (1) @KanalID = КаналID FROM dbo.Канали ORDER BY КаналID;
SELECT TOP (1) @KategoriaID = КатегорияID FROM dbo.Категории ORDER BY КатегорияID;

BEGIN TRANSACTION;
EXEC dbo.sp_ДобавиИзлъчване
    @КаналID = @KanalID,
    @КатегорияID = @KategoriaID,
    @Заглавие = N'Пробно излъчване - тест',
    @Език = N'Български';

SELECT TOP (1) ИзлъчванеID, Заглавие
FROM dbo.Излъчвания
WHERE Заглавие = N'Пробно излъчване - тест'
ORDER BY ИзлъчванеID DESC;
ROLLBACK TRANSACTION;
PRINT N'Тестът на процедурата приключи. Пробният запис е отменен.';
GO

DECLARE @IzluchvaneID INT, @PotrebitelID INT;
SELECT TOP (1) @IzluchvaneID = ИзлъчванеID FROM dbo.Излъчвания ORDER BY ИзлъчванеID;
SELECT TOP (1) @PotrebitelID = ПотребителID FROM dbo.Потребители ORDER BY ПотребителID;

BEGIN TRY
    INSERT INTO dbo.Съобщения (ИзлъчванеID, ПотребителID, Текст, ДатаИзпращане)
    VALUES (@IzluchvaneID, @PotrebitelID, N'   ', SYSDATETIME());
    PRINT N'ВНИМАНИЕ: тригерът не отказа празното съобщение.';
END TRY
BEGIN CATCH
    PRINT N'Тригерът отказа празното съобщение:';
    PRINT ERROR_MESSAGE();
END CATCH;
GO

SELECT
    (SELECT COUNT(*) FROM dbo.Съобщения WHERE LEN(LTRIM(RTRIM(Текст))) = 0) AS ПразниСъобщения,
    (SELECT COUNT(*) FROM dbo.Съобщения) AS ВсичкиСъобщения;
GO
