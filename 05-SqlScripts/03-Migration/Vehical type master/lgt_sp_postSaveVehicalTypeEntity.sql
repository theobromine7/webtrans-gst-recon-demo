if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSaveVehicalTypeEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSaveVehicalTypeEntity;
end

go

create Procedure lgt_sp_postSaveVehicalTypeEntity (
    @RowId INT,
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
        @sNewAdditionalChargeNo VARCHAR(20) = '';


	
   
    select row_id 
    from TBL_VEHICLE_TYPE 
    where row_id = @RowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;  
END;
GO


