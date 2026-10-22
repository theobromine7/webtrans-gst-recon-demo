
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveTransactionDateLockEntity') and type = 'P')
begin
 drop procedure lgt_sp_postSaveTransactionDateLockEntity;
end
go

create PROCEDURE lgt_sp_postSaveTransactionDateLockEntity
(
        @nRowId INT,
        @lIsNewEntry BIT,
        @nLoginBranchRowId INT,
        @sFinancialYear VARCHAR(4),
        @sAddedRowIds VARCHAR(3000),
        @sDeletedRowIds VARCHAR(3000),
        @sJsonEntity VARCHAR(MAX)
 )
AS
BEGIN
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';
    DECLARE @sNewLhsNo VARCHAR(20) = '';

    SELECT row_id 
    FROM tbl_transaction_date_lock 
    WHERE row_id = @nRowId;
    
    PRINT 'Query executed successfully: SELECT row_id FROM tbl_transaction_date_lock WHERE row_id = @nRowId';

    GOTO Normal_Exit;

Custom_Error_Exit:
    THROW 50001, @sCustomErrMsg, 0;

Normal_Exit:
    RETURN;
END;