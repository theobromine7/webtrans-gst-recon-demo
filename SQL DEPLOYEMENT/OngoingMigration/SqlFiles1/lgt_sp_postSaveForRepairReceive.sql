

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveForRepairReceive') and type = 'P')
begin
 drop procedure lgt_sp_postSaveForRepairReceive;
end
go

create proc [dbo].[lgt_sp_postSaveForRepairReceive](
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
    DECLARE @sCustomErrMsg VARCHAR(500) = ''; 
	  SET NOCOUNT ON;  
   declare @DOCNO varchar(20),@docDt datetime= getdate(), @sNewContractId varchar(30) = '';  
  

select row_id from TBL_REPAIR_RECEIVE_HEAD where row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END;


