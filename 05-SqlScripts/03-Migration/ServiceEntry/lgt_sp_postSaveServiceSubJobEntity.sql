

CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_postSaveServiceSubJobEntity]
    @nRowId                BIGINT=null,
    @lIsNewEntry           BIT =null,
    @nLoginBranchRowId     BIGINT =null,
    @sFinancialYear        NVARCHAR(50)=null,
    @sAddedRowIds          NVARCHAR(MAX) = '',
    @sDeletedRowIds        NVARCHAR(MAX) = '',
    @sJsonEntity           NVARCHAR(MAX)='',
    @lIsNewEntryAdvance    BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
     BEGIN TRAN;
		
    COMMIT TRAN;

        SELECT 1 AS Result, 'ServiceSubJob saved successfully.' AS StatusMsg;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        SELECT -1 AS Result, @ErrMsg AS ErrorMsg;
    END CATCH
END;
GO