
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveVehicleTatEntity') and type = 'P')
begin
 drop procedure lgt_sp_postSaveVehicleTatEntity;
end
go

create proc lgt_sp_postSaveVehicleTatEntity(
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

select row_id from tbl_vehicle_tat where row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END; 



