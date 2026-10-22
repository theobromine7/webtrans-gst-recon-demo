if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveAssetTransfer') and type = 'P')
begin
 drop procedure lgt_sp_postSaveAssetTransfer;
end
go

create proc lgt_sp_postSaveAssetTransfer(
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
    DECLARE @sCustomErrMsg VARCHAR(500) = '',@DOCNO varchar(20); 

	DECLARE @InventoryRowId Int;
	DECLARE @NewAssigneeType Int;
	DECLARE @NewAssignee Int;

     SET @InventoryRowId = JSON_VALUE(@sJsonEntity, '$.exchangeHead.InventoryRowId.Code');
     SET @NewAssigneeType = JSON_VALUE(@sJsonEntity, '$.exchangeHead.AssigneeType.Code');
     SET @NewAssignee = JSON_VALUE(@sJsonEntity, '$.exchangeHead.AssignTo.Code');
	    DECLARE @Assigned INT=dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','ASSIGNED'); 
	 IF @lIsNewEntry = 1  
    BEGIN  
      
   DECLARE @GeneratedSeriesNumber VARCHAR(30);
-- Call series number generator
EXEC lgt_sp_generate_doc_SeriesNumber
    -- @nBusDept, 
	@nLoginBranchRowId,
	@ComponentName = 'AssetTransfer',
     @GeneratedSeriesNumber=@DOCNO OUTPUT;

PRINT 'Generated Number: ' + ISNULL(@DOCNO, 'NULL');

-- Assign series number to TBL_EXCHANGE_HEAD id

	   update TBL_EXCHANGE_HEAD set exchange_no=@DOCNO where row_id=@nRowId
     END
	 Update tbl_inventory 
	 SET assigneeType = @NewAssigneeType,
	     assignee = @NewAssignee,stock_status2app_list_elm = @Assigned
		 where row_id = @InventoryRowId

   select row_id,* from TBL_EXCHANGE_HEAD where row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END;