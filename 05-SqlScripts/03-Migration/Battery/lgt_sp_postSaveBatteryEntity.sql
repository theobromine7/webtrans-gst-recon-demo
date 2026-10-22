if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveBatteryEntity') and type = 'P') 
begin 
drop procedure lgt_sp_postSaveBatteryEntity;
end
go 
create procedure [dbo].lgt_sp_postSaveBatteryEntity
(
@nRowId int, 
@lIsNewEntry bit,
@nLoginBranchRowId int,
@sFinancialYear varchar(4),
@sAddedRowIds varchar(3000),
@sDeletedRowIds varchar(3000), 
@sJsonEntity varchar(max)
)
as 
begin

   DECLARE @IsFinal BIT;

   update TBL_ITEM_PURCHASE set is_used=1
	where row_id in (
	select battery_det2item_master from TBL_Battery_Detail where battery_det2battery_head=@nRowId)

SELECT @IsFinal = ISNULL(IsFinal, 0)
FROM TBL_Battery_Head
WHERE row_id = @nRowId;
IF (@IsFinal = 1)
BEGIN
  exec LGT_SP_BATTERY_POSTING_AUTHORISED @nRowId;
   DECLARE @AssetType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','ASSET');
        DECLARE @GoodsType INT = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','GOODS');
        DECLARE @InStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','IN_STOCK');
        DECLARE @LowStock INT = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','LOW_STOCK');
		declare @batteryassetrowid int=0;
		--select  top 1 @batteryassetrowid= row_id from TBL_ITEM_PURCHASE ip where ip.ITEM_NAME ='BATTERY' and ip.ITEM_NATURE=@AssetType
		SELECT TOP (1)
    @batteryassetrowid = row_id
FROM TBL_ITEM_PURCHASE ip
WHERE TRIM(ip.ITEM_NAME) = 'BATTERY'
  AND ip.ITEM_NATURE = @AssetType;
		  if(@batteryassetrowid=0)
		 BEGIN
		THROW 51002, 'BATTERY item not created posted.', 1;
	    END;
	 update  TBL_Battery_Detail set battery_det2item_master=@batteryassetrowid where battery_det2battery_head=@nRowId
  -- GOODS INSERT
        INSERT INTO TBL_INVENTORY
        (
            row_id, quantity, rate, amount,
            cgst, sgst, igst, ugst,
            discount, tcs,
            stock_det2item_master,
            stock_det2purchase_master,
            stock_det2stock_head,
            stock_det2unitapp_list,
            tyre_no,
            cost_center2cost_centres,
            serial_no,
            inv2grndet,
            inv2grnhead,
            branch2branch,
            quantity_out,
            create_date,
            _f_obj,
			_f_obj_id,
			_f_row_id,
			_f_det_row_id
			,
			battery_no,
            battery_size,
           model_no,
            brand_name,
            tyre_size


        )
        SELECT
            NEXT VALUE FOR seq_INVENTORY,
            grnd.quantity,
            grnd.rate,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            grnd.battery_det2item_master,
            grnd.battery_det2item_master,
            grnd.battery_det2battery_head,
            0,
            grnd.battery_no,
            0,
            grnd.serial_no,
            grnd.row_id,
            @nRowId,
            @nLoginBranchRowId,
            0,
            GETDATE(),
            'BATTERY'
			, 1
			 ,@nRowId,
           grnd.row_id
		   ,grnd.battery_no
		   ,grnd.battery_size
		   ,grnd.model_no
		   ,grnd.brand_name
		   ,grnd.battery_size
		   
		   
   
        FROM TBL_Battery_Detail grnd
        INNER JOIN TBL_ITEM_PURCHASE ip
            ON ip.row_id = grnd.battery_det2item_master
        WHERE ip.ITEM_NATURE = @GoodsType
          AND grnd.battery_det2battery_head = @nRowId;

   
    -- ASSET INSERT
        ;WITH Numbers AS
        (
            SELECT 1 AS n
            UNION ALL
            SELECT n + 1 FROM Numbers WHERE n < 10000
        )
        INSERT INTO TBL_INVENTORY
        (
            row_id, quantity, rate, amount,
            cgst, sgst, igst, ugst,
            discount, tcs,
            stock_det2item_master,
            stock_det2purchase_master,
            stock_det2stock_head,
            stock_det2unitapp_list,
            tyre_no,
            cost_center2cost_centres,
            serial_no,
            inv2grndet,
            inv2grnhead,
            branch2branch,
            quantity_out,
            create_date,
            _f_obj,
			_f_obj_id,
			_f_row_id,
			_f_det_row_id
			,
			battery_no,
            battery_size,
           model_no,
            brand_name,
            tyre_size
			,stock_status2app_list_elm
        )
        SELECT
            NEXT VALUE FOR seq_INVENTORY,
            1,
             grnd.rate,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            grnd.battery_det2item_master,
            grnd.battery_det2item_master,
            grnd.battery_det2battery_head,
            0,
            grnd.battery_no,
            0,
           grnd.serial_no,
            grnd.row_id,
            @nRowId,
            @nLoginBranchRowId,
            0,
            GETDATE(),
            'BATTERY'
			, 1
			 ,@nRowId,
           grnd.row_id
		   ,grnd.battery_no
		   ,grnd.battery_size
		   ,grnd.model_no
		   ,grnd.brand_name
		   ,grnd.battery_size
		   ,@InStock
        FROM TBL_Battery_Detail grnd
        INNER JOIN TBL_ITEM_PURCHASE ip
            ON ip.row_id = grnd.battery_det2item_master
        INNER JOIN Numbers n
            ON n.n <= grnd.quantity
        WHERE ip.ITEM_NATURE = @AssetType
          AND grnd.battery_det2battery_head = @nRowId
        OPTION (MAXRECURSION 0);

    
   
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
        (SELECT battery_det2item_master 
         FROM TBL_Battery_Detail 
         WHERE battery_det2battery_head = @nRowId)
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

