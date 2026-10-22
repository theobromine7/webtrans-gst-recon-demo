



CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_postSaveServiceEntryEntity]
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
		declare @sNewServiceEntryId VARCHAR(20) ;
    COMMIT TRAN;
	IF @lIsNewEntry = 1
        BEGIN
	 exec lgt_sp_getNewServiceEntryId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewServiceEntryId=@sNewServiceEntryId output;				
	    update TBL_ServiceEntry_HEAD set service_id=@sNewServiceEntryId where row_id=@nRowId
        SELECT @nRowId AS Result, 'ServiceEntry saved successfully.' AS StatusMsg;
		END
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        SELECT -1 AS Result, @ErrMsg AS ErrorMsg;
    END CATCH
END;
GO