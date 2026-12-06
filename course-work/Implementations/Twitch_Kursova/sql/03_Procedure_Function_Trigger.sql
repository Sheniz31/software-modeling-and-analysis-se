/* Курсов проект: Twitch - процедура, функция и тригер. */
USE Twitch_Kursova;
GO

/* Процедура за добавяне на ново излъчване. */
CREATE OR ALTER PROCEDURE dbo.sp_ДобавиИзлъчване
    @КаналID INT,
    @КатегорияID INT,
    @Заглавие NVARCHAR(120),
    @Език NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Излъчвания
        (КаналID, КатегорияID, Заглавие, Начало, БройЗрители, Език)
    VALUES
        (@КаналID, @КатегорияID, @Заглавие, SYSDATETIME(), 0, @Език);

    PRINT N'Излъчването беше добавено.';
END;
GO

/* Функция, която връща броя последователи на даден канал. */
CREATE OR ALTER FUNCTION dbo.fn_БройПоследователи (@КаналID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Брой INT;

    SELECT @Брой = COUNT(*)
    FROM dbo.Последвания
    WHERE КаналID = @КаналID;

    RETURN @Брой;
END;
GO

/* Тригер, който не позволява празни съобщения в чата. */
CREATE OR ALTER TRIGGER dbo.tr_ПроверкаНаСъобщение
ON dbo.Съобщения
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE LEN(LTRIM(RTRIM(Текст))) = 0
    )
    BEGIN
        RAISERROR(N'Съобщението не може да бъде празно.', 16, 1);
        ROLLBACK TRANSACTION;
    END;
END;
GO

/* Пример как може да се използва функцията. */
SELECT ИмеНаКанал,
       dbo.fn_БройПоследователи(КаналID) AS БройПоследователи
FROM dbo.Канали;
GO

/* Пример за процедурата (махнете коментара, за да добавите ново излъчване):
EXEC dbo.sp_ДобавиИзлъчване
    @КаналID = 1,
    @КатегорияID = 1,
    @Заглавие = N'Тестово излъчване',
    @Език = N'Български';
*/
