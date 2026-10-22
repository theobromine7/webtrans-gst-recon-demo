
CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_postSaveJobSubTypeEntity]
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
		--update TBL_JOB_SUBTYPE set job_type=999539036 where row_id=@nRowId;
    COMMIT TRAN;

        SELECT 1 AS Result, 'Job Sub Type saved successfully.' AS StatusMsg;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        SELECT -1 AS Result, @ErrMsg AS ErrorMsg;
    END CATCH
END;
GO