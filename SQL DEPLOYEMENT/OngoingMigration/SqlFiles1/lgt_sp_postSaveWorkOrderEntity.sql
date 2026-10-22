

CREATE OR ALTER PROCEDURE lgt_sp_postSaveWorkOrderEntity
(
    @nRowId INT,
    @lIsNewEntry BIT,
    @nLoginBranchRowId BIGINT,
    @sFinancialYear NVARCHAR(10),
    @sAddedRowIds NVARCHAR(MAX),
    @sDeletedRowIds NVARCHAR(MAX),
    @sJsonEntity NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Example: log added/deleted rows for auditing
        declare @sNewWorkorderId varchar(20);

        -- Optional: Update numbering if new
        IF @lIsNewEntry = 1
        BEGIN
          exec lgt_sp_getNewWorkorderId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewWorkorderId = @sNewWorkorderId output;				
	    update TBL_WORKORDER_HEAD set workorder_id=@sNewWorkorderId where row_id=@nRowId
        END
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