------------------------------------------------------------
-- NEGATIVE STOCK CHECK
------------------------------------------------------------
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

------------------------------------------------------------
-- INSERT NEW STOCK BALANCE
------------------------------------------------------------
INSERT INTO TBL_INVENTORY_STOCKBALANCE
(
    row_id,
    Item2Item_purchase,
    branch2branch,
    quantity,
    status2app_elm,
    LastUpdated
)
SELECT 
    NEXT VALUE FOR seq_INVENTORY_STOCKBALANCE,
    ib.ItemId,
    ib.branch2branch,
    ib.BalanceQty,
    CASE 
        WHEN ib.BalanceQty > ib.MinQty THEN @InStock
        ELSE @LowStock
    END,
    GETDATE()
FROM #ItemBalance ib
WHERE NOT EXISTS (
    SELECT 1 
    FROM TBL_INVENTORY_STOCKBALANCE sb
    WHERE sb.Item2Item_purchase = ib.ItemId
      AND sb.branch2branch = ib.branch2branch
);

DROP TABLE #ItemBalance;
 end

DECLARE
@sCustomErrMsg VARCHAR(500) = '',
@sNewBatteryNo VARCHAR(20) = ''; 


DECLARE
@DepartmentRowId INT, 
@BranchRowId INT, 
@State INT, 
@TripCategory INT; 

SELECT 
@DepartmentRowId = JSON_VALUE(@sJsonEntity,'$.DepartmentRowId'), 
@BranchRowId = JSON_VALUE(@sJsonEntity, '$.BranchRowId'), 
@State = JSON_VALUE(@sJsonEntity, '$.State'), 
@TripCategory = JSON_VALUE(@sJsonEntity, '$.TripCategory'); 
--@sLhsSaveFailedMsg varchar(500) = ''; --declare @sNewLhsNo varchar(20) = '';

IF @lIsNewEntry = 1 
BEGIN 
EXEC lgt_sp_generate_doc_SeriesNumber 
@DepartmentRowId = @DepartmentRowId,
@BranchRowId = @nLoginBranchRowId,
@State = @State,
@TripCategory = @TripCategory,
@ComponentName = 'BATTERY',
@GeneratedSeriesNumber = @sNewBatteryNo OUTPUT;

UPDATE TBL_Battery_Head
SET battery_id = @sNewBatteryNo WHERE row_id = @nRowId;
END 


--select row_id from TBL_Battery_Head where row_id = @nRowId; 
SELECT row_id FROM TBL_Battery_Head WHERE row_id = @nRowId;

PRINT @sNewBatteryNo
PRINT @nRowId 
goto Normal_Exit; 
Custom_Error_Exit:
throw 50001, @sCustomErrMsg, 0; 
Normal_Exit: 

end;