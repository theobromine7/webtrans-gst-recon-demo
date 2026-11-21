CREATE OR ALTER PROCEDURE dbo.lgt_sp_getTripSettlementPrintData
    @nEntityRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @nEntityRowId <= 0
    BEGIN
        THROW 50001, 'A saved Trip Closing row is required for printing.', 1;
    END;

    EXEC dbo.lgt_sp_getTripEntityGraph @nEntityRowId = @nEntityRowId;
END;
GO
