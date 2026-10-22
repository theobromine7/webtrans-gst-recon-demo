

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveAssetRepair') and type = 'P')
begin
 drop procedure lgt_sp_postSaveAssetRepair;
end
go

create proc lgt_sp_postSaveAssetRepair(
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
  
   IF @lIsNewEntry = 1  
    BEGIN  
         DECLARE @Repaire INT=dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','Repaire'); 
   DECLARE @GeneratedSeriesNumber VARCHAR(30);
-- Call series number generator
EXEC lgt_sp_generate_doc_SeriesNumber
    -- @nBusDept, 
	@nLoginBranchRowId,
	@ComponentName = 'AssetRepair',
     @GeneratedSeriesNumber=@DOCNO OUTPUT;

PRINT 'Generated Number: ' + ISNULL(@DOCNO, 'NULL');

-- Assign series number to TBL_EXCHANGE_HEAD id

	   update TBL_REPAIR_ISSUE_HEAD set repair_issue_no=@DOCNO where row_id=@nRowId
	   UPDATE I
SET I.stock_status2app_list_elm = @Repaire
FROM TBL_INVENTORY I
INNER JOIN TBL_ISSUE_DETAIL D  ON I.stock_det2item_master = D.issue_det2item_master
WHERE D.issue_det2issue_head = @nRowId;
     END
select row_id from TBL_REPAIR_ISSUE_HEAD where row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END;


