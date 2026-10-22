
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSaveCityZoneEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSaveCityZoneEntity;
end

go
 
Create Procedure lgt_sp_postSaveCityZoneEntity (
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
        @sNewSalesContractNo VARCHAR(20) = '';

    select row_id 
    from tbl_city_zone_head 
    where row_id = @RowId;

	GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END;