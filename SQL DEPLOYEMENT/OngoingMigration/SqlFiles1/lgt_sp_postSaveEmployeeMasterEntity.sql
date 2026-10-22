IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_postSaveEmployeeMasterEntity' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_postSaveEmployeeMasterEntity;
END
GO
 -- lgt_sp_postSaveEmployeeMasterEntity 
Create Procedure lgt_sp_postSaveEmployeeMasterEntity (
    @nEmployeeMasterHeadRowId INT,
    @lIsNewEntry BIT,   
    @nLoginBranchRowId INT,  
    @sFinancialYear VARCHAR(4),   
    @sAddedRowIds VARCHAR(3000),  
    @sDeletedRowIds VARCHAR(3000),
    @sJsonEntity VARCHAR(MAX)
)  
AS
Begin 
    Declare 
        @sCustomErrMsg VARCHAR(500) = '', 
        @sLhsSaveFailedMsg VARCHAR(500) = '',
        @sNewFranchiseContractNo VARCHAR(20) = '';

    select row_id 
    from tbl_employee_master 
    where row_id = @nEmployeeMasterHeadRowId;

	GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END;
