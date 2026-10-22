if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveAssetAllocation') and type = 'P')
begin
 drop procedure lgt_sp_postSaveAssetAllocation;
end
go

 create   proc lgt_sp_postSaveAssetAllocation(     
 @nRowId INT,         @lIsNewEntry BIT,         @nLoginBranchRowId INT,     
 @sFinancialYear VARCHAR(4),         @sAddedRowIds VARCHAR(3000),       
 @sDeletedRowIds VARCHAR(3000),   
 @sJsonEntity VARCHAR(MAX)  )   
 AS     BEGIN       
 DECLARE @sCustomErrMsg VARCHAR(500) = '';     SET NOCOUNT ON;      
   declare @DOCNO varchar(20),@docDt datetime= getdate(), @sNewContractId varchar(30) = '';      
    -- Perform custom logic after saving      
    IF @lIsNewEntry = 1      
    BEGIN      
      DECLARE @Assigned INT=dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','ASSIGNED');     
   DECLARE @GeneratedSeriesNumber VARCHAR(30);    
-- Call series number generator    
EXEC lgt_sp_generate_doc_SeriesNumber    
    -- @nBusDept,     
 @nLoginBranchRowId,    
 @ComponentName = 'AssetAllocation',    
     @GeneratedSeriesNumber=@DOCNO OUTPUT;    
    
PRINT 'Generated Number: ' + ISNULL(@DOCNO, 'NULL');    
    
-- Assign series number to TBL_ISSUE_HEAD id    
    
    update TBL_ISSUE_HEAD set issue_no=@DOCNO where row_id=@nRowId    
   -- Update Inventory --UPDATE I --SET I.stock_status2app_list_elm = @Assigned --FROM TBL_INVENTORY I --INNER JOIN TBL_ISSUE_DETAIL D  ON I.stock_det2item_master = D.issue_det2item_master --WHERE D.issue_det2issue_head = @nRowId;    
    
--UPDATE I
--SET I.stock_status2app_list_elm = @Assigned 
--FROM TBL_INVENTORY I
--INNER JOIN TBL_ISSUE_DETAIL D ON I.row_id = D.issue_det2item_master
--WHERE D.issue_det2issue_head = @nRowId; 

UPDATE I
SET
    I.stock_status2app_list_elm = @Assigned,
    I.assignee = H.assignee,
    I.assigneeType = H.assigneeType
FROM TBL_INVENTORY I
INNER JOIN TBL_ISSUE_DETAIL D
    ON I.row_id = D.issue_det2item_master
INNER JOIN TBL_ISSUE_HEAD H
    ON H.row_id = D.issue_det2issue_head
WHERE D.issue_det2issue_head = @nRowId;


     END      DECLARE @AssetType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','ASSET');    
        DECLARE @GoodsType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','GOODS');    
        DECLARE @InStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','IN_STOCK');    
        DECLARE @LowStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','LOW_STOCK');    
      
;WITH ItemBalance AS    
(    
    SELECT     
        inv.stock_det2item_master AS ItemId,    
        inv.branch2branch,    
        SUM(ISNULL(inv.quantity,0)) - SUM(ISNULL(inv.quantity_out,0)) AS BalanceQty    
    FROM TBL_INVENTORY inv    
    WHERE inv.branch2branch = @nLoginBranchRowId    
 and isnull(inv.stock_status2app_list_elm,0)in (0,@InStock)    
      AND inv.stock_det2item_master IN     
        (select stock_det2item_master from TBL_INVENTORY  
  where row_id in (  
    
  SELECT issue_det2item_master     
         FROM TBL_ISSUE_DETAIL     
         WHERE issue_det2issue_head = @nRowId  
   ))    
    GROUP BY inv.stock_det2item_master, inv.branch2branch    
)    
SELECT     
    ib.ItemId,    
    ib.branch2branch,    
    ib.BalanceQty,    
    ISNULL(ip.min_qty,0) AS MinQty    
INTO #ItemBalance    
FROM ItemBalance ib    
LEFT JOIN TBL_ITEM_PURCHASE ip    
    ON ip.row_id = ib.ItemId;    
    
    
IF EXISTS (SELECT 1 FROM #ItemBalance WHERE BalanceQty < 0)    
BEGIN    
    DECLARE @ItemName VARCHAR(200),    
            @BalanceQty FLOAT,    
            @ErrorMsg VARCHAR(500);    
    
    SELECT TOP 1     
        @ItemName = ip.ITEM_NAME,    
        @BalanceQty = ib.BalanceQty    
    FROM #ItemBalance ib    
    INNER JOIN TBL_ITEM_PURCHASE ip    
        ON ip.row_id = ib.ItemId    
    WHERE ib.BalanceQty < 0;    
    
    SET @ErrorMsg =    
        'Balance quantity is negative for Item: '    
        + ISNULL(@ItemName,'Unknown Item')    
        + ' | Balance Qty: '    
        + CAST(@BalanceQty AS VARCHAR(30));    
    
    THROW 51001, @ErrorMsg, 1;    
END    
    
------------------------------------------------------------    
-- UPDATE EXISTING STOCK BALANCE    
------------------------------------------------------------    
UPDATE sb    
SET sb.quantity = ib.BalanceQty,    
    sb.status2app_elm = CASE     
                            WHEN ib.BalanceQty > ib.MinQty THEN @InStock    
                            ELSE @LowStock    
                        END,    
    sb.LastUpdated = GETDATE()    
FROM TBL_INVENTORY_STOCKBALANCE sb    
INNER JOIN #ItemBalance ib    
ON sb.Item2Item_purchase = ib.ItemId    
   AND sb.branch2branch = ib.branch2branch;   
   select row_id from TBL_ISSUE_HEAD where row_id = @nRowId;   
   GOTO Normal_Exit;       
   Custom_Error_Exit:           
   THROW 50001, @sCustomErrMsg, 0;   
   Normal_Exit:      
   RETURN;    
   END; 